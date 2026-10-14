#!/usr/bin/env bash
# Instala a config de sistema do login: greetd + ReGreet (visual padrão) no cage.
# Antes: sudo pacman -S greetd-regreet cage
# Rode com sudo:  sudo ~/dotfiles/sistema/instalar-sistema.sh
# Vale a partir do próximo boot. NÃO reinicie o greetd com a sessão aberta:
# isso encerra a sessão gráfica.
set -euo pipefail

[ "$(id -u)" -eq 0 ] || { echo "Rode com sudo." >&2; exit 1; }
aqui="$(cd "$(dirname "$0")" && pwd)"
data=$(date +%Y-%m-%d_%H-%M-%S)

# Sem o greeter instalado, a config nova deixaria o login quebrado
for p in regreet cage; do
    command -v "$p" >/dev/null || { echo "Falta $p: sudo pacman -S greetd-regreet cage" >&2; exit 1; }
done

# Um config.toml inválido também impede o login
python3 -c "import tomllib, sys; tomllib.load(open(sys.argv[1], 'rb'))" "$aqui/etc/greetd/config.toml"

destino=/etc/greetd/config.toml
if [ -f "$destino" ] && ! cmp -s "$aqui/etc/greetd/config.toml" "$destino"; then
    cp -a "$destino" "$destino.antes-regreet-$data"
    echo "backup  $destino.antes-regreet-$data"
fi
install -D -m 644 "$aqui/etc/greetd/config.toml" "$destino"
echo "ok      $destino"

echo
echo "Pronto. O ReGreet aparece no próximo boot."
echo "Se algo der errado: CTRL + ALT + F2, entre pelo terminal e restaure"
echo "$destino.antes-regreet-$data"
