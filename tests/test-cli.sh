#!/usr/bin/env bash
set -Eeuo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.."&&pwd)"
fail(){ echo "FAIL: $*" >&2;exit 1; }
"$ROOT/compress-books" --help|grep -q 'BoiForest Media Optimizer'||fail help
"$ROOT/compress-books" --help|grep -q -- '--pdf-max-size'||fail pdf-max-size-help
"$ROOT/compress-books" --help|grep -q -- '--force-pdf'||fail force-pdf-help
[[ "$("$ROOT/compress-books" --version)" == 'compress-books 1.0.0' ]]||fail version
bad="$(mktemp)";trap 'rm -f "$bad"' EXIT;printf 'MAX_SIZE=$(id)\n' >"$bad"
if "$ROOT/compress-books" /tmp --config "$bad" >/dev/null 2>&1;then fail 'unsafe config accepted';fi
echo 'CLI smoke tests passed.'
