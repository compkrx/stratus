# Stratus

**A block-building game you play in your browser.** Stratus is a reskinned fork of
[Web Horizon](https://horizon.sayer.dev/), the browser build of [Horizon](https://github.com/horizon-rust/horizon),
a Rust rewrite of Minecraft: Java Edition 26.4.1 that runs on WebGPU (or WebGL 2).

What's different from Web Horizon:

- a new name and a new look: sky, grass and dirt, rounded and smooth (`web/stratus.css`)
- deploy to Cloudflare in one step (`deploy/`, `wrangler.toml`, `.github/workflows/deploy.yml`), with the big
  game files split to fit Cloudflare's limits

## Playing

**Play at https://stratus.stratusgame.workers.dev** in Chrome, Edge, Firefox or Safari.

Open the site, sign in with the Microsoft account that owns **Minecraft: Java Edition**, and press Play.
Your browser downloads the game's files from Mojang and keeps them on your device. Stratus ships no
Minecraft files.

## Building and deploying

See [deploy/README.md](deploy/README.md). Browser build details: [docs/browser-building.md](docs/browser-building.md).
The original Horizon README is in [docs/horizon-readme.md](docs/horizon-readme.md).

Upstream's CI workflows are kept in `.github/upstream-workflows/` and don't run here.

## Licence

GNU LGPL, version 3 or later ([LICENSE](LICENSE)); code from before Horizon's move from MIT stays under the
[MIT licence](LICENSES/MIT.txt). Third-party parts: [THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md).

Not an official Minecraft product. Not approved by or associated with Mojang or Microsoft. Minecraft is a
trademark of Mojang Synergies AB.
