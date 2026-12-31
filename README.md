# Dotfiles Hyprland per Void Linux

Hyprland, Waybar, Alacritty, Wofi e SwayNC. Il tema Mono usa testo e icone
bianchi su superfici scure. Cherry Crush resta disponibile come accento per
i bordi delle finestre dal menu **Super+P**.

Le anteprime documentano il tema originale. Gli sfondi in `wallpapers/`
comprendono 188 immagini della raccolta personale, inclusa quella selezionata
in precedenza, più `LIKED.webp`, usato al primo avvio. Le immagini sono
ottimizzate in WebP con un massimo di 2048 px per lato. Sfondi e anteprime
occupano circa 44 MiB. I display a più alta risoluzione adattano gli sfondi
alle dimensioni dello schermo.

La sessione apre Waybar, SwayNC e lo sfondo. Il terminale si apre su richiesta
con Super+Return. Terminale e barra hanno sfondi opachi. Hyprland disattiva
sfocatura e ombre e mantiene animazioni brevi per l’apertura delle finestre e
il cambio workspace.
Waybar usa launcher statici o controlli eseguiti una sola volta.

<p align="center">
  <img src="screenshots/image.webp" alt="Desktop originale" width="46%">
  <img src="screenshots/image%20copy.webp" alt="Preset originale con launcher" width="46%">
  <img src="screenshots/image%20copy%203.webp" alt="Desktop originale con terminali" width="46%">
  <img src="screenshots/image%20copy%202.webp" alt="Sfondo originale" width="46%">
</p>

## Pacchetti e sessione

