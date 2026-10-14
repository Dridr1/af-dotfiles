#!/bin/sh
# Data e hora no formato do esboço: "TER 13 OUT  19:42" (sem depender do locale pt_BR)
set -- DOM SEG TER QUA QUI SEX SÁB
shift "$(date +%w)"; dia=$1
set -- JAN FEV MAR ABR MAI JUN JUL AGO SET OUT NOV DEZ
shift "$(( $(date +%-m) - 1 ))"; mes=$1
printf '%s %s %s   <b>%s</b>\n' "$dia" "$(date +%d)" "$mes" "$(date +%H:%M)"
