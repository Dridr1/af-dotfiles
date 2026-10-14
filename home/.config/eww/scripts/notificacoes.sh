#!/usr/bin/env bash
# Histórico de notificações para o painel do relógio (mako não guarda horário nem
# permite apagar uma a uma, então o histórico é próprio).
#   notificacoes.sh registrar <id>   chamado pelo mako (on-notify) a cada notificação
#   notificacoes.sh listar           JSON para o eww
#   notificacoes.sh abrir <n>        leva à origem: ação padrão (se ainda ativa) ou janela do app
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
    # o texto já sai quebrado em linhas (~36 caracteres): com quebra automática, o GTK3
    # pede a largura do texto inteiro e a coluna das notificações empurraria o calendário
    jq -c 'def p2: tostring | if length < 2 then "0" + . else . end;
        def quebrar($n): gsub("\\s+"; " ") | split(" ")
            | reduce .[] as $w ([""]; if (.[-1] | length) == 0 then .[-1] = $w
                elif ((.[-1] | length) + 1 + ($w | length)) <= $n then .[-1] += " " + $w
                else . + [$w] end) | join("\n");
        reverse | to_entries | map(.value + {idx: ((.key + 1) | p2),
            texto: (.value | if (.app | ascii_downcase) == (.titulo | ascii_downcase) or .titulo == "" then .corpo
                             elif .corpo == "" then .titulo
                             else .titulo + " / " + .corpo end | quebrar(36))})
        | {total: length, totalfmt: (length | p2), itens: .}' "$log"
}

case "${1:-}" in
    registrar)
        n=$(makoctl list -j | jq -c --argjson id "${2:?id}" '.[] | select(.id == $id)')
        [ -n "$n" ] || exit 0
        jq -c --argjson n "$n" --arg quando "$(date +%H:%M)" --arg dia "$(date +%F)" --argjson max "$max" \
            '. + [{n: ((map(.n) | max // 0) + 1),
                   app: ($n.app_name // "" | if . == "" or . == "notify-send" then ($n.summary // "") else . end),
                   titulo: ($n.summary // ""), corpo: ($n.body // ""), quando: $quando, dia: $dia,
                   id: $n.id, origem: ($n.app_name // ""), entrada: ($n.desktop_entry // ""),
                   acao: ($n.actions | has("default"))}]
             | .[-$max:]' "$log" | gravar
        avisar ;;
    listar)    listar ;;
    abrir)
        item=$(jq -c --argjson n "${2:?n}" '.[] | select(.n == $n)' "$log")
        [ -n "$item" ] || exit 0
        ~/.config/eww/scripts/agenda.sh close
        jq -c --argjson n "$2" 'map(select(.n != $n))' "$log" | gravar
        avisar
        id=$(jq -r '.id // empty' <<<"$item")
        # 1) ainda ativa no mako e com ação padrão: o mesmo que clicar no pop-up
        if [ -n "$id" ] && [ "$(jq -r '.acao // false' <<<"$item")" = true ] &&
           makoctl list -j | jq -e --argjson id "$id" 'any(.[]; .id == $id)' >/dev/null; then
            makoctl invoke -n "$id" default && exit 0
        fi
        # 2) senão, a janela do app: classe igual ao desktop entry / nome do app; com várias,
        #    a que tem o título da notificação no nome, ou a usada mais recentemente
        janela=$(hyprctl clients -j | jq -r --argjson it "$item" '
            ([($it.entrada // ""), ($it.origem // ""), ($it.app // ""), (($it.entrada // "") | split(".") | last // "")]
              | map(ascii_downcase | select(. != ""))) as $nomes
            | ($it.titulo // "" | ascii_downcase) as $tit
            | map(select((.class // "" | ascii_downcase) as $c | (.initialClass // "" | ascii_downcase) as $i
                         | $nomes | any(. == $c or . == $i)))
            | sort_by([(if $tit != "" and (.title // "" | ascii_downcase | contains($tit)) then 0 else 1 end),
                       .focusHistoryID])
            | first | .address // empty')
        if [ -n "$janela" ]; then
            hyprctl dispatch "hl.dsp.focus({ window = 'address:$janela' })" >/dev/null
        elif [ -n "$(jq -r '.entrada // empty' <<<"$item")" ]; then
            setsid gtk-launch "$(jq -r .entrada <<<"$item")" >/dev/null 2>&1 &
        fi ;;
    dispensar) jq -c --argjson n "${2:?n}" 'map(select(.n != $n))' "$log" | gravar; avisar ;;
    limpar)    echo '[]' | gravar; avisar ;;
    contar)    jq 'length' "$log" ;;
    *) sed -n '2,8p' "$0" >&2; exit 1 ;;
esac
