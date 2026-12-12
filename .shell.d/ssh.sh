# shellcheck disable=1090

shell_install_ssh_seed() (
	shell_clone_tmp ssh-seed https://github.com/angt/ssh-seed &&
	zig build -Doptimize=ReleaseFast install --prefix ~/.local
)

shell_ssh_agent() {
	test -S "$SSH_AUTH_SOCK" && return
	[ -f ~/.ssh/agent ] && . ~/.ssh/agent
	test -S "$SSH_AUTH_SOCK" && kill -0 "$SSH_AGENT_PID" 2>/dev/null && return
	shell_has_cmd ssh-agent &&
	(umask 077 && ssh-agent -s > ~/.ssh/agent) &&
	. ~/.ssh/agent
}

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

_shell_ssh_add() {
	case "$(uname -s)" in
	(Darwin) set -- "$@" --apple-use-keychain ;;
	esac
	while [ "$_h" ]; do
		_v="${_h%%;*}"
		_h="${_h#*;}"
		[ "$_v" ] && set -- "$@" -h "$_v"
	done
	unset _h _v
	ssh-add "$@" -
}

shell_ssh_add() (
	_a="$1"; shift
	_h="$(secret show "$1/host" 2>/dev/null);"
	secret show "$1" \
		| shell_before -- ssh-seed "$_a" -s -C "$@" \
		| shell_after -- _shell_ssh_add "$@"
)

shell_ssh_pubkey() {
	if [ "$1" ]
	then ssh-add -L | grep -s -- "$1"
	else ssh-add -L
	fi
}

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

[ -f ~/.ssh/authorized_keys ] || cat > ~/.ssh/authorized_keys <<-EOF
	ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIArbSYP0EYqQQnBuIoTGvNUcOA5TJGdsDUMLg/OSt2zv angt
	EOF

find ~/.ssh/config ~/.ssh/config.d/* ~/.ssh/*known_hosts ~/.ssh/authorized_keys \
	-prune -type f -exec chmod 600 {} +

#shell_ssh_agent
