.PHONY: test

# Written for Fedora
install-dev:
	# Cross-compile support for Windows
	sudo dnf install mingw64-gcc-c++
	
	# Rust-cross is required because of the sad state of Fedora's ARM tools
	sudo dnf install podman
	cargo install cross --git https://github.com/cross-rs/cross
	
	cargo install cargo-edit

build:
	cargo build

test:
	cat test/test.log | TZ='America/New York' cargo run \
		> test/actual-output.log
	diff test/expected-output.log test/actual-output.log \
		&& printf '\n\x1b[38;2;68;221;68mPASS\x1b[0m\n' \
		|| printf '\n\x1b[38;2;255;0;0mFAIL\x1b[0m\n'

update-dependencies:
	# cargo update doesn't update Cargo.toml, so use this. It may appear
	# to delete windows deps but doesn't really
	cargo upgrade --incompatible

release:
	cargo clean
	
	# Cross builds must be run first. They will fail if any non-cross builds
	# have been run since the last cargo clean
	cross build --release --target armv7-unknown-linux-musleabihf
	cross build --release --target aarch64-unknown-linux-musl
	
	cargo build --release --target x86_64-unknown-linux-gnu
	cargo build --release --target x86_64-pc-windows-gnu
	
	@printf '\n\x1b[38;2;236;182;74m!!! Remember to push a new tag to '
	@printf 'GitHub and create a release !!!\x1b[0m\n\n'

clean:
	cargo clean
	rm test/actual-output.log
