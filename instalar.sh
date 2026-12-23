#!/usr/bin/env bash
# Liga os arquivos deste repositório nos lugares de origem (~/.config etc.).
# O que já existir e não for um link para cá vai para ~/dotfiles-backup/<data>/.
# Pode rodar de novo quantas vezes quiser: itens já ligados são mantidos.
set -euo pipefail

repo="$(cd "$(dirname "$0")" && pwd)"
origem="$repo/home"
backup="$HOME/dotfiles-backup/$(date +%Y-%m-%d_%H-%M-%S)"

ITENS=(
    .config/hypr
    .config/waybar
    .config/eww
    .config/wofi
    .config/mako
    .config/kitty
    .config/fastfetch
    .config/gtk-3.0/settings.ini
    .config/gtk-4.0
    .local/share/applications/ai.storyteller.filmcraft.desktop
    .local/bin/filmcraft-af
    .local/share/themes/AF
    .local/share/themes/AF-escuro
    .local/share/af-identidade
    .local/share/fonts/space
    Pictures/Wallpapers
    .config/systemd/user/af-calendarios.service
    .config/systemd/user/af-calendarios.timer
    .zshrc
    .zshenv
)

for i in "${ITENS[@]}"; do
    alvo="$HOME/$i"
    fonte="$origem/$i"
    if [ "$(readlink "$alvo" 2>/dev/null)" = "$fonte" ]; then
        echo "ok      $i"
        continue
    fi
    if [ -e "$alvo" ] || [ -L "$alvo" ]; then
        mkdir -p "$backup/$(dirname "$i")"
        mv "$alvo" "$backup/$i"
        echo "backup  $i"
    fi
    mkdir -p "$(dirname "$alvo")"
    ln -s "$fonte" "$alvo"
    echo "ligado  $i"
done

# Links de tema: gerados por hypr/scripts/tema.sh e fora do git.
# Recria os que faltarem com o tema atual (claro numa instalação nova).
mkdir -p "$HOME/.config/af-tema"
tema=$(cat "$HOME/.config/af-tema/atual" 2>/dev/null || echo claro)
echo "$tema" > "$HOME/.config/af-tema/atual"
c="$origem/.config"
ligar() { [ -L "$2" ] || ln -s "$1" "$2"; }
ligar "cores-$tema.css"       "$c/waybar/cores.css"
ligar "cores-$tema.css"       "$c/wofi/cores.css"
ligar "cores-$tema"           "$c/mako/cores"
ligar "_cores-$tema.scss"     "$c/eww/_cores.scss"
ligar "cores-$tema.css"       "$c/gtk-4.0/cores.css"
# hyprpaper.conf é gerado pelo seletor de wallpaper; numa instalação nova, começa
# com o conjunto "emblema" claro em todos os monitores
[ -f "$c/hypr/hyprpaper.conf" ] || printf 'wallpaper {\n    monitor =\n    path = %s\n    fit_mode = cover\n}\n\nsplash = false\n' \
    "$HOME/Pictures/Wallpapers/emblema/$tema-16x9.png" > "$c/hypr/hyprpaper.conf"

# Fontes e GTK
fc-cache -f "$HOME/.local/share/fonts" >/dev/null 2>&1 || true
if command -v gsettings >/dev/null; then
    [ "$tema" = escuro ] && gtk=AF-escuro || gtk=AF
    gsettings set org.gnome.desktop.interface gtk-theme "$gtk"
    gsettings set org.gnome.desktop.interface font-name 'Space Grotesk 11'
    gsettings set org.gnome.desktop.interface document-font-name 'Space Grotesk 11'
    gsettings set org.gnome.desktop.interface monospace-font-name 'Space Mono 11'
fi

# Ícones: pastas argila sobre o Papirus (precisa de: sudo pacman -S papirus-icon-theme)
if [ -d /usr/share/icons/Papirus ]; then
    "$repo/gerar-icones.sh"
    [ "$tema" = escuro ] && icones=AF-escuro || icones=AF
    command -v gsettings >/dev/null && gsettings set org.gnome.desktop.interface icon-theme "$icones"
else
    echo "Papirus não instalado: ícones AF não gerados (sudo pacman -S papirus-icon-theme)."
fi

echo
echo "Pronto (tema $tema)."
[ -d "$backup" ] && echo "Originais guardados em $backup"
exit 0
