#!/bin/sh
# Data por extenso para a tela de bloqueio: "TERÇA / 13 DE OUTUBRO / 2026"
set -- DOMINGO SEGUNDA TERÇA QUARTA QUINTA SEXTA SÁBADO
shift "$(date +%w)"; dia=$1
set -- JANEIRO FEVEREIRO MARÇO ABRIL MAIO JUNHO JULHO AGOSTO SETEMBRO OUTUBRO NOVEMBRO DEZEMBRO
shift "$(( $(date +%-m) - 1 ))"; mes=$1
printf '%s / %s DE %s / %s\n' "$dia" "$(date +%d)" "$mes" "$(date +%Y)"
