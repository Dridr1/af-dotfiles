#!/bin/sh
# Painel do relógio: notificações + calendário (eww), no monitor focado.
#   agenda.sh [toggle] | close | mes <+1|-1> | dia <AAAA-MM-DD>
# Mesmo esquema da central: carimbos de tempo evitam corrida com clique-fora.sh.
dir="${XDG_RUNTIME_DIR:-/tmp}/af-agenda"; mkdir -p "$dir"
s=~/.config/eww/scripts
agora() { awk '{ printf "%d", $1 * 1000 }' /proc/uptime; }
aberta() { eww active-windows 2>/dev/null | grep -q '^agenda:'; }
desloc() { cat "$dir/desloc" 2>/dev/null || echo 0; }
sel() { cat "$dir/sel" 2>/dev/null || date +%F; }
calendario() { eww update calendario="$(python3 -I $s/calendario.py "$(desloc)" "$(sel)")"; }
barra() { pkill -RTMIN+8 -x waybar 2>/dev/null || true; }   # relógio da barra marca o painel aberto

fechar() {
    eww close agenda >/dev/null 2>&1
    rm -f "$dir/aberto"
    agora > "$dir/fechada"
    barra
}

eww ping >/dev/null 2>&1 || { eww daemon; sleep 0.5; }

# Trava: um agenda.sh por vez. Dois toques seguidos (relógio + atalho, clique
# duplo) disparavam dois `eww open` juntos e o painel ficava órfão na tela.
# Vem depois do `eww daemon` para o daemon não herdar o fd 9 (e a trava).
exec 9>"$dir/trava"
case "${1:-toggle}" in
    toggle) flock -n 9 || exit 0 ;;   # outro toggle em andamento: ignora o toque
    *)      flock -w 6 9 || exit 1 ;;
esac

case "${1:-toggle}" in
    close) aberta && fechar; exit 0 ;;
    mes)
        echo $(( $(desloc) + ${2:-0} )) > "$dir/desloc"
        calendario ;;
    dia)
        echo "$2" > "$dir/sel"
        calendario ;;
    toggle)
        if aberta; then fechar; exit; fi
        [ -f "$dir/fechada" ] && [ $(( $(agora) - $(cat "$dir/fechada") )) -lt 500 ] && exit
        pkill -x wofi
        $s/central.sh close
        $s/papeis.sh close
        echo 0 > "$dir/desloc"; date +%F > "$dir/sel"
        rm -f "$dir"/eventos-*.json   # eventos frescos a cada abertura
        eww update notificacoes="$($s/notificacoes.sh listar)"
        calendario
        mon=$(hyprctl monitors -j | jq -r '.[] | select(.focused) | .model')   # o eww identifica pelo modelo
        # com tempo-limite: um open pendurado seguraria a trava para sempre
        if ! timeout 5 eww open agenda --screen "$mon" >/dev/null; then
            logger -t agenda.sh "eww open agenda não respondeu em 5 s"
            fechar; exit 1
        fi
        agora > "$dir/aberta"; touch "$dir/aberto"
        barra
        ;;
esac
