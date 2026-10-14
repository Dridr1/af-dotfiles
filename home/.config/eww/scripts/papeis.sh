#!/bin/sh
# Abre/fecha o seletor de wallpaper (eww) no monitor focado e aplica a escolha.
#   papeis.sh [toggle] | close | aplicar <conjunto> <alvo> | sortear
# Mesmo esquema da central: carimbos de tempo evitam corrida com clique-fora.sh.
dir="${XDG_RUNTIME_DIR:-/tmp}/af-papeis"; mkdir -p "$dir"
wp=~/.config/hypr/scripts/wallpaper.sh
agora() { awk '{ printf "%d", $1 * 1000 }' /proc/uptime; }
aberta() { eww active-windows 2>/dev/null | grep -q '^papeis:'; }
atualizar() { eww update papeis="$($wp listar)"; }

fechar() {
    eww close papeis >/dev/null 2>&1
    agora > "$dir/fechada"
}

eww ping >/dev/null 2>&1 || { eww daemon; sleep 0.5; }

case "${1:-toggle}" in
    close) aberta && fechar; exit 0 ;;
    aplicar) "$wp" definir "$2" "${3:-ambos}"; atualizar ;;
    sortear) "$wp" aleatorio; atualizar ;;
    toggle)
        if aberta; then fechar; exit; fi
        [ -f "$dir/fechada" ] && [ $(( $(agora) - $(cat "$dir/fechada") )) -lt 500 ] && exit
        pkill -x wofi
        ~/.config/eww/scripts/central.sh close
        ~/.config/eww/scripts/agenda.sh close
        atualizar
        eww update papeis-alvo=ambos
        mon=$(hyprctl monitors -j | jq -r '.[] | select(.focused) | .model')   # o eww identifica pelo modelo
        eww open papeis --screen "$mon" >/dev/null
        agora > "$dir/aberta"
        ;;
esac
