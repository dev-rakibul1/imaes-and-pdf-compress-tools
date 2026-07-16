#!/usr/bin/env bash
set -Eeuo pipefail
sudo rm -f "${PREFIX:-/usr/local}/bin/compress-books"
echo 'BoiForest Media Optimizer removed; user configuration was preserved.'