Il requisito per il compositor è **Hyprland 0.57.2**, con la configurazione
Lua in `hypr/hyprland.lua`. Il pacchetto `hyprland` è disponibile nel
[repository XBPS comunitario](https://github.com/sofijacom/hyprland-void#installation).
Per x86_64, il pacchetto proviene da questo repository comunitario. Se Hyprland va ancora
installato, segui le istruzioni del repository comunitario per la tua
architettura e libc, verifica la chiave pubblicata e controlla la versione.

```sh
xbps-query -R hyprland
sudo xbps-install -S hyprland
Hyprland --version
```

Per il desktop di base, lo sfondo, il font e la ricarica della barra, usa
questi pacchetti dell'[indice ufficiale Void x86_64](https://repo-default.voidlinux.org/current/).
`git` serve per il clone e `procps-ng` fornisce `pkill`, usato da Super+R.

```sh
sudo xbps-install -S git dbus alacritty Waybar wofi SwayNotificationCenter \
  awww font-firacode nerd-fonts-symbols-ttf procps-ng
```

Predisponi un provider per la sessione e per il seat. Per un avvio da TTY su
un sistema senza provider, una possibilità è `elogind` dai repository
ufficiali, con D-Bus attivo e una nuova login PAM. Su Void, se D-Bus manca
dai servizi attivi, abilita `dbus` con runit tramite
`sudo ln -s /etc/sv/dbus /var/service/`. Per una sessione esistente usa il
provider già in uso e verifica che abbia impostato `XDG_RUNTIME_DIR`.
Consulta il [manuale Void su sessione e seat](https://docs.voidlinux.org/config/session-management.html).

Hyprland e Alacritty dipendono da uno stack grafico funzionante. Scegli i
[driver Void](https://docs.voidlinux.org/config/graphical-session/graphics-drivers/index.html)
per il tuo hardware. Per l'audio usa il server già configurato nel sistema,
con un'interfaccia PulseAudio per il modulo Waybar e pavucontrol. La
[guida Void per PipeWire](https://docs.voidlinux.org/config/media/pipewire.html)
descrive l'interfaccia di compatibilità PulseAudio.

### Opzionali

Installa con `sudo xbps-install -S` i pacchetti relativi alle funzioni che usi.
I nomi nella tabella sono stati verificati nell'indice ufficiale x86_64.

| Funzione | Pacchetti e configurazione |
| --- | --- |
| Blocco schermo | `swaylock` |
| Calendario | `gsimplecal-gtk3` |
| Cronologia appunti | `cliphist wl-clipboard`. Con entrambi installati, Hyprland avvia i watcher al login. La cronologia conserva anche contenuti sensibili. Per disattivarla, rimuovi i due watcher dal ramo `autostart` di `scripts/desktop.sh` e riapri la sessione. `cliphist wipe` svuota la cronologia. |
| Screenshot | `grim slurp wl-clipboard`. `xdg-user-dirs` è facoltativo per individuare la cartella Immagini. |
| Browser, file | `chromium` oppure `firefox`, e `dolphin`. Il launcher prova anche Brave se è già presente. Le web app della barra e le scorciatoie web usano Chromium. |
| Wi-Fi | `NetworkManager` per `nmtui`. Se scegli questo gestore, usa il servizio runit `NetworkManager` e [configura i permessi di rete](https://docs.voidlinux.org/config/network/networkmanager.html). Waybar mostra lo stato della rete anche con altri gestori. |
| Volume e tasti audio | `pavucontrol pulseaudio-utils` per mixer e `pactl`. Il server audio compatibile va configurato a parte. |
| Controlli multimediali | `playerctl` per menu e tasti con un player MPRIS attivo. Il titolo in Waybar usa il modulo MPRIS della barra. |
| Prestazioni, luminosità, batteria | `btop` per Super+A, `brightnessctl` per i tasti del pannello e `libnotify` per le notifiche alle soglie 30%, 10% e 5%. |
| Layout Home di Waybar | `cava peaclock chromium` per visualizzatore, orologio e Apple Music. Il terminale funziona da solo. Il riuso di un processo Chromium già attivo può influire sulla posizione della web app. |
| Altri launcher | `vscode` per il launcher Code e `inetutils-telnet` per MapSCII. Il launcher Discord compare se il comando `discord` è già disponibile. |

## Installazione dei dotfiles

Se hai ricevuto il bundle Git di questa revisione, clona il file locale.

```sh
git clone /percorso/dotfiles-ill-main.bundle dotfiles-ill-main
cd dotfiles-ill-main
```

Per scaricare la versione corrente con i soli file recenti, usa un clone
superficiale. L'intera cronologia Git contiene anche gli sfondi originali.

```sh
git clone --depth 1 https://github.com/mrmariixx/dotfiles-ill-main.git
cd dotfiles-ill-main
```

Per aggiornare un'installazione precedente, usa lo stesso blocco di installazione
dal checkout aggiornato. Al login la selezione precedente viene cercata anche
con l'estensione `.webp`.

Prima di installare, esegui `Hyprland --verify-config -c "$PWD/hypr/hyprland.lua"`.
Controlla i profili dei monitor `eDP-1` e `HDMI-A-1` e `kb_layout = "fr"` in
`hypr/hyprland.lua`. Per connettori diversi si applica il profilo generico.
Esegui il blocco seguente da TTY dopo aver chiuso la sessione grafica. Conserva
il percorso del backup stampato dal comando.

```sh
(
    set -eu
    config=${XDG_CONFIG_HOME:-"$HOME/.config"}
    mkdir -p "$config"
    stage=$(mktemp -d "$config/dotfiles-stage.XXXXXX")
    backup=$(mktemp -d "$config/dotfiles-backup.XXXXXX")
    printf 'Backup: %s\n' "$backup"
    cp -R alacritty hypr waybar wofi swaync "$stage/"
    cp -R scripts wallpapers "$stage/hypr/"

    for name in alacritty hypr waybar wofi swaync; do
        if [ -e "$config/$name" ] || [ -L "$config/$name" ]; then
            mv -- "$config/$name" "$backup/"
        fi
        mv -- "$stage/$name" "$config/"
    done
    rmdir "$stage"
)
```

Da TTY con un seat attivo, se la sessione fornisce già un bus D-Bus esegui
`start-hyprland`. Altrimenti usa `dbus-run-session start-hyprland`.

### Ripristino

Chiudi la sessione grafica. Imposta `backup` al percorso stampato durante
l'installazione e usa lo stesso `XDG_CONFIG_HOME`. Il blocco accantona anche
i dotfiles installati, così puoi recuperare modifiche successive. Se
l'installazione si è interrotta a metà, ripristina solo le directory già
spostate o sostituite, consultando il backup e la directory di staging.

```sh
(
    set -eu
    config=${XDG_CONFIG_HOME:-"$HOME/.config"}
    backup="/percorso/stampato/dotfiles-backup.XXXXXX"
    [ -d "$backup" ] || exit 1
    current=$(mktemp -d "$config/dotfiles-replaced.XXXXXX")
    for name in alacritty hypr waybar wofi swaync; do
        if [ -e "$config/$name" ] || [ -L "$config/$name" ]; then
            mv -- "$config/$name" "$current/"
        fi
        if [ -e "$backup/$name" ] || [ -L "$backup/$name" ]; then
            mv -- "$backup/$name" "$config/"
        fi
    done
    printf 'Dotfiles accantonati: %s\n' "$current"
)
```

Se hai aggiunto un repository XBPS o abilitato servizi per questa
installazione, gestiscili dal sistema secondo il
[manuale runit di Void](https://docs.voidlinux.org/config/services/index.html).

## Scorciatoie

| Tasti | Azione |
| --- | --- |
| Super+Space | Menu delle applicazioni |
| Super+W | Sfondi da `$XDG_CONFIG_HOME/hypr/wallpapers` (default `~/.config/hypr/wallpapers`) |
| Super+P | Bordi Mono o Cherry Crush per la sessione, fino alla ricarica |
| Super+C | Cronologia appunti |
| Super+Shift+N | Centro notifiche |
| Super+S | Calendario |
| Super+I | Controlli multimediali |
| Super+G | Modalità gioco, disattiva le animazioni di Hyprland |
| Super+L | Blocca lo schermo |
| Super+Return | Alacritty |
| Super+B, Super+E | Browser, file manager |
| Super+N, Super+V | Menu rete, mixer volume |
| Super+A | Monitor risorse |
| Super+Q, Super+Escape | Chiude la finestra |
| Super+F | Schermo intero |
| Super+Up, Super+Down | Massimizza, torna alla modalità normale |
| Super+Left, Super+Right | Aggancia una finestra flottante a metà dell'area utile |
| Super+Shift+F | Alterna flottante e tiling |
| Super+D, Super+H, Super+M | Nasconde la finestra nel workspace corrente, una seconda pressione la ripristina |
| Super+1–0 | Cambia workspace (fila numerica fisica) |
| Super+Ctrl+frecce | Sposta la finestra |
| Super+Shift+frecce | Ridimensiona la finestra |
| Print, Super+Shift+S | Seleziona un'area e la copia negli appunti |
| Super+Print | Salva l'intero desktop in `Immagini/Screenshots` e lo copia negli appunti |
| Super+R | Ricarica Hyprland, Waybar e SwayNC |

Super+Shift+1–0 invia la finestra a un workspace. Super+Alt+frecce sposta il
focus. Super+Alt+S invia al workspace speciale, Super+Alt+Shift+S lo mostra.
Super+Alt+P alterna il pseudotiling e Super+J cambia la divisione dwindle.
Super+X, Super+T e Super+Alt+G avviano X, TikTok e Gemini. Super+Alt+M apre
MapSCII, mentre Super+Shift+Escape termina Hyprland.

Configurazione originale di [ma2su](https://github.com/ma2su/dotfiles-hyprland).
