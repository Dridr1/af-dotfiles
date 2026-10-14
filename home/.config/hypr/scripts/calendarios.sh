#!/usr/bin/env bash
# Calendários (só leitura) para o painel do relógio: links iCal → vdirsyncer → khal.
#
# Os links ficam em ~/.config/af-calendarios/links (fora do git: cada link privado
# dá acesso de leitura à agenda). Uma linha por calendário:  nome  link
#
#   calendarios.sh configurar   gera as configs do vdirsyncer e do khal, sincroniza
#                               e liga o timer (af-calendarios.timer, a cada 15 min)
#   calendarios.sh sync         baixa de novo (o timer chama este)
set -euo pipefail

links="$HOME/.config/af-calendarios/links"
dados="$HOME/.local/share/af-calendarios"
vconf="$HOME/.config/vdirsyncer/config"
kconf="$HOME/.config/khal/config"

modelo() {
    mkdir -p "$(dirname "$links")"
    cat > "$links" <<'EOF'
# Calendários do painel do relógio (só leitura). Uma linha por calendário:
#   nome  link
# nome: uma palavra, sem espaços (ex.: pessoal, trabalho, feriados)
# link: o endereço iCal privado / publicado do calendário
#   Google Agenda: Configurações › (agenda) › Integrar agenda › Endereço secreto no formato iCal
#   Outlook:       Configurações › Calendário › Calendários compartilhados › Publicar › link ICS
#   iCloud:        app Calendário › (i) do calendário › Calendário Público › copiar link (webcal://…)
# Depois de editar:  ~/.config/hypr/scripts/calendarios.sh configurar
EOF
    chmod 600 "$links"
}

entradas() { grep -vE '^\s*(#|$)' "$links" | awk '{ print $1, $2 }'; }

configurar() {
    command -v vdirsyncer >/dev/null && command -v khal >/dev/null || {
        echo "Instale antes: sudo pacman -S khal vdirsyncer" >&2; exit 1; }
    [ -f "$links" ] || { modelo; echo "Criei $links — preencha os links e rode de novo."; exit 0; }
    [ -n "$(entradas)" ] || { echo "Nenhum calendário em $links." >&2; exit 1; }

    mkdir -p "$(dirname "$vconf")" "$(dirname "$kconf")" "$dados/status"
    {
        echo "# Gerado por ~/.config/hypr/scripts/calendarios.sh — edite $links"
        echo "[general]"
        echo "status_path = \"$dados/status\""
        while read -r nome url; do
            url=${url/#webcal:/https:}
            mkdir -p "$dados/$nome"
            cat <<EOF

[pair $nome]
a = "${nome}_remoto"
b = "${nome}_local"
collections = null
conflict_resolution = "a wins"

[storage ${nome}_remoto]
type = "http"
url = "$url"

[storage ${nome}_local]
type = "filesystem"
path = "$dados/$nome"
fileext = ".ics"
EOF
        done < <(entradas)
    } > "$vconf"
    chmod 600 "$vconf"

    {
        echo "# Gerado por ~/.config/hypr/scripts/calendarios.sh — edite $links"
        echo "[calendars]"
        while read -r nome _; do
            printf '[[%s]]\npath = %s\ntype = calendar\nreadonly = True\n' "$nome" "$dados/$nome"
        done < <(entradas)
        cat <<'EOF'

[locale]
timeformat = %H:%M
dateformat = %Y-%m-%d
longdateformat = %Y-%m-%d
datetimeformat = %Y-%m-%d %H:%M
longdatetimeformat = %Y-%m-%d %H:%M
firstweekday = 0
EOF
    } > "$kconf"

    # com collections = null o discover não pergunta nada (e "yes |" quebrava com pipefail)
    vdirsyncer discover < /dev/null >/dev/null
    sync
    systemctl --user daemon-reload
    systemctl --user enable --now af-calendarios.timer >/dev/null 2>&1 || true
    echo "Pronto: $(entradas | wc -l) calendário(s), sincronizados a cada 15 min."
}

sync() {
    vdirsyncer sync >/dev/null
    rm -f "${XDG_RUNTIME_DIR:-/tmp}"/af-agenda/eventos-*.json   # cache do painel
    # painel aberto: atualiza o calendário
    if eww active-windows 2>/dev/null | grep -q '^agenda:'; then
        ~/.config/eww/scripts/agenda.sh mes 0 || true
    fi
}

case "${1:-}" in
    configurar) configurar ;;
    sync)       sync ;;
    *) sed -n '2,10p' "$0" >&2; exit 1 ;;
esac
