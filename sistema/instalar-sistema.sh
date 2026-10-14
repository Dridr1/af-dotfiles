#!/usr/bin/env bash
# Instala a tela de login: greetd + ReGreet no cage, com o tema AF.
# Antes: sudo pacman -S greetd-regreet cage
# Rode com sudo:  sudo ~/dotfiles/sistema/instalar-sistema.sh
# Vale a partir do próximo boot. NÃO reinicie o greetd com a sessão aberta:
# isso encerra a sessão gráfica.
set -euo pipefail

[ "$(id -u)" -eq 0 ] || { echo "Rode com sudo." >&2; exit 1; }
aqui="$(cd "$(dirname "$0")" && pwd)"
repo="$(dirname "$aqui")"
data=$(date +%Y-%m-%d_%H-%M-%S)

# Sem o greeter instalado, a config nova deixaria o login quebrado
for p in regreet cage; do
    command -v "$p" >/dev/null || { echo "Falta $p: sudo pacman -S greetd-regreet cage" >&2; exit 1; }
done

# TOML inválido também impede o login
for t in config.toml regreet.toml; do
    python3 -c "import tomllib, sys; tomllib.load(open(sys.argv[1], 'rb'))" "$aqui/etc/greetd/$t"
done

instalar() {   # instalar <origem> <destino>: com backup do que for substituído
    if [ -f "$2" ] && ! cmp -s "$1" "$2"; then
        cp -a "$2" "$2.antes-af-$data"
        echo "backup  $2.antes-af-$data"
    fi
    install -D -m 644 "$1" "$2"
    echo "ok      $2"
}

instalar "$aqui/etc/greetd/config.toml"  /etc/greetd/config.toml
instalar "$aqui/etc/greetd/regreet.toml" /etc/greetd/regreet.toml
instalar "$aqui/etc/greetd/regreet.css"  /etc/greetd/regreet.css

# Imagens e fontes em /usr/local/share: o greeter roda como "greeter" e não lê a home
for f in fundo.png selo.png porta.png; do
    install -D -m 644 "$aqui/af-login/$f" "/usr/local/share/af-login/$f"
done
echo "ok      /usr/local/share/af-login/"
install -d -m 755 /usr/local/share/fonts/af-space
install -m 644 "$repo"/home/.local/share/fonts/space/*.ttf /usr/local/share/fonts/af-space/
fc-cache -f /usr/local/share/fonts >/dev/null
echo "ok      /usr/local/share/fonts/af-space/"

echo
echo "Pronto. A tela nova aparece no próximo boot."
echo "Se algo der errado: CTRL + ALT + F2, entre pelo terminal e restaure os"
echo "arquivos .antes-af-$data em /etc/greetd."
