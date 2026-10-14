# Programas instalados pelo usuário (claude etc.); o fish fazia isso via fish_user_paths
typeset -U path
path=("$HOME/.local/bin" $path)
