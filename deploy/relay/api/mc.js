// Stratus sign-in relay, run as a Vercel function.
//
// Mojang's api.minecraftservices.com blocks requests from Cloudflare's workers.dev and pages.dev hosts, so the
// Stratus Worker hands the three Minecraft-services calls of the sign-in to this relay instead
// (MC_API_UPSTREAM in wrangler.toml). It forwards only these, only to api.minecraftservices.com, with only the
// body and the Authorization header, and keeps nothing: no log, no cache, no store.
//   POST /authentication/login_with_xbox   GET /entitlements/mcstore   GET /minecraft/profile
// vercel.json sends every path here as ?path=<path>.
const UPSTREAM = "https://api.minecraftservices.com";
const ROUTES = new Map([
  ["/authentication/login_with_xbox", "POST"],
  ["/entitlements/mcstore", "GET"],
  ["/minecraft/profile", "GET"],
]);

async function handle(request) {
  const path = `/${new URL(request.url).searchParams.get("path") ?? ""}`;
  const method = ROUTES.get(path);
  if (!method) return new Response("Not found", { status: 404 });
  if (request.method !== method) return new Response("Method not allowed", { status: 405, headers: { Allow: method } });
  const headers = new Headers({ Accept: "application/json", "User-Agent": "Stratus/1.0 (+https://github.com/upwrapss/stratus)" });
  const auth = request.headers.get("Authorization");
  if (auth) headers.set("Authorization", auth);
  let body;
  if (method === "POST") {
    headers.set("Content-Type", "application/json");
    body = await request.text();
    if (body.length > 8192) return new Response("Too large", { status: 413 });
  }
  let response;
  try {
    response = await fetch(`${UPSTREAM}${path}`, { method, headers, body, redirect: "manual" });
  } catch {
    return new Response("Minecraft's services could not be reached", { status: 502 });
  }
  if (response.status >= 300 && response.status < 400) return new Response("Minecraft's services sent the request elsewhere", { status: 502 });
  return new Response(await response.text(), {
    status: response.status,
    headers: { "Content-Type": "application/json", "Cache-Control": "no-store", "X-Content-Type-Options": "nosniff" },
  });
}

export const GET = handle;
export const POST = handle;
