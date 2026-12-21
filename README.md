# Ruvia

Ruvia is a privacy-first recipe discovery and AI cooking assistant delivered as **one static, no-build `index.html`** (HTML + CSS + JavaScript). It can be opened directly from disk or served by any static host such as GitHub Pages.

- **Live site (GitHub Pages):** https://sreeharipraneeth16-cell.github.io/ruvia/
- **Second public copy:** https://sreeharipraneeth16-cell.github.io/ai-expense-tracker/ruvia.html

## What is in the app

- **Create:** add ingredients, choose diet, time, style, cuisine, spice, servings and an optional avoid-list, then generate recipes with the free AI (no key) or your own Google Gemini key.
- **Explore:** a curated 33-recipe catalog with search by name, ingredient, cuisine, meal type and recipe category (including category labels such as “Breakfast”, “Healthy meals” and “International cuisine”), live suggestions and popular searches, category tiles, cuisine tiles, seven dietary/budget filters, a dedicated cooking-time filter row (under 15 / under 30 minutes), difficulty, sorting (most popular, highest rated, newest, quickest, A–Z), combined filters, active filter chips, clear-all, Load More pagination, and real loading, empty and error/retry states. Controls work on desktop and mobile (collapsible filter panel on small screens).
- **Recipe details:** ingredients with scaled servings, ingredient checklist, step-by-step method with optional timers, cooking mode with keyboard support and a focus trap, nutrition estimates, substitutions, personal rating/notes, sharing, print and save/cookbook actions.
- **My Recipes and Profile:** saved recipes, favourites, collections, recently generated recipes, local profile and cooking preferences, personal statistics, theme, data export and clear-data controls.
- **Privacy-first guest mode:** no account, no analytics, no server owned by this project. Personal data stays in this browser's `localStorage`.

## Explore behavior and the no-JavaScript fallback

Explore is fully JavaScript-driven: the catalog is validated and hydrated on load, then all search, filters, sorting and dynamic cards run in the browser.

```html
<noscript id="exploreNojsFallback"><p class="explore-nojs">Recipe search, filters and the curated collection need JavaScript. Please enable JavaScript in your browser to explore Ruvia’s recipes.</p></noscript>
```

- When JavaScript is **enabled**, the browser does not render `<noscript>` content (its box is `0x0`) and it is not hidden with CSS. The Explore scripts initialize at the end of `<body>`, after the Explore markup exists, validate the catalog and render the UI.
- The fallback element is **removed from the live DOM only after catalog hydration and the first Explore render succeed** (`removeExploreFallback()` in `loadExplore()`). It is not removed to hide a failure.
- If catalog hydration fails, the fallback stays in the DOM while the Explore error panel with a retry button is shown. A successful retry then removes it.
- When JavaScript is **disabled or blocked** (browser setting, hardened preview, script-blocking extension), the scripts never run, so the fallback stays and is displayed — and it is accurate, because the curated sections are rendered by JavaScript too.
- If you see the fallback in a normal browser, JavaScript failed to run in that environment. Check the browser console and any script-blocking extension/preview setting.

## Running locally

No install or build step is required.

```powershell
# Option 1: open the file directly
start index.html

# Option 2: serve it over local HTTP
python -m http.server 8080
# then visit http://localhost:8080/
```

## AI providers and data flows

| Feature | Where data goes | Key / secret |
| --- | --- | --- |
| Free AI recipes | Prompt with your ingredients and constraints is sent to `https://text.pollinations.ai/` (POST, with GET fallback). | No key. Public free tier with an approximate 45-second cooldown. |
| Own-key recipes | Prompt is sent directly from your browser to `https://generativelanguage.googleapis.com/` with your `x-goog-api-key` header. | Your key is stored in `localStorage` (`ruvia_gemini_key`), never committed to this repo. |
| Offline / provider failure | No request succeeds; the app shows on-device ideas built from your ingredients or an honest error/notice. | None. |
| Recipe images and fonts | Loaded from Unsplash, Pexels, Wikimedia thumbnails and Google Fonts. | None. |

AI output is validated in the browser before display (structure, ingredient alignment, diet/avoid-list/time/difficulty constraints). AI nutrition values are labelled **“Estimated by AI per serving”**. Curated recipes may show **“Typical estimate per serving — not laboratory-tested”** and a static popularity rating only when a popularity value exists. Ratings and notes you enter are private, on-device data.

### Local storage keys

All keys are plain `localStorage` entries (not encrypted). They may contain your profile, generated recipes, saved recipes, collections, favourite recipe names, shopping list, theme, generation counter and optional API key.

