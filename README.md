# myshell
 
My own desktop shell, written in Quickshell (QML) on Hyprland, on Fedora 45. It recolors itself from the wallpaper. Mostly here for archival purposes.


 <img width="1920" height="1080" alt="20261227_13h30m33s_grim" src="https://github.com/user-attachments/assets/8723d59f-d6dd-4e64-9057-dcc4d67253bc" />

## Features
 
- Bar: workspaces, date and clock with calendar, weather, media controls, volume
- Quick settings: Wi-Fi, notification history, lock / log out / reboot / shutdown
- App drawer (Super+R), which also runs a typed command when no app matches
- Notification toasts with blur and drop shadows
- Wallpaper-driven colors for the bar, window borders, kitty and lock screen
 
## Layout
 
| In this repo | Install to |
| --- | --- |
| `myshell/` | `~/.config/quickshell/myshell/` |
| `hyprland.lua`, `hyprpaper.conf`, `hyprlock.conf` | `~/.config/hypr/` |
| `kitty.conf` | `~/.config/kitty/` |
| `quickshell.service` | `~/.config/systemd/user/` |
| `palette.py`, `set-wallpaper.sh`, `set-wallpaper-random.sh`, `pick-wallpaper.sh` | `~/.local/bin/` |
| `screenshot.desktop` | `~/.local/share/applications/` |
 
## Install
 
Hyprland comes from a COPR. Quickshell is in the `errornointernet/quickshell` COPR if your repos lack it.
 
```sh
sudo dnf copr enable ashbuk/Hyprland-Fedora
sudo dnf copr enable errornointernet/quickshell
sudo dnf install hyprland xdg-desktop-portal-hyprland hyprpaper hyprlock \
    quickshell kitty lxqt-policykit fuzzel grim slurp wl-clipboard \
    python3-pillow curl google-noto-sans-mono-fonts fira-code-fonts
```
 
Icons need **Symbols Nerd Font**:
 
```sh
mkdir -p ~/.local/share/fonts/NerdSymbols
cd ~/.local/share/fonts/NerdSymbols
curl -LO https://github.com/ryanoasis/nerd-fonts/releases/latest/download/NerdFontsSymbolsOnly.tar.xz
tar xf NerdFontsSymbolsOnly.tar.xz && rm NerdFontsSymbolsOnly.tar.xz
fc-cache -f
```
 
Then, after copying the files into place:
 
```sh
chmod +x ~/.local/bin/{palette.py,set-wallpaper.sh,set-wallpaper-random.sh,pick-wallpaper.sh}
mkdir -p ~/.cache/myshell ~/Pictures/Wallpapers
systemctl --user daemon-reload
```
 
Log in to the Hyprland session, then set a first wallpaper to generate the colors:
 
```sh
~/.local/bin/set-wallpaper.sh /path/to/image.jpg
```
 
## Change these for your machine
 
- `/home/overlord` paths in `hyprlock.conf` and `hyprpaper.conf`
- `lat` and `lon` in `myshell/Weather.qml`

## Local files

Custom scripts and files in this repo are placed like so: 

- `kitty.conf` goes in `~/.config/kitty/`
- `screenshot.desktop` goes in `~/.local/share/applications/screenshot.desktop`
- The files in `myshell` folder go in `~/.config/quickshell/myshell`
- The files in `hypr` folder go in `~/.config/hypr`
- `quickshell.service` goes in `~/.config/systemd/user`
- The following files go in `~/.local/bin`:
    * `palette.py`
    * `set-wallpaper.sh`
    * `pick-wallpaper.sh`
    * `set-wallpaper-random.sh`
 
Afterwards, to make the scripts runnable, run
```sh
chmod +x ~/.local/bin/{palette.py,*.sh}
```

## Keys
 
| Keys | Action |
| --- | --- |
| Super+R, Super+Space | App drawer |
| Super+W | Close window |
|Super + Ctrl + W | Change wallpaper |
| Super+Shift+W | Random wallpaper |
| Super+L | Lock |
 
## Troubleshooting
 
```sh
journalctl --user -u quickshell -f   # shell errors
hyprctl configerrors                 # Hyprland config errors
```
 
- Hyprland reads `hyprland.lua`; a `hyprland.conf` next to it is ignored.
- Stuck on the lock screen: Ctrl+Alt+F3, log in, `pkill hyprlock`.
- Notification history is lost when the shell restarts.
- Wi-Fi connect only works for saved networks. Add new ones with `nmtui`.
 
## To do
 
- Bar on every monitor
- Themed polkit prompt
- SDDM with the blurred wallpaper
- Write an install script
