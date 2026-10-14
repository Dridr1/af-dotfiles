#!/bin/sh
# Lista os atalhos com descrição em um menu wofi (SUPER + CTRL + K)
hyprctl binds -j | jq -r '
    def mods: [ (if .modmask / 64 | floor % 2 == 1 then "SUPER" else empty end),
                (if .modmask / 4  | floor % 2 == 1 then "CTRL"  else empty end),
                (if .modmask / 8  | floor % 2 == 1 then "ALT"   else empty end),
                (if .modmask      % 2 == 1         then "SHIFT" else empty end) ];
    .[] | select(.description != "") |
    ((mods + [.key]) | join(" + ")) + "  /  " + .description' \
| wofi --dmenu --prompt "Atalhos" --width 640 --height 600 --cache-file /dev/null >/dev/null
