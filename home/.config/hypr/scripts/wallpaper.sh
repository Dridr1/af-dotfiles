#!/usr/bin/env bash
# Wallpapers por monitor, seguindo o tema claro/escuro.
#
# Pasta: ~/Pictures/Wallpapers
#   <conjunto>/claro-ultrawide.png  claro-16x9.png  escuro-ultrawide.png  escuro-16x9.png
#   (faltando uma variante, usa a mais próxima) ou imagens soltas, iguais em tudo.
#   Opcional: <conjunto>/rotulo com o nome exibido no seletor (ex.: PS1).
#
#   wallpaper.sh aplicar                 aplica o conjunto escolhido de cada monitor
#   wallpaper.sh definir <conj> [alvo]   alvo: ambos (padrão) ou o nome do monitor
#   wallpaper.sh aleatorio               sorteia um conjunto para os dois monitores
#   wallpaper.sh listar                  JSON para o seletor (eww)
set -euo pipefail

pasta="$HOME/Pictures/Wallpapers"
estado="$HOME/.config/af-tema/wallpaper"
cache="$HOME/.cache/af-wallpapers"
padrao=emblema
mkdir -p "$estado" "$cache"

tema() { cat "$HOME/.config/af-tema/atual" 2>/dev/null || echo claro; }

# conjuntos: subpastas e imagens soltas (nome sem extensão)
conjuntos() {
    find -L "$pasta" -mindepth 1 -maxdepth 1 \( -type d -o -iname '*.png' -o -iname '*.jpg' -o -iname '*.jpeg' -o -iname '*.webp' \) \
        -printf '%f\n' | sed -E 's/\.(png|jpe?g|webp)$//I' | sort -u
}

# arquivo do conjunto para <tema> <formato>, com recuos quando faltar a variante
arquivo() {
    local c=$1 t=$2 f=$3 outro_t outro_f cand
    if [ -d "$pasta/$c" ]; then
        [ "$t" = claro ] && outro_t=escuro || outro_t=claro
        [ "$f" = ultrawide ] && outro_f=16x9 || outro_f=ultrawide
        for cand in "$t-$f" "$t-$outro_f" "$outro_t-$f" "$outro_t-$outro_f"; do
            for ext in png jpg jpeg webp; do
                [ -f "$pasta/$c/$cand.$ext" ] && { echo "$pasta/$c/$cand.$ext"; return; }
            done
        done
        find -L "$pasta/$c" -maxdepth 1 -type f \( -iname '*.png' -o -iname '*.jpg' -o -iname '*.jpeg' -o -iname '*.webp' \) | sort | head -1
    else
        find -L "$pasta" -maxdepth 1 -type f -name "$c.*" | head -1
    fi
}

# monitores: "nome formato" (ultrawide quando a proporção passa de 2:1)
monitores() {
    hyprctl monitors -j | jq -r '.[] | "\(.name) \(if (.width / .height) > 2 then "ultrawide" else "16x9" end)"'
}

escolhido() {   # conjunto salvo para o monitor (ou o padrão, se sumiu)
    local c
    c=$(cat "$estado/$1" 2>/dev/null || echo "$padrao")
    conjuntos | grep -qxF "$c" && echo "$c" || echo "$padrao"
}

aplicar() {
    local t conf mon fmt arq
    t=$(tema)
    conf="$HOME/.config/hypr/hyprpaper.conf"
    {
        echo "# Gerado por scripts/wallpaper.sh — não edite (escolha pelo seletor: SUPER + CTRL + W)"
        while read -r mon fmt; do
            arq=$(arquivo "$(escolhido "$mon")" "$t" "$fmt")
            [ -n "$arq" ] || continue
            hyprctl hyprpaper wallpaper "$mon,$arq" >/dev/null 2>&1 || true
            printf 'wallpaper {\n    monitor = %s\n    path = %s\n    fit_mode = cover\n}\n\n' "$mon" "$arq"
        done < <(monitores)
        echo "splash = false"
    } > "$conf.tmp" && mv "$conf.tmp" "$conf"
}

definir() {
    local c=$1 alvo=${2:-ambos} mon fmt
    conjuntos | grep -qxF "$c" || { echo "conjunto não encontrado: $c" >&2; exit 1; }
    if [ "$alvo" = ambos ]; then
        while read -r mon fmt; do echo "$c" > "$estado/$mon"; done < <(monitores)
    else
        echo "$c" > "$estado/$alvo"
    fi
    aplicar
}

miniatura() {   # miniatura 16:9 do conjunto no tema atual (gerada uma vez)
    local c=$1 t=$2 arq mini
    arq=$(arquivo "$c" "$t" 16x9)
    mini="$cache/$(printf '%s' "$arq" | md5sum | cut -c1-12).png"
    [ -f "$mini" ] && [ "$mini" -nt "$arq" ] || \
        magick "$arq" -resize '336x189^' -gravity center -extent 336x189 "$mini"
    echo "$mini"
}

listar() {
    local t i=0 c mini usado json="[]" mons
    t=$(tema)
    # monitores com rótulo amigável: notebook (eDP) ou a marca do monitor externo
    mons=$(hyprctl monitors -j | jq -c '[.[] | {nome: .name,
        rotulo: (if (.name | startswith("eDP")) then "NOTEBOOK" else (.make | split(" ")[0] | ascii_upcase) end)}]')
    while read -r c; do
        [ -n "$c" ] || continue
        i=$((i + 1))
        mini=$(miniatura "$c" "$t")
        usado=$(jq -c --arg c "$c" '[.[] | .nome]' <<<"$mons" | jq -r '.[]' | while read -r m; do
            if [ "$(escolhido "$m")" = "$c" ]; then echo "$m"; fi; done | jq -R . | jq -sc .)
        rot=$(cat "$pasta/$c/rotulo" 2>/dev/null || true)
        json=$(jq -c --arg c "$c" --arg rot "$rot" --arg mini "$mini" --argjson usado "$usado" --argjson mons "$mons" \
            --arg idx "$(printf '%02d' $i)" '. + [{
                nome: $c,
                rotulo: (if $rot != "" then $rot else (($c[0:1] | ascii_upcase) + $c[1:]) end),
                idx: $idx,
                miniatura: $mini,
                usado: ([$mons[] | select(.nome as $n | $usado | index($n)) | .rotulo] | join(" · ")),
                ativo: ({ambos: (($usado | length) == ($mons | length))}
                        + ([$mons[] | {(.nome): (.nome as $n | $usado | index($n) != null)}] | add))
            }]' <<<"$json")
    done < <(conjuntos)
    # linhas de duas miniaturas para o seletor
    jq -c --argjson mons "$mons" '{total: length, monitores: $mons,
        linhas: [range(0; length; 2) as $k | .[$k:$k + 2]]}' <<<"$json"
}

case "${1:-}" in
    aplicar)   aplicar ;;
    definir)   definir "${2:?conjunto}" "${3:-ambos}" ;;
    aleatorio)
        atual=$(escolhido "$(monitores | head -1 | cut -d' ' -f1)")
        novo=$(conjuntos | grep -vxF "$atual" | shuf -n1 || true)
        definir "${novo:-$atual}" ambos ;;
    listar)    listar ;;
    *) sed -n '2,13p' "$0" >&2; exit 1 ;;
esac
