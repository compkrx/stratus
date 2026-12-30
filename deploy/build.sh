#!/usr/bin/env bash
# Builds the Stratus site into dist/: the game as WebAssembly, the launcher page and its theme,
# fonts, and the licence texts the legal page links to. No Minecraft file is part of it.
#   MSA_CLIENT_ID   optional: the Microsoft app (client ID) for sign-in, written into the page
set -euo pipefail
cd "$(dirname "$0")/.."
target="${CARGO_TARGET_DIR:-target}"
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
ls -l dist/pkg
