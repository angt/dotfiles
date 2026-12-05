complete -W "$(shell_ssh_hosts)" ssh

_shell_ssh_add_p384() {
  local cur="${COMP_WORDS[COMP_CWORD]}"
  local IFS=$'\n'
  COMPREPLY=( $(compgen -W "$(secret list ssh | grep -v host)" -- "$cur") )
}

[ "$SECRET_AGENT" ] &&
complete -F _shell_ssh_add_p384 shell_ssh_add_p384
