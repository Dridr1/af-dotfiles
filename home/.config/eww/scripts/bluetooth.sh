#!/bin/sh
# Bluetooth: JSON para o bloco da central; "toggle" liga/desliga o adaptador
ligado=$(bluetoothctl show 2>/dev/null | awk '/Powered:/ { print $2; exit }')
if [ "$1" = toggle ]; then
    [ "$ligado" = yes ] && bluetoothctl power off >/dev/null || bluetoothctl power on >/dev/null
    exit
fi
if [ "$ligado" != yes ]; then echo '{"on":false,"estado":"DESLIGADO"}'; exit; fi
disp=$(bluetoothctl devices Connected 2>/dev/null | head -1 | cut -d' ' -f3-)
jq -nc --arg d "${disp:-LIGADO}" '{on: true, estado: ($d | ascii_upcase)}'
