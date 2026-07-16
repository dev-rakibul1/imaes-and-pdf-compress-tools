#!/usr/bin/env bash
set -Eeuo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")"&&pwd)";PREFIX="${PREFIX:-/usr/local}";CONF="${XDG_CONFIG_HOME:-$HOME/.config}/boiforest-media-optimizer"
if [[ "${1:-}" == --dependencies ]];then sudo apt-get update;sudo apt-get install -y imagemagick ghostscript jpegoptim pngquant webp parallel;fi
sudo install -Dm755 "$ROOT/compress-books" "$PREFIX/bin/compress-books";mkdir -p "$CONF";[[ -e "$CONF/config.conf" ]]||install -m644 "$ROOT/config.conf" "$CONF/config.conf"
printf 'Installed %s/bin/compress-books\nConfig: %s/config.conf\n' "$PREFIX" "$CONF"