| Key | Purpose |
| --- | --- |
| `ruvia_profile` | Local profile and cooking preferences |
| `ruvia_saved` | Saved recipe snapshots |
| `ruvia_favs` | Favourite recipes |
| `ruvia_collections` | Cookbook collections |
| `ruvia_recent` | Recently generated recipes |
| `ruvia_shopping` | Shopping list |
| `ruvia_notes` | Private recipe ratings and notes (keyed by recipe name) |
| `ruvia_generations` | Generation counter |
| `ruvia_cooked` | Recipes marked as cooked counter |
| `ruvia_theme` | `light` or `dark` |
| `ruvia_gemini_key` | Optional own Gemini API key |

Clearing browser site data removes these entries. The Profile section's export button creates a local JSON file from this data.

## Security model and implemented controls

Implemented in `index.html`:

- **Content Security Policy** meta tag (`#ruviaCsp`) with SHA-256 hashes for both inline scripts, no `'unsafe-inline'`/`'unsafe-eval'` for scripts, and an explicit allow-list for styles, fonts, images and connections:
  - scripts: same origin plus hashes of the two inline `<script>` blocks;
  - styles: same origin, inline styles (the app uses `style` attributes and `<style>`), Google Fonts CSS;
  - fonts: Google Fonts static files;
  - images: same origin, `data:`, `blob:`, Unsplash, Pexels, Wikimedia thumbnails;
  - connections: same origin, Google Generative Language API, Pollinations text API;
  - `object-src 'none'`, `base-uri 'self'`, `form-action 'self'`.
- **No inline event handlers, `eval` or `new Function`.** Interactions are attached with `addEventListener` or delegated listeners.
- **Output encoding:** dynamic text placed into `innerHTML` is passed through `escapeHtml`; other updates use `textContent`/`value`. Links and external data use validated URLs and `noopener noreferrer` for new tabs.
- **Input and storage hardening:** localStorage JSON is parsed defensively; profile fields, notes, shopping items, collections, saved recipes, favourites, ingredient lists and generated data are sanitized and length/count-limited; invalid enum/theme/avatar values fall back to allowed defaults; invalid saved Gemini keys are rejected and removed on load.
- **AI request hardening:** request timeouts/abort, in-flight duplicate-submit guard, free-tier cooldown, response schema/shape normalization, whole-word ordered substitution rules, and validation against diet/avoid-list/time/difficulty before showing recipes.
- **Accessibility and focus:** skip link, labeled controls, `aria-expanded`/`aria-pressed`/`aria-current`/`aria-busy`/`aria-valuenow` state updates, Escape handling order for profile popover → mobile menu → cooking mode → recipe details, focus trapping in cooking mode, focus return to the opener/card, and focusable result headings for fallback scroll targets.
- **Offline awareness:** an `online`/`offline` banner and an offline guard for live AI that falls back to on-device ideas without starting the free-AI cooldown.

### Important limits of the static deployment

GitHub Pages is static hosting and does not allow this repository to configure custom HTTP response headers. It currently sends `Strict-Transport-Security` on `*.github.io` but sends no `Content-Security-Policy` or `X-Frame-Options` header, and this repository has **no server, accounts, database or secret store**. Therefore:

- The CSP is delivered with a `<meta http-equiv>` tag. `frame-ancestors`, `X-Frame-Options`, `Permissions-Policy`, `Cross-Origin-Opener-Policy`/`Cross-Origin-Resource-Policy`, CSP reporting and similar header-only controls cannot be enforced through a meta tag; a host/proxy with configurable response headers is required for those. On a custom domain, configure HSTS at that host/CDN as well.
- A Gemini key entered in the UI lives in the user's browser and is sent to Google from the browser. **Never commit a real API key or any other secret to this repo or to `index.html`** — anything in static source is public. The committed value is a placeholder only.
- Free-AI rate limiting, abuse prevention and content moderation are best-effort client-side only. The public Pollinations endpoint and Google Gemini are third-party services with their own availability, quotas, terms and privacy policies.
- There is no login/authentication, no multi-device sync, no server-side backup, no payment flow and no server-side verification of AI outputs. `localStorage` is readable by anyone with access to the unlocked browser profile and is not encrypted.
- Share links encode a recipe name in the URL hash and resolve locally against the user's device data and the curated catalog. No personal data is uploaded by sharing; a copied link contains the recipe name only.

## Requirements for a real multi-user production deployment

The following are **not implemented** in this static repository and cannot be faked on GitHub Pages. They are required before claiming secure production backend services:

1. **Backend-for-frontend / API proxy** (for example serverless functions or a small Node/Express service):
   - `POST /api/recipes/generate` — authenticates the user/session, applies server-side rate limits and request size limits, calls the AI provider with server-held credentials, validates the response server-side, and returns only accepted recipes.
   - `GET /api/config` — public, non-secret configuration flags.
   - Never return provider keys or raw upstream errors to the client.
