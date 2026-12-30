#!/usr/bin/env bash
# Builds the Stratus site into dist/: the game as WebAssembly, the launcher page and its theme,
# fonts, and the licence texts the legal page links to. No Minecraft file is part of it.
#   MSA_CLIENT_ID   optional: the Microsoft app (client ID) for sign-in, written into the page
#   STRATUS_DATA    optional: the game data package (horizon-<version>-data.hwp, plain or gzipped)
set -euo pipefail
cd "$(dirname "$0")/.."
target="${CARGO_TARGET_DIR:-target}"
# Horizon's launcher app, as upstream's web page uses (web/msauth.js). Set your own to replace it.
MSA_CLIENT_ID="${MSA_CLIENT_ID:-331e08f8-172d-43b9-835a-3108c2fcdbf3}"
cargo build --release --locked --target wasm32-unknown-unknown -p horizon-client-web
rm -rf dist && mkdir -p dist/pkg
wasm-bindgen --target no-modules --no-typescript --out-dir dist/pkg \
  "$target/wasm32-unknown-unknown/release/horizon_client_web.wasm"
if command -v wasm-opt >/dev/null; then
  wasm-opt -O2 --enable-bulk-memory --enable-nontrapping-float-to-int --enable-sign-ext --enable-mutable-globals \
    dist/pkg/horizon_client_web_bg.wasm -o dist/pkg/horizon_client_web_bg.wasm
fi
cp web/index.html web/*.js web/style.css web/stratus.css web/icon.svg web/legal.html crates/horizon-theme/tokens.css dist/
rm -f dist/mojang-assets-worker.js
cp -r crates/horizon-theme/fonts dist/fonts
cp LICENSE dist/licence.txt
cp LICENSES/GPL-3.0.txt dist/gpl-3.0.txt
cp LICENSES/MIT.txt dist/mit.txt
cp THIRD_PARTY_NOTICES.md dist/notices.txt
if [ -n "${MSA_CLIENT_ID:-}" ]; then
  sed -i "s#<meta name=\"horizon-msa-client-id\" content=\"\">#<meta name=\"horizon-msa-client-id\" content=\"${MSA_CLIENT_ID}\">#" dist/index.html
fi
# Cloudflare serves no file over 25 MiB: big files go out gzipped and cut into 20 MiB parts, listed in
# <file>.parts.json, which the page joins and unzips (web/bootstrap.js partsStream).
# split_gz <dir> <name>: <dir>/<name> (plain or already gzipped) becomes <name>.gz.partNN and <name>.parts.json.
split_gz() {
  (
    cd "$1"
    if [ "$(head -c2 "$2" | od -An -tx1 | tr -d ' ')" = 1f8b ]; then mv "$2" "$2.gz"; else gzip -6 -n "$2"; fi
    split -b 20m -d -a 2 "$2.gz" "$2.gz.part"
    rm "$2.gz"
    printf '{"encoding":"gzip","parts":[%s]}\n' "$(ls "$2".gz.part* | sed 's/.*/"&"/' | paste -sd, -)" > "$2.parts.json"
  )
}
if [ "${STRATUS_SPLIT:-1}" != 0 ]; then
  split_gz dist/pkg horizon_client_web_bg.wasm
fi
# The game data package (tools/web_data_pack.py: Horizon's tables, no Mojang file), from STRATUS_DATA.
if [ -n "${STRATUS_DATA:-}" ]; then
  "${PYTHON:-python3}" -I tools/web_data_pack.py --check "$STRATUS_DATA" 2>/dev/null || {
    gzip -dc "$STRATUS_DATA" > dist/data-check.hwp && "${PYTHON:-python3}" -I tools/web_data_pack.py --check dist/data-check.hwp && rm dist/data-check.hwp
  }
  name="$(basename "$STRATUS_DATA" .gz)"
  cp "$STRATUS_DATA" "dist/$name"
  split_gz dist "$name"
fi
ls -l dist/pkg
