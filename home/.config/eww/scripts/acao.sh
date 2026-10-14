#!/bin/sh
# Botões do rodapé da central. Sair e Desligar pedem um segundo clique em até 3 s.
acao=$1
case "$acao" in
    bloquear)
        ~/.config/eww/scripts/central.sh close
        loginctl lock-session ;;
    sair|desligar)
        if [ "$(eww get confirmar)" = "$acao" ]; then
            ~/.config/eww/scripts/central.sh close
            if [ "$acao" = sair ]; then
                command -v hyprshutdown >/dev/null 2>&1 && hyprshutdown || hyprctl dispatch 'hl.dsp.exit()'
            else
                systemctl poweroff
            fi
        else
            eww update confirmar="$acao"
            ( sleep 3; [ "$(eww get confirmar)" = "$acao" ] && eww update confirmar="" ) &
        fi ;;
esac
