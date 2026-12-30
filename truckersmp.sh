#!/usr/bin/env bash
# Starts TruckersMP (ETS2) using truckersmp-cli and Proton.
# Override paths with TMP_PROTON_DIR and TMP_GAME_DIR.
set -euo pipefail
export PATH="$PATH:$HOME/.local/bin"

PROTON="${TMP_PROTON_DIR:-$HOME/.local/share/Steam/compatibilitytools.d/GE-Proton10-34}"
GAME="${TMP_GAME_DIR:-}"   # empty = search automatically

# true if the folder holds the Windows version of the game
is_game() {
  [[ -f "$1/bin/win_x64/eurotrucks2.exe" ]]
}

# looks in Steam libraries first, then on mounted drives
find_game() {
  local vdf lib dir
  for vdf in "$HOME/.local/share/Steam/steamapps/libraryfolders.vdf" \
             "$HOME/.steam/steam/steamapps/libraryfolders.vdf"; do
    [[ -f "$vdf" ]] || continue
    while IFS= read -r lib; do
      dir="$lib/steamapps/common/Euro Truck Simulator 2"
      if is_game "$dir"; then echo "$dir"; return 0; fi
    done < <(sed -n 's/^[[:space:]]*"path"[[:space:]]*"\(.*\)"[[:space:]]*$/\1/p' "$vdf")
  done

  while IFS= read -r dir; do
    if is_game "$dir"; then echo "$dir"; return 0; fi
  done < <(find /mnt /media /run/media -maxdepth 7 -type d \
             -path '*/steamapps/common/Euro Truck Simulator 2' 2>/dev/null)
  return 1
}

# keeps the window open so the error can be read
fail() {
  echo "$1" >&2
  read -rp "Press Enter to close..." _ || true
  exit 1
}

# installs truckersmp-cli with pipx and keeps it up to date
ensure_cli() {
  local installed=""
  command -v pipx >/dev/null && installed="$(pipx list --short 2>/dev/null || true)"

  if [[ "$installed" == *truckersmp-cli* ]]; then
    echo "Checking for truckersmp-cli updates..."
    pipx upgrade truckersmp-cli || echo "Update failed, using the installed version."
  elif ! command -v truckersmp-cli >/dev/null; then
    command -v pipx >/dev/null || fail "Install pipx first, then run this script again."
    echo "Installing truckersmp-cli..."
    pipx install truckersmp-cli || fail "Could not install truckersmp-cli."
  fi
  # a copy from the system repository is left to the package manager
}

# adds a shortcut to the application menu and to the desktop
shortcuts() {
  local self source target data apps desk entry file dir icon

  # install a copy in ~/.local/bin so the downloaded file can be deleted
  source="$(readlink -f "${BASH_SOURCE[0]}")"
  target="$HOME/.local/bin/truckersmp-start"
  self="$target"
  if [[ "$source" != "$(readlink -f "$target")" ]]; then
    mkdir -p "$HOME/.local/bin" && install -m 755 "$source" "$target" || self="$source"
  fi

  data="${XDG_DATA_HOME:-$HOME/.local/share}"
  apps="$data/applications"
  dir="$data/truckersmp-start"
  icon="$dir/icon.png"
  desk="$(xdg-user-dir DESKTOP 2>/dev/null || echo "$HOME/Desktop")"

  # download the TruckersMP logo (the project's GitHub avatar) once
  if [[ ! -s "$icon" ]]; then
    mkdir -p "$dir"
    curl -fsSL --max-time 15 -o "$icon.tmp" "https://github.com/TruckersMP.png?size=256" \
      && mv "$icon.tmp" "$icon" || true
    rm -f "$icon.tmp"
  fi
  # generic icon if the download failed
  [[ -s "$icon" ]] || icon="applications-games"

  # save the game path only if the user set it, otherwise search on every start
  local game_env=""
  [[ -n "${TMP_GAME_DIR:-}" ]] && game_env=" \"TMP_GAME_DIR=${GAME//%/%%}\""

  # the current paths are saved in the shortcut; "%" must be doubled in Exec
  entry="[Desktop Entry]
Type=Application
Name=TruckersMP (ETS2)
Comment=Start Euro Truck Simulator 2 multiplayer
Exec=env \"TMP_PROTON_DIR=${PROTON//%/%%}\"$game_env bash \"${self//%/%%}\"
Icon=$icon
Terminal=true
Categories=Game;"

  mkdir -p "$apps" && printf '%s\n' "$entry" > "$apps/truckersmp-start.desktop"

  if [[ -d "$desk" && "${desk%/}" != "${HOME%/}" ]]; then
    file="$desk/truckersmp-start.desktop"
    printf '%s\n' "$entry" > "$file" && chmod +x "$file"
    # GNOME: mark the desktop shortcut as trusted
    gio set "$file" metadata::trusted true 2>/dev/null || true
  fi
}

ensure_cli
command -v truckersmp-cli >/dev/null || fail "truckersmp-cli not found."
[[ -d "$PROTON" ]] || fail "Proton not found: $PROTON"
if [[ -z "$GAME" ]]; then
  echo "Searching for Euro Truck Simulator 2..."
  GAME="$(find_game)" || fail "Windows version of ETS2 not found. Set TMP_GAME_DIR."
  echo "Found: $GAME"
fi
[[ -d "$GAME" ]] || fail "Game not found: $GAME"

shortcuts

truckersmp-cli start ets2mp \
  --disable-steamruntime \
  --proton \
  -o "$PROTON" \
  -g "$GAME" || fail "TruckersMP failed to start."