2. **Server-side environment variables** (names illustrative; configure in the hosting provider's secret manager, never in this repo):
   - `GEMINI_API_KEY` — server-side Gemini key with a restricted quota/project.
   - `AI_PROVIDER_URL`, `AI_PROVIDER_TOKEN` or `POLLINATIONS_TOKEN` — chosen free/fallback provider configuration.
   - `APP_ORIGIN`, `ALLOWED_ORIGINS` — CORS/origin allow-list.
   - `SESSION_SECRET`, `OAUTH_CLIENT_ID`, `OAUTH_CLIENT_SECRET`, `DATABASE_URL` — only if accounts are added.
   - `RATE_LIMIT_PER_USER_PER_MINUTE`, `RATE_LIMIT_PER_IP_PER_MINUTE` — abuse controls.
3. **Authentication routes/session handling** (if accounts are introduced): sign-in, callback, sign-out, session refresh, CSRF protection and secure `HttpOnly`/`SameSite` cookies. A real auth provider or audited library is required; do not hand-roll password storage.
4. **Database with access control:** tables for profiles, saved recipes, collections, notes, shopping lists and usage counters, with row-level security (RLS) policies or equivalent per-tenant authorization so one user cannot read or write another user's rows. Add migrations, backups, retention/deletion jobs and encryption at rest. Keep the existing guest mode and local data export as the no-account path.
5. **Security headers at the host/CDN:** `Content-Security-Policy` (response header, including `frame-ancestors 'none'` and report-only rollout), `Strict-Transport-Security`, `X-Content-Type-Options: nosniff`, `Referrer-Policy`, `Permissions-Policy`, `Cross-Origin-Opener-Policy` and `Cross-Origin-Resource-Policy`.
6. **Observability and operations:** privacy-preserving logs (never log ingredients, notes, API keys or prompts by default), error monitoring, uptime/quota alerts, key rotation, incident response and provider failover.
7. **Legal/privacy artifacts:** privacy notice describing on-device storage and transfers to the selected AI/image/font providers, terms of use and cookie/storage disclosures appropriate to your jurisdiction.

## Maintaining the CSP hashes

The two inline `<script>` blocks are hashed. If you edit either script, recompute the SHA-256 base64 hashes and update the `#ruviaCsp` meta tag; otherwise the edited script will be blocked by CSP. A quick Node check:

```js
const fs = require('fs');
const crypto = require('crypto');
const html = fs.readFileSync('index.html', 'utf8');
const bodies = [...html.matchAll(/<script>([\s\S]*?)<\/script>/g)].map(m => m[1]);
for (const b of bodies) {
  console.log("'sha256-" + crypto.createHash('sha256').update(b, 'utf8').digest('base64') + "'");
}
```

Do not add `'unsafe-inline'` to `script-src`. After updating the hashes, verify with the browser console open: there should be no CSP violations and Explore should hydrate all 33 curated recipes.

## Deployment

1. Edit the canonical `index.html` in this repository.
2. Recompute CSP hashes and run the checks with the browser console open.
3. Commit and push to `main`; GitHub Pages serves `index.html` at https://sreeharipraneeth16-cell.github.io/ruvia/.
4. If you maintain the second public copy in `ai-expense-tracker`, sync `ruvia.html` byte-for-byte from `index.html` and push that repository separately.
5. Verify the live URL with a cache-busting query string after Pages finishes deploying.

## Verification performed for this release

All checks were run against the final single-file `index.html` with the real CSP meta tag active (no CSP console errors):

- **Real Chrome (Puppeteer), desktop 1440 and mobile 390×844, Explore:** 99 passed, 0 failed — curated boot, 33-recipe catalog hydration, hero/toolbar search by name, ingredient, cuisine, meal and category (including “international”), suggestions keyboard flow, popular-search buttons, category/cuisine/dietary/cooking-time/difficulty multi-filter combinations (up to five simultaneously), every sort mode (popular, highest rated, newest, quickest, A–Z) under active filters, active chips and chip removal, clear-all from toolbar/panel/empty state, cooking-time chips, empty state actions, show-all/Load More pagination, simulated filter error with retry, simulated hydration error with recovery, fallback lifecycle (present pre-hydration, kept on hydration failure, removed only after successful render), desktop and mobile reload initialization, card keyboard/tap open and focus return, favourite toggle without opening details, safe detail image attributes, zero console/page errors, no horizontal overflow.
- **Real Chrome, production hardening:** 48 passed, 0 failed — corrupted localStorage sanitization, profile/form limits, theme persistence/fallback, key panel validation/save/remove/reload behavior, mobile nav and profile popover Escape ordering/focus, ingredient/step/cooking-mode progress ARIA, cooking-mode focus trap, offline banner and offline on-device fallback, duplicate request guard, deep link to an Explore recipe.
- **Real Chrome, no-JavaScript mode:** fallback message renders visibly (`1152×52` at 1440px), curated sections and search results are absent, and scripts do not run.
- **jsdom regression suites:** upgrade 36/36, redesign 85/85, AI 258/258.
- **Syntax:** both inline script blocks pass `node --check`; CSP meta contains both current hashes and no placeholder.
