#!/usr/bin/env bash
# Gera os temas de ícones AF (claro) e AF-escuro em ~/.local/share/icons a partir do
# Papirus instalado: só as pastas (places) são recoloridas em argila; o resto é
# herdado do Papirus / Papirus-Dark. Rode de novo após atualizar o Papirus.
set -euo pipefail

papirus=/usr/share/icons/Papirus
[ -d "$papirus" ] || { echo "Papirus não encontrado: sudo pacman -S papirus-icon-theme" >&2; exit 1; }

destino="$HOME/.local/share/icons"
claro="$destino/AF"
escuro="$destino/AF-escuro"
rm -rf "$claro" "$escuro"
mkdir -p "$claro" "$escuro"

# azul do Papirus → paleta AF
recolorir() {
    sed -e 's/#5294e2/#d4a78b/Ig' \
        -e 's/#4877b1/#b48b70/Ig' \
        -e 's/#1d344f/#20211f/Ig' \
        -e 's/#e4e4e4/#ded7cb/Ig' \
        -e 's/#ffffff/#f2efe7/Ig' "$1"
}

dirs=()
atalhos=()   # tamanhos cujo places/ no Papirus é um atalho para outro tamanho (ex.: 128x128 → 64x64)
for places in "$papirus"/*/places; do
    tam=$(basename "$(dirname "$places")")
    [ "$tam" = symbolic ] && continue
    if [ -L "$places" ]; then atalhos+=("$tam"); continue; fi
    mkdir -p "$claro/$tam/places"
    # Os nomes padrão (folder.svg, user-home.svg…) são links para as versões *-blue*;
    # aqui viram arquivos com a cor argila.
    while IFS= read -r -d '' link; do
        alvo=$(readlink "$link")
        case "$alvo" in *-blue*) ;; *) continue ;; esac
        [ -f "$places/$alvo" ] || continue
        recolorir "$places/$alvo" > "$claro/$tam/places/$(basename "$link")"
    done < <(find "$places" -maxdepth 1 -type l -name '*.svg' -print0)
    if [ -n "$(ls -A "$claro/$tam/places")" ]; then
        dirs+=("$tam/places")
        mkdir -p "$escuro/$tam"
        ln -s "../../AF/$tam/places" "$escuro/$tam/places"
    else
        rmdir "$claro/$tam/places" "$claro/$tam"
    fi
done

for tam in "${atalhos[@]}"; do
    alvo=$(readlink "$papirus/$tam/places")             # ../64x64/places
    [ -d "$claro/$(basename "$(dirname "$alvo")")/places" ] || continue   # o tamanho de destino foi gerado?
    mkdir -p "$claro/$tam" "$escuro/$tam"
    ln -s "$alvo" "$claro/$tam/places"
    ln -s "../../AF/$tam/places" "$escuro/$tam/places"
    dirs+=("$tam/places")
done

# index.theme: cabeçalho próprio + seções de diretório copiadas do Papirus
secoes() {
    for d in "${dirs[@]}"; do
        awk -v sec="[$d]" '$0 == sec { on = 1; print; next } /^\[/ { on = 0 } on' "$papirus/index.theme"
        echo
    done
}
lista=$(IFS=,; echo "${dirs[*]}")
cat > "$claro/index.theme" <<EOF
[Icon Theme]
Name=AF
Comment=Papirus com pastas na paleta Adriano Fonseca (argila)
Inherits=Papirus-Light,Papirus,Adwaita,hicolor
Directories=$lista

$(secoes)
EOF
sed -e 's/^Name=AF$/Name=AF-escuro/' -e 's/^Inherits=Papirus-Light,Papirus,/Inherits=Papirus-Dark,Papirus,/' \
    "$claro/index.theme" > "$escuro/index.theme"

gtk-update-icon-cache -q -f -t "$claro" 2>/dev/null || true
gtk-update-icon-cache -q -f -t "$escuro" 2>/dev/null || true
echo "Temas AF e AF-escuro gerados em $destino (${#dirs[@]} tamanhos)."
