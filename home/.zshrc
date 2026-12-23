# Sem o assistente do powerlevel10k: o prompt AF é definido abaixo
typeset -g POWERLEVEL9K_DISABLE_CONFIGURATION_WIZARD=true

source /usr/share/cachyos-zsh-config/cachyos-config.zsh

# Desliga o powerlevel10k carregado pela config do CachyOS
(( $+functions[prompt_powerlevel9k_teardown] )) && prompt_powerlevel9k_teardown

# Prompt AF: usuario@host em sálvia, pasta em papel, branch git em argila
autoload -Uz vcs_info add-zsh-hook
zstyle ':vcs_info:git:*' formats ' %F{#D4A78B}%b%f'
zstyle ':vcs_info:*' enable git
add-zsh-hook precmd vcs_info
setopt prompt_subst
PROMPT='%F{#B7C7A3}%n@%m%f %F{#F2EFE7}%~%f${vcs_info_msg_0_}%(?.. %F{#BB6848}[%?]%f) %F{#F2EFE7}$%f '
RPROMPT=''

# Mesmo comportamento do fish no CachyOS: fastfetch ao abrir o terminal
[[ -o interactive ]] && command -v fastfetch >/dev/null && fastfetch

export NVM_DIR="$HOME/.nvm"
[ -s "$NVM_DIR/nvm.sh" ] && \. "$NVM_DIR/nvm.sh"  # This loads nvm
[ -s "$NVM_DIR/bash_completion" ] && \. "$NVM_DIR/bash_completion"  # This loads nvm bash_completion

alias wifi="nmtui"
