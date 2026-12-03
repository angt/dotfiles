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
	ssh-agent > ~/.ssh/agent &&
	chmod 600 ~/.ssh/agent &&
	. ~/.ssh/agent
}

shell_ssh_host_is_valid() {
	echo "$1" | grep -sq '^[a-zA-Z][a-zA-Z0-9_-]\{1,\}$'
}

shell_ssh_host_exists() {
	shell_ssh_host_is_valid "$1" &&
	grep -sq "^Host $1$" ~/.ssh/config
}

shell_ssh_host_rm() {
	shell_ssh_host_exists "$1" &&
	sed "/^Host $1$/,/^$/d" ~/.ssh/config > ~/.ssh/config.new &&
	mv ~/.ssh/config.new ~/.ssh/config
	shell_reload
}

shell_ssh_host_addr() {
	ssh -G "$@" 2>/dev/null | sed -n 's/^hostname //p'
}

shell_ssh_pubkey() {
	if [ "$1" ]
	then ssh-add -L | grep -s -- "$1"
	else ssh-add -L
	fi
}

shell_ssh_host_add() {
	shell_ssh_host_is_valid "$1" || return
	shell_ssh_host_exists   "$1" || {
		echo "Host $1"
		shift
		while [ "$#" -ge 2 ]; do
			echo "    $1 $2"
			shift 2
		done
		echo
	} >> ~/.ssh/config
	shell_reload
}

shell_ssh_hosts() {
	sed -nE 's/^Host[[:space:]]+//p' ~/.ssh/config | sort -u
}

mkdir -p ~/.ssh
chmod 700 ~/.ssh

[ -f ~/.ssh/config ] || cat > ~/.ssh/config <<-EOF
	Host *
	HostKeyAlgorithms ssh-ed25519
	EOF

[ -f ~/.ssh/known_hosts ] || cat > ~/.ssh/known_hosts <<-EOF
	gitlab.com ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIAfuCHKVTjquxvt6CM6tdG4SLp1Btn/nOeHHE5UOzRdf
	github.com ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIOMqqnkVzrm0SdG6UOoqKLsabgH5C9okWi0dh2l9GKJl
	hf.co ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAINJjhgtT9FOQrsVSarIoPVI1jFMh3VSHdKfdqp/O776s
	codeberg.org ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIIVIC02vnjFyL+I4RHfvIGNtOgJMe769VTF1VR4EB3ZB
	EOF

[ -f ~/.ssh/authorized_keys ] || cat > ~/.ssh/authorized_keys <<-EOF
	ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIArbSYP0EYqQQnBuIoTGvNUcOA5TJGdsDUMLg/OSt2zv angt
	EOF

chmod 600 ~/.ssh/config ~/.ssh/known_hosts ~/.ssh/authorized_keys

#shell_ssh_agent
