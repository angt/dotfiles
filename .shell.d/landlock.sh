shell_install_landlock() (
	shell_clone_tmp landlock.zig https://github.com/angt/landlock.zig &&
	zig build -Doptimize=small -p ~/.local
)
