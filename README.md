# TruckersMP Start

Starts Euro Truck Simulator 2 multiplayer (TruckersMP) on Linux using `truckersmp-cli` and GE-Proton.

This is an unofficial script, not affiliated with TruckersMP.

## What it does

On every start the script:

1. Installs `truckersmp-cli` with `pipx` if it is missing, or checks for a newer version.
2. Finds the Windows version of ETS2 in your Steam libraries or on mounted drives (`TMP_GAME_DIR` overrides this).
3. Checks that `truckersmp-cli`, Proton and the game are there. If not, it shows what is missing and waits for Enter.
4. Copies itself to `~/.local/bin/truckersmp-start`.
5. Creates a **TruckersMP (ETS2)** shortcut in the application menu and on the desktop, with the TruckersMP logo.
6. Starts TruckersMP. `truckersmp-cli` checks the mod files and downloads new ones.

It does not install or update Steam, ETS2, GE-Proton, `pipx` or SDL2. The game is updated by Steam.

## Requirements

- Native Steam (not Flatpak)
- Windows version of ETS2 (force Proton GE-Proton10-34 in the game's Compatibility settings)
- `pipx`, SDL2 and `curl`
- TruckersMP account

## Packages

Ubuntu / Debian / Mint:

```bash
sudo apt install pipx libsdl2-2.0-0 curl
```

Arch:

```bash
sudo pacman -S --needed python-pipx sdl2-compat curl
```

Fedora:

```bash
sudo dnf install pipx SDL2 curl
```

Void:

```bash
sudo xbps-install -S python3-pipx SDL2 curl
```

Steam, ETS2 and GE-Proton are installed separately.

## truckersmp-cli

The script installs [truckersmp-cli](https://github.com/truckersmp-cli/truckersmp-cli) with `pipx` if it is missing and checks for updates on every start. A version installed from your distro repository is updated by your package manager instead. The TruckersMP mod is checked by `truckersmp-cli` on every start.

GE-Proton and the game are not installed or updated by this script.

## Usage

```bash
bash truckersmp.sh
```

The script finds the game by itself, in Steam libraries and on drives mounted in `/mnt`, `/media` or `/run/media`. If that fails, or Proton is somewhere else, set the paths on the first run:

```bash
TMP_GAME_DIR="/path/to/Euro Truck Simulator 2" TMP_PROTON_DIR="/path/to/proton" bash truckersmp.sh
```

## Installation and shortcut

On the first run the script copies itself to `~/.local/bin/truckersmp-start`, so you can delete the downloaded file. The shortcut opens a terminal, runs that copy and remembers paths you set yourself. To update the script itself, download the new version and run it once.

Some desktops ask you to allow launching on the first click, and some do not show desktop icons at all.
