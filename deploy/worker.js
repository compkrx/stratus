// The Stratus site on Cloudflare: the pass-through (web/mojang-assets-worker.js) for sign-in and
// Mojang's files, and the built site (dist/) for everything else.
import passThrough from "../web/mojang-assets-worker.js";

const PASS_THROUGH = ["/mc-api/", "/ms-api/", "/mojang-assets/"];

export default {
  fetch(request, env, ctx) {
    const path = new URL(request.url).pathname;
    if (PASS_THROUGH.some((prefix) => path.startsWith(prefix))) return passThrough.fetch(request, env, ctx);
    return env.ASSETS.fetch(request);
  },
};
