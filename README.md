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
| `.local/share/af-identidade/` | Emblema, ícones e fundos da marca |
| `Pictures/Wallpapers/` | Wallpapers (um conjunto por pasta) |
| `.local/share/fonts/space/` | Space Grotesk e Space Mono (OFL) |
| `.zshrc`, `.zshenv` | Prompt e PATH |

## Ícones

`gerar-icones.sh` monta os temas de ícones **AF** e **AF-escuro** em `~/.local/share/icons` a partir do Papirus instalado: só as pastas são recoloridas (frente argila, aba argila escura, símbolos carvão); o resto vem do Papirus / Papirus-Dark. Os temas gerados ficam fora do git. Rode de novo depois de atualizar o Papirus.

## Wallpapers

Ficam em `~/Pictures/Wallpapers`. Cada conjunto é uma pasta com até quatro variantes — `claro-ultrawide`, `claro-16x9`, `escuro-ultrawide`, `escuro-16x9` (png, jpg ou webp); faltando uma, usa a mais próxima. Imagens soltas na pasta também valem, iguais em todos os casos.

Cada monitor recebe a variante da sua proporção (ultrawide acima de 2:1) e do tema atual; trocar o tema troca a variante. `SUPER + CTRL + W` abre o seletor (painel à esquerda: AMBOS / LG / NOTEBOOK, miniaturas, sortear); `SUPER + SHIFT + W` sorteia. Por linha de comando: `home/.config/hypr/scripts/wallpaper.sh [aplicar|definir <conjunto> [ambos|<monitor>]|aleatorio|listar]`. A escolha fica em `~/.config/af-tema/wallpaper/` e o `hyprpaper.conf` é gerado (fora do git).

## Notificações e calendário

O relógio da barra (ou `SUPER + CTRL + C`) abre um painel logo abaixo dele: notificações à esquerda (com horário, × para dispensar e LIMPAR) e calendário à direita (mês com ‹ ›, ponto terracota nos dias com evento, eventos do dia selecionado). O relógio ganha um ponto terracota quando há notificações.

- Notificações: o mako chama `eww/scripts/notificacoes.sh registrar` a cada notificação (`on-notify`); o histórico fica em `~/.local/state/af-notificacoes/` (até 50).
- Calendários (só leitura): links iCal do Google, Outlook ou iCloud em `~/.config/af-calendarios/links` (fora do git). `sudo pacman -S khal vdirsyncer` e depois `hypr/scripts/calendarios.sh configurar` (na primeira vez cria o arquivo de links com instruções). O timer `af-calendarios.timer` sincroniza a cada 15 min; o painel lê os eventos pelo `khal`.

## Tema claro / escuro

`home/.config/hypr/scripts/tema.sh [toggle|claro|escuro]` — também pelo sol/lua da barra, pelo bloco "Modo escuro" da central ou `SUPER + SHIFT + M`.

Cada componente lê as cores de um link (`cores.css`, `cores`, `_cores.scss`) que aponta para a versão `-claro` ou `-escuro`. Esses links ficam fora do git. Para mudar uma cor, edite os arquivos `cores-claro` / `cores-escuro`.

## Tela de login (sistema)

O login usa **greetd + ReGreet** dentro do compositor `cage` (`-m last`: um só monitor, na resolução nativa — os greeters de console espelhavam a imagem do notebook no ultrawide). O tema segue o esboço "ReGreet" do Claude Design: campo argila, cartão carvão com contorno e sombra papel, selo sálvia, Desligar terracota.

| Em `sistema/` | Vai para |
|---|---|
| `etc/greetd/config.toml` | `/etc/greetd/` — comando do greeter |
| `etc/greetd/regreet.toml`, `regreet.css` | `/etc/greetd/` — config e tema do ReGreet |
| `af-login/` | `/usr/local/share/af-login/` — fundo, selo, pictograma porta |
| fontes de `home/.local/share/fonts/space` | `/usr/local/share/fonts/af-space/` |

```sh
sudo pacman -S greetd-regreet cage
sudo ~/dotfiles/sistema/instalar-sistema.sh
```

Vale a partir do próximo boot. Os arquivos substituídos ganham backup `.antes-af-<data>`. Prévia sem sair da sessão: `regreet --demo -c <toml> -s <css>` (com caminhos apontando para `sistema/af-login`).

Limites do ReGreet 0.5: relógio no topo e Reboot / Power Off embaixo ficam centralizados, e os textos dos botões vêm em inglês; o selo é imagem de fundo do cartão e a saudação faz o papel do nome.

## Atalhos

Os mesmos do [ML4W](https://github.com/mylinuxforwork/dotfiles), só os que têm programa equivalente aqui. `SUPER + CTRL + K` lista todos.
