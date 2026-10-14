#!/bin/bash
# Faixa atual (segue o player com playerctl -F): status, título, artista e capa local
emitir() { jq -nc --arg s "$1" --arg t "$2" --arg a "$3" --arg c "$4" \
    '{status: $s, titulo: $t, artista: $a, capa: ($c | sub("^file://"; "") | if startswith("/") then . else "" end)}'; }
emitir "" "" "" ""
playerctl -F metadata --format $'{{status}}\t{{title}}\t{{artist}}\t{{mpris:artUrl}}' 2>/dev/null |
while IFS=$'\t' read -r status titulo artista capa; do
    emitir "$status" "$titulo" "$artista" "$capa"
done
