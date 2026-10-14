#!/bin/sh
# Faixa atual para a tela de bloqueio: "NEVER MEANT / AMERICAN FOOTBALL"
# (com "PAUSADO / " na frente quando pausada; vazio sem player)
estado=$(playerctl status 2>/dev/null) || exit 0
faixa=$(playerctl metadata --format '{{title}} / {{artist}}' 2>/dev/null) || exit 0
[ "$estado" = "Paused" ] && faixa="PAUSADO / $faixa"
printf '%s\n' "$faixa" | LC_ALL=C.UTF-8 awk '{ s = toupper($0); if (length(s) > 64) s = substr(s, 1, 63) "…"; print s }'
