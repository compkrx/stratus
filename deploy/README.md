# Deploying Stratus

Stratus is a static site plus one Cloudflare Worker. The Worker serves the site and forwards the few
requests that Microsoft's and Mojang's servers won't answer for a web page: the start of sign-in
(`/ms-api/`), the ownership check (`/mc-api/`) and the game's sound and language files
(`/mojang-assets/`). It forwards fixed requests only and keeps nothing
(see `web/mojang-assets-worker.js`).

## One-time setup

1. **Microsoft sign-in.** Register an app in the Azure portal (Microsoft Entra ID → App registrations):
   personal Microsoft accounts, no redirect URI, "Allow public client flows" on. New apps must also be
   approved for Minecraft's services by Mojang
   (https://aka.ms/mce-reviewappid). Put its Application (client) ID in the repository variable
   `MSA_CLIENT_ID` (Settings → Secrets and variables → Actions → Variables).
2. **Cloudflare.** Create an API token with the "Edit Cloudflare Workers" template. Add it as the
   repository secret `CLOUDFLARE_API_TOKEN`, and your account ID as `CLOUDFLARE_ACCOUNT_ID`.
3. Push to `main` (or run the **deploy** workflow). The site goes to `https://stratus.<your-subdomain>.workers.dev`.
   Add a rate-limiting rule for `/mojang-assets/*` in the Cloudflare dashboard so others can't use your
   bandwidth.

Without the Cloudflare secrets the workflow still builds the site and keeps it as the `stratus-site`
artifact.

## Locally

```sh
./deploy/build.sh                       # needs rustup target wasm32-unknown-unknown and wasm-bindgen-cli 0.2.130
python3 web/dev-server.py dist 8000     # http://localhost:8000
```

On localhost without a client ID the page lets you type a player name instead of signing in, so you
can try the launcher and join offline-mode servers.
