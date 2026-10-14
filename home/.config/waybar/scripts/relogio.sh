#!/bin/sh
# Relógio da barra: "TER 13 OUT  19:42" (sem depender do locale pt_BR), com o ponto
# terracota quando há notificações e a classe "aberto" com o painel do relógio aberto.
# Atualiza a cada 10 s e na hora, por sinal (pkill -RTMIN+8 waybar).
set -- DOM SEG TER QUA QUI SEX SÁB
shift "$(date +%w)"; dia=$1
set -- JAN FEV MAR ABR MAI JUN JUL AGO SET OUT NOV DEZ
shift "$(( $(date +%-m) - 1 ))"; mes=$1

texto="$dia $(date +%d) $mes   <b>$(date +%H:%M)</b>"
n=$(~/.config/eww/scripts/notificacoes.sh contar 2>/dev/null || echo 0)
[ "${n:-0}" -gt 0 ] && texto="$texto  <span foreground='#BB6848'>■</span>"
classe=""
[ -f "${XDG_RUNTIME_DIR:-/tmp}/af-agenda/aberto" ] && classe="aberto"
printf '{"text": "%s", "class": "%s"}\n' "$texto" "$classe"
