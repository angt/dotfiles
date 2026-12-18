shell_install_buckets() (
	shell_clone_tmp buckets https://github.com/angt/buckets &&
	zig build -Doptimize=fast -p ~/.local
)
