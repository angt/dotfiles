# shellcheck disable=1090

shell_install_ssh_seed() (
	shell_clone_tmp ssh-seed https://github.com/angt/ssh-seed &&
	zig build -Doptimize=ReleaseFast install --prefix ~/.local
)

shell_ssh_host_is_valid() {
	echo "$1" | grep -sq '^[a-zA-Z][a-zA-Z0-9_-]\{1,\}$'
}

shell_ssh_host_exists() {
	shell_ssh_host_is_valid "$1" &&
	[ -f ~/.ssh/config.d/"$1" ]
}

shell_ssh_host_rm() {
	shell_ssh_host_exists "$1" &&
	rm -f ~/.ssh/config.d/"$1" &&
	shell_reload
}

shell_ssh_host_add() {
	shell_ssh_host_is_valid "$1" || return
	shell_ssh_host_exists   "$1" && return
	(
		echo "Host $1"
		shift
		while [ "$#" -ge 2 ]; do
			echo "    $1 $2"
			shift 2
		done
	) > ~/.ssh/config.d/"$1" &&
	chmod 600 ~/.ssh/config.d/"$1" &&
	shell_reload
}

shell_ssh_hosts() {
	for f in ~/.ssh/config.d/*; do
		[ -f "$f" ] && printf '%s\n' "${f##*/}"
	done
}

shell_ssh_update_id() (
	ssh-seed "$1" -x "$2" | ssh "$2" \
		'umask 077 && mkdir -p ~/.ssh && cat >> ~/.ssh/authorized_keys'
)

mkdir -p ~/.ssh ~/.ssh/config.d
chmod 700 ~/.ssh ~/.ssh/config.d

[ -f ~/.ssh/config ] || cat > ~/.ssh/config <<-EOF
	Host *
	    ForwardAgent no
	    IdentitiesOnly no

	Include config.d/*
	EOF

[ -f ~/.ssh/git_known_hosts ] || cat > ~/.ssh/git_known_hosts <<-EOF
	github.com ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIOMqqnkVzrm0SdG6UOoqKLsabgH5C9okWi0dh2l9GKJl
	hf.co ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIGNYgm/8BnQtYUvEuKYVv0k7zbhdJO7P+EdZMOlMqVVb
	EOF

[ -f ~/.ssh/config.d/git ] || cat > ~/.ssh/config.d/git <<-EOF
	Host github.com hf.co
		    UserKnownHostsFile ~/.ssh/git_known_hosts
		    GlobalKnownHostsFile /dev/null
		    StrictHostKeyChecking yes
		    UpdateHostKeys no
		    CheckHostIP no
	EOF

find ~/.ssh/config ~/.ssh/config.d/* ~/.ssh/*known_hosts \
	-prune -type f -exec chmod 600 {} +
