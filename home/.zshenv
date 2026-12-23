# Programas instalados pelo usuário (claude etc.); o fish fazia isso via fish_user_paths
typeset -U path
path=("$HOME/.local/bin" $path)

# Agente SSH do GNOME (gcr-ssh-agent.socket): guarda a chave destravada
export SSH_AUTH_SOCK="$XDG_RUNTIME_DIR/gcr/ssh"
