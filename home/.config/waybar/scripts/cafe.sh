#!/bin/sh
# Café: mantém a tela acesa (sem escurecer, bloquear, desligar ou suspender).
#   cafe.sh          → estado em JSON para a waybar (classe ligado/desligado)
#   cafe.sh toggle   → liga/desliga
# Ligado = um "systemd-inhibit --what=idle" rodando; o hypridle respeita esse
# bloqueio e pausa todos os listeners. Como o processo é independente da
# waybar, o café continua ligado quando ela recarrega (ex.: troca de tema).

pid=${XDG_RUNTIME_DIR:-/tmp}/af-cafe.pid

ligado() {
    p=$(cat "$pid" 2>/dev/null) || return 1
    [ "$(cat /proc/"$p"/comm 2>/dev/null)" = systemd-inhibit ]
}

case "$1" in
    toggle)
        if ligado; then
            kill "$(cat "$pid")"
            rm -f "$pid"
        else
            setsid -f sh -c 'echo $$ > "$1"; exec systemd-inhibit --what=idle --who="Café AF" --why="Manter a tela acesa" sleep infinity' sh "$pid" >/dev/null 2>&1 < /dev/null
            sleep 0.1
        fi
        pkill -RTMIN+9 -x waybar
        ;;
    *)
        if ligado; then
            echo '{"text": " ", "class": "ligado"}'
        else
            echo '{"text": " ", "class": "desligado"}'
        fi
        ;;
esac
