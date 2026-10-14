#!/bin/sh
# Estado do bloco "Modo escuro" da central (a troca é feita por ~/.config/hypr/scripts/tema.sh)
[ "$(cat ~/.config/af-tema/atual 2>/dev/null)" = escuro ] \
    && echo '{"on":true,"estado":"LIGADO"}' || echo '{"on":false,"estado":"DESLIGADO"}'
