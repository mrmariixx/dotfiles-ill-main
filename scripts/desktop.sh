#!/bin/sh

wallpapers=${XDG_CONFIG_HOME:-"$HOME/.config"}/hypr/wallpapers
state=${XDG_STATE_HOME:-"$HOME/.local/state"}/dotfiles-ill
umask 077

has() { command -v "$1" >/dev/null 2>&1; }

menu() {
    wofi --dmenu --no-custom-entry --define allow_images=false --cache-file /dev/null --prompt "$1"
}

case ${1-} in
    autostart)
        if has wl-paste && has cliphist; then
            wl-paste --type text --watch cliphist store &
            wl-paste --type image --watch cliphist store &
        fi
        has awww && has awww-daemon || exit 0
        picture=LIKED.webp
        if [ -r "$state/wallpaper" ]; then
            IFS= read -r picture < "$state/wallpaper"
        fi
        case $picture in ''|*/*) picture=LIKED.webp ;; esac
        if [ ! -f "$wallpapers/$picture" ]; then
            picture=${picture%.*}.webp
        fi
        [ -f "$wallpapers/$picture" ] || picture=LIKED.webp
        awww-daemon --no-cache &
        for attempt in 1 2 3 4 5; do
            if awww query >/dev/null 2>&1; then
                exec awww img --transition-type none -- "$wallpapers/$picture"
            fi
            sleep 1
        done
        exit 1
        ;;
    wallpapers)
        picture=$(
            for file in "$wallpapers"/*; do
                [ -f "$file" ] && printf '%s\n' "${file##*/}"
            done | menu Wallpaper
        ) || exit 0
        case $picture in ''|*/*) exit 1 ;; esac
        [ -f "$wallpapers/$picture" ] || exit 1
        awww img --transition-type none -- "$wallpapers/$picture" || exit
        mkdir -p "$state" || exit
        selection=$(mktemp "$state/wallpaper.XXXXXX") || exit
        if printf '%s\n' "$picture" > "$selection" && mv -f -- "$selection" "$state/wallpaper"; then
            exit 0
        fi
        rm -f -- "$selection"
        exit 1
        ;;
    themes)
        theme=$(printf '%s\n' "Mono" "Cherry Crush" | menu Theme) || exit 0
        case $theme in
            Mono) exec hyprctl eval 'set_border_theme("mono")' ;;
            'Cherry Crush') exec hyprctl eval 'set_border_theme("cherry")' ;;
        esac
        ;;
    clipboard)
        entries=$(cliphist list) || exit
        [ -n "$entries" ] || exit 0
        entry=$(printf '%s\n' "$entries" | menu Clipboard) || exit 0
        case $entry in '') exit 0 ;; esac
        data=$(mktemp "${XDG_RUNTIME_DIR:?}/cliphist.XXXXXX") || exit
        trap 'rm -f -- "$data"' EXIT
        printf '%s\n' "$entry" | cliphist decode > "$data" && wl-copy < "$data"
        ;;
    media)
        action=$(printf '%s\n' 'Play / Pause' Next Previous | menu Media) || exit 0
        case $action in
            'Play / Pause') exec playerctl play-pause ;;
            Next) exec playerctl next ;;
            Previous) exec playerctl previous ;;
        esac
        ;;
    browser)
        for browser in brave chromium firefox; do
            if has "$browser"; then exec "$browser"; fi
        done
        printf '%s\n' 'Install Brave, Chromium or Firefox.' >&2
        exit 1
        ;;
    region|screen)
        if [ "$1" = region ]; then
            geometry=$(slurp) || exit 0
            [ -n "$geometry" ] || exit 0
            file=$(mktemp "${XDG_RUNTIME_DIR:?}/screenshot.XXXXXX") || exit
            trap 'rm -f -- "$file"' EXIT
            grim -g "$geometry" "$file" && wl-copy --type image/png < "$file"
        else
            pictures=$HOME/Pictures
            if has xdg-user-dir; then
                pictures=$(xdg-user-dir PICTURES) || exit
            fi
            directory=$pictures/Screenshots
            mkdir -p "$directory" || exit
            file=$(mktemp "$directory/$(date +%Y%m%d-%H%M%S)-XXXXXX.png") || exit
            if ! grim "$file"; then
                rm -f -- "$file"
                exit 1
            fi
            wl-copy --type image/png < "$file"
        fi
        ;;
    reload)
        hyprctl reload || exit
        pkill -USR2 -u "$(id -u)" -x waybar
        swaync-client --reload-config
        swaync-client --reload-css
        ;;
    *)
        printf '%s\n' 'Usage: desktop.sh {autostart|wallpapers|themes|clipboard|media|browser|region|screen|reload}' >&2
        exit 2
        ;;
esac
