#!/bin/sh
# Per-user install of lyrics-term: builds with Meson and installs into ~/.local (no root needed).
# Usage: ./install.sh [--spicy] [--prefix DIR]
#   --spicy      private build with the Spicy Lyrics source (needs SPICY_LYRICS_SECRET_KEY at run time)
#   --prefix DIR install prefix (default: ~/.local)
set -eu
cd "$(dirname "$0")"

PREFIX="$HOME/.local"
SPICY=false
while [ $# -gt 0 ]; do
    case "$1" in
        --spicy) SPICY=true ;;
        --prefix) shift; PREFIX="$1" ;;
        -h|--help) echo "usage: $0 [--spicy] [--prefix DIR]"; exit 0 ;;
        *) echo "unknown option: $1" >&2; exit 1 ;;
    esac
    shift
done

# 1. Dependencies
missing=""
for cmd in meson ninja pkg-config git; do
    command -v "$cmd" >/dev/null 2>&1 || missing="$missing $cmd"
done
command -v c++ >/dev/null 2>&1 || missing="$missing c++"
pkg-config --exists libcurl 2>/dev/null || missing="$missing libcurl"
pkg-config --exists freetype2 2>/dev/null || missing="$missing freetype2"
pkg-config --exists dbus-1 2>/dev/null || missing="$missing dbus-1"
printf '#include <nlohmann/json.hpp>\n' | c++ -x c++ -E - >/dev/null 2>&1 || missing="$missing nlohmann-json"

if [ -n "$missing" ]; then
    echo "Missing:$missing"
    id=""
    [ -r /etc/os-release ] && id=$(. /etc/os-release && echo "${ID:-}${ID_LIKE:+ $ID_LIKE}")
    case "$id" in
        *arch*|*artix*|*endeavouros*|*manjaro*)
            echo "Install with: sudo pacman -S --needed base-devel git meson ninja pkgconf curl freetype2 nlohmann-json dbus" ;;
        *fedora*|*rhel*)
            echo "Install with: sudo dnf install gcc-c++ git meson ninja-build pkgconf-pkg-config libcurl-devel freetype-devel json-devel dbus-devel" ;;
        *debian*|*ubuntu*)
            echo "Install with: sudo apt install build-essential git meson ninja-build pkg-config libcurl4-openssl-dev libfreetype-dev nlohmann-json3-dev libdbus-1-dev" ;;
        *void*)
            echo "Install with: sudo xbps-install -S gcc git meson ninja pkg-config libcurl-devel freetype-devel nlohmann-json dbus-devel" ;;
        *)
            echo "Install the packages above with your package manager." ;;
    esac
    exit 1
fi

# 2. Build and install (a second run reconfigures the same build directory)
opt="-Dspicy=$SPICY"
if [ -d build-user ]; then
    meson setup --reconfigure build-user $opt --prefix "$PREFIX" --buildtype=release
else
    meson setup build-user $opt --prefix "$PREFIX" --buildtype=release
fi
meson compile -C build-user
meson install -C build-user

# 3. Example config, only if the user has none yet
conf="${XDG_CONFIG_HOME:-$HOME/.config}/lyrics-term/config.kdl"
if [ ! -e "$conf" ] && [ -f examples/config.kdl ]; then
    mkdir -p "$(dirname "$conf")"
    cp examples/config.kdl "$conf"
    echo "Example config written to $conf"
fi

echo "lyrics-term installed to $PREFIX/bin/lyrics-term"
case ":$PATH:" in
    *":$PREFIX/bin:"*) ;;
    *) echo "Add $PREFIX/bin to PATH, e.g.: echo 'export PATH=\"\$HOME/.local/bin:\$PATH\"' >> ~/.bashrc" ;;
esac
