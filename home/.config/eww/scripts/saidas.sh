#!/bin/sh
# Saídas de áudio para a central.
#   saidas.sh          → {"atual":"…","lista":[{"idx":"01","nome":"…","rotulo":"…","padrao":true}]}
#   saidas.sh set NOME → vira a saída padrão e leva junto o que está tocando
if [ "$1" = set ] && [ -n "$2" ]; then
    pactl set-default-sink "$2"
    pactl -f json list sink-inputs | jq -r '.[].index' | while read -r i; do
        pactl move-sink-input "$i" "$2" 2>/dev/null
    done
    exit
fi

padrao=$(pactl get-default-sink)
pactl -f json list sinks | jq -c --arg p "$padrao" '
    def rotulo:
        sub(" \\((Stereo|Mono|Surround[^)]*)\\)$"; "")
        | if test("\\[(?<m>[^]]+)\\]") then (capture("\\[(?<m>[^]]+)\\]").m + " / HDMI")
          elif test("HDMI|DisplayPort") then "HDMI / " + (capture("(?<n>(HDMI|DisplayPort) [0-9]+)")?.n // "saída")
          elif test("Speaker") and test("Ryzen|HD Audio|sof|Realtek|Generic") then "Notebook / alto-falantes"
          elif test("Headphones") and test("Ryzen|HD Audio|sof|Realtek|Generic") then "Notebook / fones"
          else sub(" (Headphones|Line) .*$"; "") end;
    [ .[] | select([.ports[]?.availability] | all(. != "not available")) ]
    | to_entries
    | map({ idx: ((.key + 1) | tostring | if length < 2 then "0" + . else . end),
            nome: .value.name,
            rotulo: (.value.description | rotulo),
            padrao: (.value.name == $p) })
    | { atual: ((map(select(.padrao)) | first | .rotulo) // "Nenhuma"), lista: . }'
