#!/bin/sh
# Abre/fecha a central de controle no monitor focado.
#   central.sh [toggle]  alterna      central.sh close  fecha
# Um clique fora (clique-fora.sh) e o clique no relógio da barra disparam juntos;
# os carimbos de tempo evitam que um desfaça o outro.
dir="${XDG_RUNTIME_DIR:-/tmp}/af-central"; mkdir -p "$dir"
agora() { awk '{ printf "%d", $1 * 1000 }' /proc/uptime; }
aberta() { eww active-windows 2>/dev/null | grep -q '^central:'; }

fechar() {
    eww close central >/dev/null 2>&1
    eww update central-aberta=false confirmar="" saidas-aberta=false
    agora > "$dir/fechada"
}

eww ping >/dev/null 2>&1 || { eww daemon; sleep 0.5; }

case "${1:-toggle}" in
    close) aberta && fechar; exit 0 ;;
    toggle)
        if aberta; then fechar; exit; fi
        # fechada há menos de 500 ms pelo mesmo clique: não reabrir
        [ -f "$dir/fechada" ] && [ $(( $(agora) - $(cat "$dir/fechada") )) -lt 500 ] && exit
        pkill -x wofi
        ~/.config/eww/scripts/agenda.sh close
        ~/.config/eww/scripts/papeis.sh close
        mon=$(hyprctl monitors -j | jq -r '.[] | select(.focused) | .model')   # o eww identifica pelo modelo
        eww update central-aberta=true confirmar=""
        eww open central --screen "$mon" >/dev/null
        agora > "$dir/aberta"
        ;;
esac
