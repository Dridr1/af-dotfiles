#!/bin/sh
# Não perturbe: modo "do-not-disturb" do mako (notificações ficam invisíveis)
if [ "$1" = toggle ]; then makoctl mode -t do-not-disturb >/dev/null; exit; fi
makoctl mode | grep -qx do-not-disturb \
    && echo '{"on":true,"estado":"LIGADO"}' || echo '{"on":false,"estado":"DESLIGADO"}'
