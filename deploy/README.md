# Deploying Stratus

Stratus is a static site plus one Cloudflare Worker. The Worker serves the site and forwards the few
requests that Microsoft's and Mojang's servers won't answer for a web page: the start of sign-in
(`/ms-api/`), the ownership check (`/mc-api/`) and the game's sound and language files
(`/mojang-assets/`). It forwards fixed requests only and keeps nothing
(see `web/mojang-assets-worker.js`).

## Live site

https://stratus.stratusgame.workers.dev (Cloudflare Worker `stratus`).

## Deploying from your computer

```sh
gh release download data-26.4.1 --pattern 'horizon-26.4.1-data.hwp' --dir /tmp
STRATUS_DATA=/tmp/horizon-26.4.1-data.hwp ./deploy/build.sh
npx wrangler deploy        # signs in to Cloudflare the first time
```

On Windows, set `CARGO_TARGET_DIR` to a short folder (for example `C:/t`): the repository path is too long
for the MSVC linker otherwise, and `PYTHON=python` if there is no `python3`.

## Deploying from GitHub Actions

The **deploy** workflow builds on every push to `main` and keeps the site as the `stratus-site` artifact. To
let it deploy too, add the repository secrets `CLOUDFLARE_API_TOKEN` (a token from the "Edit Cloudflare
Workers" template) and `CLOUDFLARE_ACCOUNT_ID`.

## Microsoft sign-in

Sign-in uses Microsoft's device code: the page shows a code, the player enters it at microsoft.com/link and
signs in there, and the page carries on by itself. Stratus never sees the password and keeps no token.

By default it uses Horizon's launcher app (client ID `331e08f8-172d-43b9-835a-3108c2fcdbf3`), as upstream's
web page does. To use your own app: register one in the Azure portal (personal Microsoft accounts, no
redirect URI, "Allow public client flows" on), have it approved for Minecraft's services
(https://aka.ms/mce-reviewappid), then set its client ID in the repository variable `MSA_CLIENT_ID` (or as
`MSA_CLIENT_ID` for build.sh, and `HORIZON_MSA_CLIENT_ID` in wrangler.toml). The page and the Worker must use
the same ID.

## The game data package

The game needs Horizon's data tables (block shapes, registries, the world generator's tables), made by
`tools/web_data_pack.py` from prepared resources. It holds no Mojang file (`web_data_pack.py --check`).
It lives in the `data-26.4.1` release, not in the repository.

## Big files

Cloudflare serves no file over 25 MiB. build.sh gzips the game module (113 MB, 36 MB gzipped) and the data
package and cuts them into 20 MiB parts with a `<file>.parts.json` list; `web/bootstrap.js` joins and unzips
them as they arrive.

## Locally

```sh
./deploy/build.sh                       # needs rustup target wasm32-unknown-unknown and wasm-bindgen-cli 0.2.130
python3 web/dev-server.py dist 8000     # http://localhost:8000
```

On localhost without a client ID the page lets you type a player name instead of signing in, so you
can try the launcher and join offline-mode servers.
