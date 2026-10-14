# dotfiles

Ricing do CachyOS + Hyprland com a identidade visual **Adriano Fonseca**: papel, carvão, argila, sálvia e terracota; contornos visíveis, cantos retos e sombras sólidas.

Esboços de origem no Claude Design (projeto "Hyprland Desktop"): `Hyprland Desktop`, `Hyprlock` e `Central de Controle`.

## Instalação

```sh
git clone <este repositório> ~/dotfiles
~/dotfiles/instalar.sh
```

O `instalar.sh` cria atalhos dos lugares de origem (`~/.config/...`) para `home/` deste repositório. O que já existir vai para `~/dotfiles-backup/<data>/`. Pode rodar de novo sem problema.

Programas usados: `hyprland` (config em Lua), `papirus-icon-theme`, `hyprpaper`, `hyprlock`, `hypridle`, `waybar`, `eww` (AUR), `wofi`, `mako`, `kitty`, `zsh` (config do CachyOS), `fastfetch`, `playerctl`, `brightnessctl`, `cliphist`, `grim`, `slurp`, `jq`.

## Estrutura

| Caminho em `home/` | O que é |
|---|---|
| `.config/hypr/` | Hyprland, tela de bloqueio, idle, wallpaper e `scripts/` |
| `.config/waybar/` | Barra flutuante |
| `.config/eww/` | Central de controle |
| `.config/wofi/` | Lançador |
| `.config/mako/` | Notificações |
| `.config/kitty/`, `.config/fastfetch/` | Terminal |
| `.config/gtk-3.0/settings.ini`, `.config/gtk-4.0/` | GTK |
| `.local/share/themes/AF`, `AF-escuro` | Tema GTK3 (regras em `AF/gtk-3.0/base.css`) |
| `.local/share/af-identidade/` | Emblema, ícones, fundos e wallpapers da marca |
| `.local/share/fonts/space/` | Space Grotesk e Space Mono (OFL) |
| `.zshrc`, `.zshenv` | Prompt e PATH |

## Ícones

`gerar-icones.sh` monta os temas de ícones **AF** e **AF-escuro** em `~/.local/share/icons` a partir do Papirus instalado: só as pastas são recoloridas (frente argila, aba argila escura, símbolos carvão); o resto vem do Papirus / Papirus-Dark. Os temas gerados ficam fora do git. Rode de novo depois de atualizar o Papirus.

## Tema claro / escuro

`home/.config/hypr/scripts/tema.sh [toggle|claro|escuro]` — também pelo sol/lua da barra, pelo bloco "Modo escuro" da central ou `SUPER + SHIFT + M`.

Cada componente lê as cores de um link (`cores.css`, `cores`, `_cores.scss`, `hyprpaper.conf`) que aponta para a versão `-claro` ou `-escuro`. Esses links ficam fora do git. Para mudar uma cor, edite os arquivos `cores-claro` / `cores-escuro`.

## Tela de login (sistema)

`sistema/` guarda os arquivos de `/etc` (precisam de root):

- `etc/greetd/config.toml` — tuigreet com cartão carvão, contorno papel e rótulos argila;
- `etc/greetd/af.vtrgb` — paleta AF do console (a mesma do kitty), para os nomes de cor do tuigreet virarem as cores da marca;
- `etc/systemd/system/greetd.service.d/af-cores.conf` — aplica a paleta antes do greetd.

Instale com `sudo ~/dotfiles/sistema/instalar-sistema.sh`; vale a partir do próximo boot. Os arquivos substituídos ganham backup `.antes-af-<data>`.

## Atalhos

Os mesmos do [ML4W](https://github.com/mylinuxforwork/dotfiles), só os que têm programa equivalente aqui. `SUPER + CTRL + K` lista todos.
