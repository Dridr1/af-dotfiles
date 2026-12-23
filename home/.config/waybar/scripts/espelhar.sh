#!/bin/sh
# Espelhar: transmite a tela para uma TV (Miracast ou Chromecast) com o
# gnome-network-displays, que captura a tela pelo portal do Hyprland.
#   espelhar.sh          → estado em JSON para a waybar
#                          (desligado / aberto = janela aberta / ligado = transmitindo)
#   espelhar.sh abrir    → abre a janela (ou traz para a frente, se já aberta)
#   espelhar.sh parar    → encerra o app e, com ele, a transmissão
# Sinal RTMIN+10 (8 = relógio, 9 = café).

classe=org.gnome.NetworkDisplays

rodando() { pgrep -f '(^|/)gnome-network-displays( |$)' >/dev/null; }

transmitindo() {
    # Miracast: conexão Wi-Fi Direct ativa no NetworkManager
    nmcli -t -f TYPE,STATE device 2>/dev/null | grep -q '^wifi-p2p:connected' && return 0
    # Chromecast: conexão de controle do app com a porta 8009 da TV
    ss -Htnp state established '( dport = :8009 )' 2>/dev/null | grep -q gnome-network
}

case "$1" in
    abrir)
        if rodando; then
            hyprctl dispatch focuswindow "class:^$classe\$" >/dev/null
        else
            setsid -f gnome-network-displays >/dev/null 2>&1 < /dev/null
        fi
        sleep 0.5
        pkill -RTMIN+10 -x waybar
        ;;
    parar)
        pkill -f '(^|/)gnome-network-displays( |$)'
        sleep 0.3
        pkill -RTMIN+10 -x waybar
        ;;
    *)
        if ! rodando; then
            echo '{"text": " ", "class": "desligado"}'
        elif transmitindo; then
            echo '{"text": " ", "class": "ligado"}'
        else
            echo '{"text": " ", "class": "aberto"}'
        fi
        ;;
esac
