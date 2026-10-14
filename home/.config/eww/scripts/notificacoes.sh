#!/usr/bin/env bash
# Histórico de notificações para o painel do relógio (mako não guarda horário nem
# permite apagar uma a uma, então o histórico é próprio).
#   notificacoes.sh registrar <id>   chamado pelo mako (on-notify) a cada notificação
#   notificacoes.sh listar           JSON para o eww
#   notificacoes.sh dispensar <n>    remove a notificação de número interno n
#   notificacoes.sh limpar           apaga tudo
#   notificacoes.sh contar           quantas há (usado pela waybar)
set -euo pipefail

dir="${XDG_STATE_HOME:-$HOME/.local/state}/af-notificacoes"
log="$dir/historico.json"
max=50
mkdir -p "$dir"
[ -s "$log" ] || echo '[]' > "$log"

gravar() { local tmp; tmp=$(mktemp "$dir/.tmp.XXXX"); cat > "$tmp"; mv "$tmp" "$log"; }
avisar() {   # atualiza o ponto da waybar e o painel, se estiver aberto
    pkill -RTMIN+8 -x waybar 2>/dev/null || true
    if eww active-windows 2>/dev/null | grep -q '^agenda:'; then
        eww update notificacoes="$(listar)" 2>/dev/null || true
    fi
}

listar() {
    jq -c 'def p2: tostring | if length < 2 then "0" + . else . end;
        reverse | to_entries | map(.value + {idx: ((.key + 1) | p2),
            texto: (.value | if (.app | ascii_downcase) == (.titulo | ascii_downcase) or .titulo == "" then .corpo
                             elif .corpo == "" then .titulo
                             else .titulo + " / " + .corpo end)})
        | {total: length, totalfmt: (length | p2), itens: .}' "$log"
}

case "${1:-}" in
    registrar)
        n=$(makoctl list -j | jq -c --argjson id "${2:?id}" '.[] | select(.id == $id)')
        [ -n "$n" ] || exit 0
        jq -c --argjson n "$n" --arg quando "$(date +%H:%M)" --arg dia "$(date +%F)" --argjson max "$max" \
            '. + [{n: ((map(.n) | max // 0) + 1),
                   app: ($n.app_name // "" | if . == "" or . == "notify-send" then ($n.summary // "") else . end),
                   titulo: ($n.summary // ""), corpo: ($n.body // ""), quando: $quando, dia: $dia}]
             | .[-$max:]' "$log" | gravar
        avisar ;;
    listar)    listar ;;
    dispensar) jq -c --argjson n "${2:?n}" 'map(select(.n != $n))' "$log" | gravar; avisar ;;
    limpar)    echo '[]' | gravar; avisar ;;
    contar)    jq 'length' "$log" ;;
    *) sed -n '2,8p' "$0" >&2; exit 1 ;;
esac
