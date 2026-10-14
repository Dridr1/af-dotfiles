#!/bin/sh
# Captura de tela (equivalente ao screenshot.sh do ML4W, com grim + slurp)
#   sem argumento   → seleciona área
#   --instant       → monitor focado inteiro
#   --instant-area  → seleciona área (mesmo que o padrão)
# Salva em ~/Pictures/Screenshots e copia para a área de transferência.
dir="${XDG_PICTURES_DIR:-$HOME/Pictures}/Screenshots"
mkdir -p "$dir"
arq="$dir/$(date +%Y-%m-%d_%H-%M-%S).png"

case "$1" in
    --instant)
        mon=$(hyprctl monitors -j | jq -r '.[] | select(.focused) | .name')
        grim -o "$mon" "$arq" ;;
    *)
        area=$(slurp -b '20211F66' -c 'BB6848' -w 2) || exit 0
        grim -g "$area" "$arq" ;;
esac

[ -f "$arq" ] || exit 1
wl-copy < "$arq"
notify-send "captura" "Salva em ${arq#$HOME/} e copiada."
