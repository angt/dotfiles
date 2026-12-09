complete -W "$(shell_ssh_hosts)" ssh

_shell_ssh_add_complete() {
  local cur="${COMP_WORDS[COMP_CWORD]}"
  if [ "$COMP_CWORD" -eq 1 ]; then
    COMPREPLY=( $(compgen -W "mldsa44-ed25519 mldsa87-p384 p384 rsa4096" -- "$cur") )
  elif [ "$SECRET_AGENT" ]; then
    local IFS=$'\n'
    COMPREPLY=( $(compgen -W "$(secret list ssh | grep -v host)" -- "$cur") )
  fi
}

complete -F _shell_ssh_add_complete shell_ssh_add
