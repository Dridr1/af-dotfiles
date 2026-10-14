#!/usr/bin/env bash
# Instala os arquivos de sistema do ricing AF (tela de login greetd + tuigreet).
# Rode com sudo:  sudo ~/dotfiles/sistema/instalar-sistema.sh
# Vale a partir do próximo login/boot. NÃO reinicie o greetd com a sessão aberta:
# isso encerra a sessão gráfica.
set -euo pipefail

[ "$(id -u)" -eq 0 ] || { echo "Rode com sudo." >&2; exit 1; }
aqui="$(cd "$(dirname "$0")" && pwd)"
data=$(date +%Y-%m-%d_%H-%M-%S)

# Confere a config antes de trocar: um config.toml inválido impede o login
python3 -c "import tomllib, sys; tomllib.load(open(sys.argv[1], 'rb'))" "$aqui/etc/greetd/config.toml"

instalar() {   # instalar <caminho relativo a etc/> <modo>
    origem="$aqui/etc/$1"; destino="/etc/$1"
    if [ -f "$destino" ] && ! cmp -s "$origem" "$destino"; then
        cp -a "$destino" "$destino.antes-af-$data"
        echo "backup  $destino.antes-af-$data"
    fi
    install -D -m "$2" "$origem" "$destino"
    echo "ok      $destino"
}

instalar greetd/af.vtrgb 644
instalar greetd/config.toml 644
instalar systemd/system/greetd.service.d/af-cores.conf 644
systemctl daemon-reload

echo
echo "Pronto. A tela de login nova aparece no próximo boot (ou saindo da sessão)."
echo "Se algo der errado: CTRL + ALT + F2, entre pelo terminal e restaure o backup"
echo "de /etc/greetd/config.toml (arquivo .antes-af-$data)."
