#!/bin/sh
# Fecha o wofi e os painéis do eww (central, seletor de wallpaper, notificações +
# calendário) quando o clique acontece fora deles.
# Nenhum dos dois perde o foco ao clicar fora (layers), então este script é
# chamado a cada clique pelo Hyprland (bind non_consuming).
wofi=$(pgrep -xn wofi)
janelas=$(eww active-windows 2>/dev/null)
central=$(printf '%s\n' "$janelas" | grep -c '^central:')
papeis=$(printf '%s\n' "$janelas" | grep -c '^papeis:')
agenda=$(printf '%s\n' "$janelas" | grep -c '^agenda:')
[ -z "$wofi" ] && [ "$central" -eq 0 ] && [ "$papeis" -eq 0 ] && [ "$agenda" -eq 0 ] && exit 0

agora=$(awk '{ printf "%d", $1 * 1000 }' /proc/uptime)
pos=$(hyprctl cursorpos -j)
layers=$(hyprctl layers -j)

# o cursor está sobre o layer com este namespace?
dentro() {
    printf '%s' "$layers" | jq -e --argjson c "$pos" --arg ns "$1" '
        [.. | objects | select(.namespace? == $ns)]
        | any(.x <= $c.x and $c.x < .x + .w and .y <= $c.y and $c.y < .y + .h)' >/dev/null
}

# Ignora o que acabou de abrir: o mesmo clique que abriu (ex.: emblema ou
# relógio da waybar) também chama este script.
if [ -n "$wofi" ]; then
    tick=$(getconf CLK_TCK)
    inicio=$(awk -v t="$tick" '{ printf "%d", $22 * 1000 / t }' "/proc/$wofi/stat")
    [ $((agora - inicio)) -ge 500 ] && ! dentro wofi && pkill -x wofi
fi

if [ "$central" -gt 0 ]; then
    aberta="${XDG_RUNTIME_DIR:-/tmp}/af-central/aberta"
    inicio=$(cat "$aberta" 2>/dev/null || echo 0)
    [ $((agora - inicio)) -ge 500 ] && ! dentro eww-central && ~/.config/eww/scripts/central.sh close
fi
if [ "$papeis" -gt 0 ]; then
    inicio=$(cat "${XDG_RUNTIME_DIR:-/tmp}/af-papeis/aberta" 2>/dev/null || echo 0)
    [ $((agora - inicio)) -ge 500 ] && ! dentro eww-papeis && ~/.config/eww/scripts/papeis.sh close
fi
if [ "$agenda" -gt 0 ]; then
    inicio=$(cat "${XDG_RUNTIME_DIR:-/tmp}/af-agenda/aberta" 2>/dev/null || echo 0)
    [ $((agora - inicio)) -ge 500 ] && ! dentro eww-agenda && ~/.config/eww/scripts/agenda.sh close
fi
exit 0
