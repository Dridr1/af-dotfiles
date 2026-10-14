#!/bin/sh
# Menu de sessão (wofi): bloquear, sair, suspender, reiniciar, desligar
escolha=$(printf '01 / Bloquear\n02 / Suspender\n03 / Sair\n04 / Reiniciar\n05 / Desligar\n' \
    | wofi --dmenu --prompt "Sessão" --width 360 --height 330 --location top_right --xoffset -16 --cache-file /dev/null)
case "$escolha" in
    *Bloquear)  loginctl lock-session ;;
    *Suspender) systemctl suspend ;;
    *Sair)      command -v hyprshutdown >/dev/null 2>&1 && hyprshutdown || hyprctl dispatch 'hl.dsp.exit()' ;;
    *Reiniciar) systemctl reboot ;;
    *Desligar)  systemctl poweroff ;;
esac
