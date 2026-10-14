#!/bin/sh
# Wi-Fi: JSON para o bloco da central; "toggle" liga/desliga o rádio
if [ "$1" = toggle ]; then
    [ "$(nmcli radio wifi)" = enabled ] && nmcli radio wifi off || nmcli radio wifi on
    exit
fi
if [ "$(nmcli radio wifi)" != enabled ]; then
    echo '{"on":false,"estado":"DESLIGADO"}'; exit
fi
rede=$(nmcli -t -f ACTIVE,SSID dev wifi 2>/dev/null | awk -F: '$1 == "yes" { print $2; exit }')
jq -nc --arg r "${rede:-LIGADO}" '{on: true, estado: ($r | ascii_upcase)}'
