#!/bin/sh
# Alterna o tema AF entre claro e escuro.
#   tema.sh [toggle|claro|escuro]
# Cada componente lê as cores de um arquivo separado (link para a versão clara
# ou escura); aqui só os links são trocados e os programas recarregados.

# Roda desprendido de quem chamou: a waybar (botão sol/lua) mata os processos
# que lançou quando recarrega, o que interromperia o script no meio.
if [ -z "$AF_TEMA_SOLTO" ]; then
    AF_TEMA_SOLTO=1 setsid -f "$0" "$@" >/dev/null 2>&1 < /dev/null
    exit 0
fi

estado=~/.config/af-tema/atual
mkdir -p "$(dirname "$estado")"
atual=$(cat "$estado" 2>/dev/null || echo claro)

case "${1:-toggle}" in
    claro|escuro) novo=$1 ;;
    toggle) [ "$atual" = escuro ] && novo=claro || novo=escuro ;;
    *) echo "uso: tema.sh [toggle|claro|escuro]" >&2; exit 1 ;;
esac
echo "$novo" > "$estado"

# Arquivos de cores
ln -sfn "cores-$novo.css"   ~/.config/waybar/cores.css
ln -sfn "cores-$novo.css"   ~/.config/wofi/cores.css
ln -sfn "cores-$novo"       ~/.config/mako/cores
ln -sfn "_cores-$novo.scss" ~/.config/eww/_cores.scss
ln -sfn "cores-$novo.css"   ~/.config/gtk-4.0/cores.css
ln -sfn "hyprpaper-$novo.conf" ~/.config/hypr/hyprpaper.conf

# GTK3 (troca ao vivo) e preferência do sistema (navegadores, GTK4)
if [ "$novo" = escuro ]; then
    gsettings set org.gnome.desktop.interface gtk-theme 'AF-escuro'
    gsettings set org.gnome.desktop.interface color-scheme 'prefer-dark'
else
    gsettings set org.gnome.desktop.interface gtk-theme 'AF'
    gsettings set org.gnome.desktop.interface color-scheme 'default'
fi
# Ícones (gerados por ~/dotfiles/gerar-icones.sh a partir do Papirus)
if [ -d ~/.local/share/icons/AF ]; then
    [ "$novo" = escuro ] && icones=AF-escuro || icones=AF
    gsettings set org.gnome.desktop.interface icon-theme "$icones"
fi

# Wallpaper ao vivo, antes das recargas (o link acima vale para os próximos logins)
fundo=$([ "$novo" = escuro ] && echo carvao || echo argila)
w=~/.local/share/af-identidade/wallpapers
hyprctl hyprpaper wallpaper "HDMI-A-1,$w/af-$fundo-2560x1080.png" >/dev/null
hyprctl hyprpaper wallpaper "eDP-1,$w/af-$fundo-1920x1080.png" >/dev/null

# Recarregar
pkill -SIGUSR2 -x waybar
makoctl reload
eww ping >/dev/null 2>&1 && { eww reload >/dev/null 2>&1; eww update tema="$novo"; }
hyprctl reload >/dev/null
