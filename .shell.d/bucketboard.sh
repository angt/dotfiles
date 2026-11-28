shell_install_bucketboard() (
	shell_clone_tmp bucketboard https://github.com/angt/bucketboard &&
	zig build -Doptimize=ReleaseFast install --prefix ~/.local
)
