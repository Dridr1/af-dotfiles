#!/bin/sh
# Hora e data da central: {"hora":"20:55","data":"TER / 13 OUT"}
set -- DOM SEG TER QUA QUI SEX SÁB
shift "$(date +%w)"; dia=$1
set -- JAN FEV MAR ABR MAI JUN JUL AGO SET OUT NOV DEZ
shift "$(( $(date +%-m) - 1 ))"; mes=$1
printf '{"hora":"%s","data":"%s / %s %s"}\n' "$(date +%H:%M)" "$dia" "$(date +%d)" "$mes"
