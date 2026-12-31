# Ruvia

Ruvia is a privacy-first recipe discovery and AI cooking assistant delivered as **one static, no-build `index.html`** (HTML + CSS + JavaScript). It can be opened directly from disk or served by any static host such as GitHub Pages.

- **Live site (GitHub Pages):** https://sreeharipraneeth16-cell.github.io/ruvia/
- **Second public copy:** https://sreeharipraneeth16-cell.github.io/ai-expense-tracker/ruvia.html

## What is in the app

- **Create (AI cooking assistant):** add one or many ingredients, mark any of them **use first** for food that needs using soon, choose diet, time, style, cuisine, spice, servings and an optional avoid-list plus budget / high-protein vegetarian goals, then generate up to 3 recipes with the free AI (no key) or your own Google Gemini key. Every recipe card explains **why it matches** (ingredients used, use-first priority, budget, high-protein, time, difficulty, cuisine, diet/avoid checks, pantry coverage), shows a ⏳ *Uses soon* badge when it includes a use-first ingredient, labels nutrition as **AI estimate, not lab-tested**, and can be regenerated individually to get a genuinely different dish. Every ingredient must carry a quantity; duplicates, ignored use-first ingredients and unsafe or diet-/allergy-breaking substitutions are rejected before display.
- **Explore:** a curated 33-recipe catalog with search by name, ingredient, cuisine, meal type and recipe category (including category labels such as “Breakfast”, “Healthy meals” and “International cuisine”), live suggestions and popular searches, category tiles, cuisine tiles, cuisine filter chips covering every cuisine in the catalog (including International) with live recipe counts, seven dietary/budget filters, a dedicated cooking-time filter row (under 15 / under 30 minutes), difficulty, sorting (most popular, highest rated, newest, quickest, A–Z), combined filters, active filter chips, clear-all, Load More pagination (which moves keyboard focus to the first newly revealed card), matched search terms highlighted in result titles, and real loading, empty and error/retry states. Controls work on desktop and mobile (collapsible filter panel on small screens).
- **Recipe details:** ingredients with scaled servings and quick 1× / 2× / 3× serving presets (over-limit presets disabled), ingredient checklist, step-by-step method with optional timers, an active-step position indicator and next/previous controls, full-screen photo lightbox (click the hero photo, close with Esc, backdrop or Close, with focus trap and scroll lock), interactive substitutions with **Use this swap** / **✓ Swapped in** toggles that update the ingredient checklist, copied ingredients and this recipe's shopping-list items in place (method steps keep the original wording and the UI says so), live shopping-list sync when servings change (quantities update in place without duplicates and bought ticks reset when an item changes), nutrition estimates, personal rating/notes, sharing, print and save/cookbook actions. **Cooking mode** adds a clickable step rail with done ticks, large readable step text, keyboard support and a focus trap, timer announcements inside the overlay and a **Finish** action that appears only after every step is marked done.
- **Personalised discovery (For You, Recently viewed, Smart recommendations):** the Explore page now opens with a local-only personalisation layer that reranks the 33-recipe catalog from the user's own signals — diet, favourite cuisines, saved recipes, favourites, recently viewed recipes, preferred cooking time, skill level, available ingredients (with extra weight for items marked **use first**), preferred meal types and budget / high-protein goals. Hard filters always win: the profile diet, the generator diet (strictly combined, never loosened) and profile + custom allergens/avoid lists exclude recipes before scoring. Every pick carries an honest reason chip (favourite cuisine, meal, time, pantry match, goal, skill level or popularity). Sections: **Recommended for You**, **Recently viewed** (newest first, image / title / cooking time, reopen, remove one entry, clear history, de-duplicated, capped at 12), **Because You Like {cuisine} Food** (dynamic title, shown only with ≥2 eligible dishes), **Quick Meals for You** (honours the preferred time limit, sensible 30-minute default), **Based on Your Ingredients**, **Similar to Your Favourites** (or *More Like What You Viewed*), and **Explore Something New** (novel cuisines / styles). Recipes are never repeated across rails; seen (saved / favourited / viewed) recipes are not pushed back as fresh picks; new users get a sensible crowd-pleaser start. Cards work as horizontal scroll-snap carousels with previous / next controls on desktop and swipeable rails on mobile, with responsive grids that stay inside the viewport, dark-theme styles, reduced-motion support and empty states when filters exclude everything. Nothing is random and nothing leaves the device; recipe notes and profile bio are never used in or exposed by recommendations.
- **My Recipes and Profile:** saved recipes, favourites, collections, recently generated recipes, local profile and cooking preferences, personal statistics, theme, data export (including `recentlyViewed`, recipe notes and the shopping list), backup import and clear-data controls. The cookbook has four real tabs — Saved / Favourites / Recently generated / Collections — that switch panels by click/tap or with ArrowLeft / ArrowRight / Home / End, refresh the visible count for the active panel (recipes for the first three, collections for Collections), and remember the toolbar search/sort across tabs.
- **Privacy-first local mode:** no account, no analytics, no server owned by this project. Without any setup, personal data stays in this browser's `localStorage` and the app makes no cloud requests. An optional `window.ruviaCloudSync` adapter hook (`{ enabled: true, push(payload) }`) lets a host page opt into syncing a versioned snapshot (`profile`, `saved`, `favourites`, `recentlyViewed` — never notes); it is off unless a provider explicitly enables it.
- **Optional cloud accounts, cross-device sync and backup/restore (bring your own Supabase):** off by default. You can connect your own Supabase project (see [Optional cloud accounts, sync and backup](#optional-cloud-accounts-sync-and-backup)), create an account or sign in with email + password, and sync profile/preferences, saved and personal recipes, favourites, collections, recently generated and recently viewed recipes, and theme across devices. Recipe notes and the shopping list are **never uploaded**. Local mode keeps working exactly as before, offline changes queue and sync when back online, and conflicting edits from two devices are merged instead of silently overwritten. Local backup export/import works with or without an account.

## Explore behavior and the no-JavaScript fallback

Explore is fully JavaScript-driven: the catalog is validated and hydrated on load, then all search, filters, sorting and dynamic cards run in the browser.

```html
<noscript id="exploreNojsFallback"><p class="explore-nojs">Recipe search, filters and the curated collection need JavaScript. Please enable JavaScript in your browser to explore Ruvia's recipes.</p></noscript>
```

- When JavaScript is **enabled**, the browser does not render `<noscript>` content (its box is `0x0`) and it is not hidden with CSS. The Explore scripts initialize at the end of `<body>`, after the Explore markup exists, validate the catalog and render the UI.
- The fallback element is **removed from the live DOM only after catalog hydration and the first Explore render succeed** (`removeExploreFallback()` in `loadExplore()`). It is not removed to hide a failure.
- If catalog hydration fails, the fallback stays in the DOM while the Explore error panel with a retry button is shown. A successful retry then removes it. While the catalog is unavailable, interactions such as typing a search, choosing a popular search or clearing filters keep the error panel and retry button in place instead of switching to a loading skeleton that could never resolve. The same rule applies before hydration finishes: only a hydrated catalog can enter the ready state.
- When JavaScript is **disabled or blocked** (browser setting, hardened preview, script-blocking extension), the scripts never run, so the fallback stays and is displayed — and it is accurate, because the curated sections are rendered by JavaScript too.
- If you see the fallback in a normal browser, JavaScript failed to run in that environment. Check the browser console and any script-blocking extension/preview setting.

**Explore loading check (no fallback bug found):** the concern that "the JavaScript fallback message" might replace the Explore interface was investigated in real Chrome against both the local build and the live GitHub Pages URLs. With JavaScript enabled the catalog hydrates (33 recipes, 28 cards in the initial Explore view: curated sections + first results page), the `#exploreNojsFallback` element is removed from the DOM, and the fallback text is not visible; there are zero console errors or CSP violations at 320–1440 px. With JavaScript disabled, the fallback message renders visibly (1152×52 px at 1440 px) and no curated cards exist. The automated suites below cover both states.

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
| Recipe images and fonts | Loaded from Unsplash, Pexels, Burst (Shopify), Rawpixel and Wikimedia thumbnails, plus Google Fonts. | None. |

AI output is validated in the browser before display (structure, a non-empty quantity for every ingredient, at least one user ingredient, every use-first ingredient rule, diet/avoid-list/budget/high-protein/time/difficulty/servings constraints, duplicate-name and regenerate-same-dish rejection, unsafe food-preparation patterns, and nutrition consistency). Suggested substitutions are filtered against the same diet, avoid-list and budget rules, so a swap can never reintroduce an allergen or forbidden ingredient. Gemini requests carry a 30-second abort timeout; a stalled model is skipped for the next model, and if no model answers the app hands over once to the free AI (with an honest “unavailable” notice) or to checked on-device ideas. AI nutrition values are labelled **“Estimated by AI per serving”**; internally inconsistent macro/calorie estimates are dropped instead of shown. Curated recipes may show **“Typical estimate per serving — not laboratory-tested”** and a static popularity rating only when a popularity value exists. Ratings and notes you enter are private, on-device data. Ingredient quantities scale dynamically with fractions and mixed numbers (for example `1/2 cup`, `1 1/2 cups`).

### Local storage keys

All keys are plain `localStorage` entries (not encrypted). They may contain your profile, generated recipes, saved recipes, collections, favourite recipe names, shopping list, theme, generation counter and optional API key.

| Key | Purpose |
| --- | --- |
| `ruvia_profile` | Local profile and cooking preferences |
| `ruvia_saved` | Saved recipe snapshots |
| `ruvia_favs` | Favourite recipes |
| `ruvia_collections` | Cookbook collections |
| `ruvia_recent` | Recently generated recipes |
| `ruvia_viewed` | Recently viewed recipes (sanitised snapshots + viewed time, newest first, de-duplicated by name, capped at 12) |
| `ruvia_shopping` | Shopping list |
| `ruvia_notes` | Private recipe ratings and notes (keyed by recipe name) |
| `ruvia_generations` | Generation counter |
| `ruvia_cooked` | Recipes marked as cooked counter |
| `ruvia_theme` | `light` or `dark` |
| `ruvia_gemini_key` | Optional own Gemini API key (only if you choose to save one) |
| `ruvia_cloud_config` | Optional Supabase connection: `{ url, anonKey, savedAt }` (public project URL + public anon/publishable key only) |
| `ruvia_cloud_session` | Supabase auth session (access/refresh tokens, expiry, user id/email) while signed in |
| `ruvia_cloud_meta` | Sync bookkeeping: device id, `lastSyncedAt`, `dirty`/`dirtyAt`/`reason`, last conflict time, and `base` (the last synced payload used for 3-way merges) |
| `ruvia_cloud_conflict_backup` | Safety copy of this device's data saved when a merge had to reconcile edits from another device |

Clearing browser site data removes these entries, including any cloud session, so you would sign in again. The Profile section's export button creates a local JSON file from this data (including `recentlyViewed`, notes and the shopping list). The recently-viewed history is stored only in `ruvia_viewed`; removing a single entry rewrites that one key, and clearing history resets it to `[]`.

### Optional cloud accounts, sync and backup

Cloud sync is **optional and bring-your-own-backend**: the app talks directly to a Supabase project you configure, over `fetch` to the project's REST/Auth endpoints. Nothing is bundled with credentials, and no request is made to any cloud endpoint until you save a project URL and public key in the **Profile → Cloud sync & devices** card. Local mode is always available and fully functional.

#### Setting up your own Supabase project

1. Create a free project at [supabase.com](https://supabase.com).
2. In the Supabase dashboard open **SQL Editor**, paste the contents of [`supabase/schema.sql`](supabase/schema.sql) and run it. The script is idempotent and creates:
   - table `public.ruvia_user_data` (`user_id uuid` primary key referencing `auth.users(id) on delete cascade`, `payload jsonb`, `updated_at bigint`, `device_id text`, `schema_version int`), one row per user;
   - row-level security enabled with four policies (`ruvia_read_own`, `ruvia_insert_own`, `ruvia_update_own`, `ruvia_delete_own`) restricted to the `authenticated` role and `auth.uid() = user_id`, so a signed-in user can only read/write their own row;
   - `revoke all` from `public` and `anon`, with `select, insert, update, delete` granted only to `authenticated`;
   - `public.delete_my_account()` — a `security definer` (`set search_path = ''`) function that deletes `auth.uid()`'s own `auth.users` row (cascading to the data row), executable only by `authenticated`.
3. In **Project Settings → API**, copy the **Project URL** and the **public anon key** (or the newer `sb_publishable_…` key). Paste them into **Profile → Cloud sync & devices → Connect a Supabase project** and press **Save cloud setup**.
4. Create an account with email + password in the same card (or sign in if you already have one). If your Supabase project has email confirmation enabled, confirm the email from the link Supabase sends, then sign in. For quick personal testing you can disable email confirmation in **Authentication → Providers → Email**.
5. Optional: in **Authentication → URL Configuration** you do not need redirect URLs, because the app uses password sign-in and sign-up without OAuth redirects.

**Accepted credentials:** the project URL must be `https://<project-ref>.supabase.co` (HTTPS, no path/port/query). The key field accepts a legacy `anon` JWT (whose `role` claim is `anon` and whose `ref` matches the project) or a new `sb_publishable_…` key. It rejects `service_role` JWTs, anything not matching the project, and `sb_secret_…` keys with an explanation. Only public client keys belong in a browser; **never** put a service-role/secret key in this app, in `index.html` or in this repo.

#### What syncs and what never leaves the device

- **Synced (cloud payload, `schema: 2`):** profile + cooking preferences, saved recipes, favourites, collections, recently generated recipes, recently viewed recipes, generation counter and theme.
- **Never uploaded:** private recipe notes/ratings (`ruvia_notes`) and the shopping list (`ruvia_shopping`). They stay in `localStorage` and are included only in a backup file that you export yourself. The Gemini API key is never uploaded either.
- **Local backup file (export):** `ruvia-personal-data.json` with `{ app: 'ruvia', schema: 2, exportedAt, profile, saved, favourites, recent, recentlyViewed, collections, generated, theme, notes, shopping }` — the complete on-device dataset, usable with or without a cloud account.
- **Restore:** **Import backup** reads the file (max 2 MB), validates it is a Ruvia backup (`app` must be `ruvia` if present; at least one recognised field), sanitises every field with the same limits as local storage, and shows a preview with a summary and profile name. Confirm is two-step. By default the backup is **merged** into current data (profile only replaces an untouched default; saved/recent/viewed/collections merge and de-duplicate; favourites union; higher generation count wins; dark theme is kept if either side is dark; notes and shopping merge). Tick **Replace** before confirming to overwrite the local dataset with the backup instead. After restore the UI refreshes and, if signed in, a cloud sync is scheduled.

#### Sync behaviour

- **Triggers:** real changes to synced data mark the device dirty and schedule an auto-sync about 0.9 s later; the app also syncs on sign-in, on **Sync now**, when the browser comes back **online**, and when the tab becomes **visible** again.
- **Protocol:** pull the user's row → compare with the last synced `base`; if unchanged locally, adopt remote; if no remote row, insert with `Prefer: resolution=ignore-duplicates,return=representation`; if local is ahead, conditional `PATCH` with `updated_at=eq.<pulled updated_at>` so a concurrent write is detected (empty result → conflict, retried up to 3 times); if both sides changed, a 3-way merge against `base` is computed, applied locally and pushed.
- **Merging:** the merge is field-wise where it can be (favourites union, saved/collections merged by name/id with the newer copy winning, recents/recently-viewed merged newest-first and capped, profile merged by change against `base`, generated count maxed). When a merge reconciles edits from another device, the device's earlier payload is kept locally in `ruvia_cloud_conflict_backup` and the status says so. If three attempts still conflict, the app keeps local data + the dirty flag and shows a retry error; the next sync merges.
- **Offline/failures:** a sync attempted offline or on a network failure leaves `dirty` set, keeps your data on this device, shows a friendly message and retries on reconnect / next change / **Sync now**. A failing cloud never blocks local browsing, saving, or AI generation.
- **Status:** the badge shows **Local only**, **Not signed in**, **Syncing…**, **Offline**, **Sync issue**, **Changes pending**, **Synced** or **Signed in**, with a status line and a message area (for example first sync: "Synced to the cloud for the first time."; merge: "Merged changes from another device. A copy of this device's earlier data was kept locally as a safety backup."). If the table/function is missing the message tells you to run `supabase/schema.sql`.
- **Sign out** clears the local session and sync metadata but keeps your local data. Signing back in (or in on another device) syncs again.
- **Delete cloud account** (two-step confirm) calls `delete_my_account` with your access token, which deletes the Supabase auth user and cascades to the synced row; the app then clears the local session and returns to local mode. **Data on this device is kept**, and the status says so. To remove everything, also use the local clear-data controls / clear browser site data.

#### Security model of the cloud feature

- Only public client credentials are stored in the browser; the `anon`/publishable key is not a secret by itself. All protection of user rows relies on Supabase Auth + the RLS policies in `supabase/schema.sql`, not on hiding the key.
- The app never stores or transmits your Supabase password; auth goes directly to Supabase's `/auth/v1/signup` and `/auth/v1/token?grant_type=password` endpoints. Session tokens live in `localStorage` under `ruvia_cloud_session`, are refreshed when expired, and are sent only to your Supabase project origin.
- All cloud payloads are sanitised on both read and write, and rendered values are escaped. The project URL and key are validated before any request is made. The CSP `connect-src` allows only `https://*.supabase.co` in addition to the AI endpoints and `'self'`.
- There is no server of ours in the middle: the browser talks directly to your Supabase project over HTTPS with CORS. You own the project, its quotas and its data.

#### Legacy host-page sync hook

If a host page defines `window.ruviaCloudSync = { enabled: true, push(payload) { ... } }` before user activity, `scheduleCloudSync()` debounces (250 ms) and calls `push` with `{ version: 1, reason, updatedAt, profile, saved, favourites, recentlyViewed }` after real profile / preference / saved / favourite / viewed changes. Without an enabled adapter — or if the adapter throws or rejects — the app stays fully local and continues working. A failing provider never breaks local discovery, and recipe notes are never included in the payload. This hook is independent of the optional Supabase sync above.

## Food photography sources, formats and fallbacks

All food photography is loaded directly from verified remote sources; there is no local image build pipeline. Every photo used by the homepage hero, Explore cards, category and cuisine tiles, profile cards, recipe details, cookbook cards and generated recipe cards was visually checked against its recipe and is unique across the curated catalog and Explore tiles.

### Licensed sources

| Host | Used for | Licence / notes |
| --- | --- | --- |
| `images.unsplash.com` | Hero, several curated recipes, Explore tiles and generated-card pool | Unsplash License (free commercial use, no attribution required). |
| `images.pexels.com` | Curated recipes (e.g. French onion soup) | Pexels License (free use, no attribution required). |
| `burst.shopifycdn.com` | Home hero, Creamy Tomato Pasta, category/cuisine upgrades, profile cards and generated-card pool | Burst by Shopify — free commercial-use stock photos, no attribution required. Serves JPEG only. |
| `images.rawpixel.com` | Strawberry Chia Smoothie Bowl (CC0 public-domain food photo) | Rawpixel CC0 public-domain image. |
| `thumb.wikimedia.org` | Curated recipes, Chinese/Mediterranean/Thai/French cuisine tiles | Wikimedia Commons thumbnails; individual files retain their Commons licence/attribution terms. |

Each URL assignment lives in `EXPLORE_RECIPES`, `EXPLORE_CATEGORIES`, `EXPLORE_CUISINES`, the `profile-*` markup, the hero markup/preload in `<head>`, and the generated-card pool in `dishImage()`. The CSP `img-src` allow-list contains exactly these image hosts (plus `'self'`, `data:` and `blob:`).

### Responsive delivery (`responsiveImageData` / `responsiveImageAttrs`)

- **Unsplash:** `auto=format&fit=crop&w=<w>&q=80`; the CDN negotiates AVIF/WebP/JPEG from the browser `Accept` header and accepts arbitrary widths.
- **Pexels:** `auto=compress&w=<w>`; already-compressed AVIF/WebP/JPEG negotiation at arbitrary widths.
- **Burst:** `width=<w>&format=pjpg&exif=0&iptc=0`; arbitrary widths, JPEG only.
- **Rawpixel:** fixed long-edge renders rewritten to real-width candidates — `image_1000` (782w) as `src`, plus `image_1000` 782w / `image_800` 800w / `image_1300` 1017w in `srcset`.
- **Wikimedia:** thumbnails are only available at standard width buckets (250/330/500/960/1280/1920 px); requested widths are mapped up to the next standard bucket and deduplicated in `srcset`.
- **Unknown hosts:** rendered as a single safe `src` with no `srcset`.

Every generated `<img>` declares `width`/`height` for layout-shift prevention, `loading="lazy"` and `decoding="async"` by default, plus responsive `srcset`/`sizes` where the host supports it. The homepage hero and recipe-detail hero are exceptions that load eagerly with `fetchpriority="high"`; the homepage hero is also preloaded in `<head>` with matching `imagesrcset`/`imagesizes`.

### Alt text, proportions and fallbacks

- Images have descriptive alt text that names the dish or purpose (for example “Creamy Tomato Pasta — Italian dish, ready to serve”); decorative popular-row thumbnails use `alt=""` inside a labelled button.
- Fixed CSS frames reserve each photo's space before it loads (Explore media `4/3` with an ivory placeholder, profile cards `16/8`, fixed-height cookbook/dish image frames, and the detail hero's fixed minimum height).
- A global capture-phase `error` listener replaces any photo that fails to load with the inline branded `FALLBACK_IMG` SVG (allowed by CSP `data:`) and removes stale `srcset`/`sizes`. Explore also reveals each photo on load, skips the skeleton animation for cached images, and removes the skeleton once loaded.
- Generated recipe cards use an 18-photo verified pool with keyword-aware selection (pasta, noodle soup, curry, tacos, sushi, salad, toast, crepes, fruit/smoothie, dessert, salmon, Greek/Mediterranean, appetizers and meat) and a per-render used-image `Set`, so recipes generated together never repeat the same photo.
- AI-provided `image` values pass through `safeDishImageUrl`, which only accepts the five verified image hosts above; anything else is dropped and falls back to the generated-card pool.

## Security model and implemented controls

Implemented in `index.html`:

- **Content Security Policy** meta tag (`#ruviaCsp`) with SHA-256 hashes for both inline scripts, no `'unsafe-inline'`/`'unsafe-eval'` for scripts, and an explicit allow-list for styles, fonts, images and connections:
  - scripts: same origin plus hashes of the two inline `<script>` blocks;
  - styles: same origin, inline styles (the app uses `style` attributes and `<style>`), Google Fonts CSS;
  - fonts: Google Fonts static files;
  - images: same origin, `data:`, `blob:`, Unsplash, Pexels, Burst (Shopify), Rawpixel, Wikimedia thumbnails;
  - connections: same origin, Google Generative Language API, Pollinations text API, and `https://*.supabase.co` (only for the optional user-configured cloud sync);
  - `object-src 'none'`, `base-uri 'self'`, `form-action 'self'`.
- **No inline event handlers, `eval` or `new Function`.** Interactions are attached with `addEventListener` or delegated listeners.
- **Output encoding:** dynamic text placed into `innerHTML` is passed through `escapeHtml`; other updates use `textContent`/`value`. Links and external data use validated URLs and `noopener noreferrer` for new tabs.
- **Input and storage hardening:** localStorage JSON is parsed defensively; profile fields, notes, shopping items, collections, saved recipes, favourites, ingredient lists and generated data are sanitized and length/count-limited; invalid enum/theme/avatar values fall back to allowed defaults; invalid saved Gemini keys are rejected and removed on load. Backup import is size-limited (2 MB), schema-checked and sanitised field by field; cloud payloads go through the same sanitizers on read and write.
- **Cloud hardening:** the project URL is restricted to `https://<ref>.supabase.co` with no path/port/query; key inspection accepts only a legacy `anon` JWT (role `anon`, matching project `ref`) or an `sb_publishable_…` key and rejects `service_role`/`sb_secret_…` keys; user rows are protected by RLS (`auth.uid() = user_id`) and no `anon` grants; account deletion is self-service through a `security definer` RPC with a pinned `search_path`; recipe notes and the shopping list are excluded from every cloud payload.
- **AI request hardening:** request timeouts/abort, in-flight duplicate-submit guard, free-tier cooldown, response schema/shape normalization, whole-word ordered substitution rules, and validation against diet/avoid-list/time/difficulty before showing recipes.
- **Accessibility and focus:** skip link, labeled controls, `aria-expanded`/`aria-pressed`/`aria-current`/`aria-busy`/`aria-valuenow` state updates, Escape handling order for profile popover → mobile menu → photo lightbox → cooking mode → recipe details, focus trapping in cooking mode and the photo lightbox, focus return to the opener/card, and focusable result headings for fallback scroll targets.
- **Offline awareness:** an `online`/`offline` banner and an offline guard for live AI that falls back to on-device ideas without starting the free-AI cooldown.

### Important limits of the static deployment

GitHub Pages is static hosting and does not allow this repository to configure custom HTTP response headers. It currently sends `Strict-Transport-Security` on `*.github.io` but sends no `Content-Security-Policy` or `X-Frame-Options` header. This repository itself has **no server, no database and no secret store**; the optional cloud feature talks to a Supabase project that the user creates and owns. Therefore:

- The CSP is delivered with a `<meta http-equiv>` tag. `frame-ancestors`, `X-Frame-Options`, `Permissions-Policy`, `Cross-Origin-Opener-Policy`/`Cross-Origin-Resource-Policy`, CSP reporting and similar header-only controls cannot be enforced through a meta tag; a host/proxy with configurable response headers is required for those. On a custom domain, configure HSTS at that host/CDN as well.
- A Gemini key entered in the UI lives in the user's browser and is sent to Google from the browser. **Never commit a real API key or any other secret to this repo or to `index.html`** — anything in static source is public. The committed value is a placeholder only. The same applies to Supabase keys: only the public `anon`/publishable key is ever pasted into the app; a `service_role` or `sb_secret_…` key is rejected and must never be shipped to a browser.
- Free-AI rate limiting, abuse prevention and content moderation are best-effort client-side only. The public Pollinations endpoint and Google Gemini are third-party services with their own availability, quotas, terms and privacy policies.
- **Accounts and cloud sync are optional and user-supplied.** Without a configured Supabase project there is no login, no multi-device sync and no server-side backup — only local mode, local backup files and the host-page `window.ruviaCloudSync` hook (which only delegates to a provider supplied by the host page). With a configured project, authentication, email delivery, password hashing, token signing and row access control are provided by that Supabase project under its own settings and quotas; the app stores the resulting session tokens in `localStorage` (not encrypted; readable by anyone with access to the unlocked browser profile) and never sees or stores the password. Production operation of that project — email confirmation settings, backups/PITR, rate limits, SMTP, monitoring and retention — is the project owner's responsibility.
- Without an account, `localStorage` is readable by anyone with access to the unlocked browser profile and is not encrypted. There is no payment flow and no server-side verification of AI outputs.
- Share links encode a recipe name in the URL hash and resolve locally against the user's device data and the curated catalog. No personal data is uploaded by sharing; a copied link contains the recipe name only.

## Requirements for a real multi-user production deployment

The optional Supabase integration covers account sign-up/sign-in, per-user row security, cross-device sync and cloud-account deletion against a backend the user owns (see [`supabase/schema.sql`](supabase/schema.sql)). The following are still **not implemented or operated by this static repository** and cannot be faked on GitHub Pages; they are required before claiming secure production backend services:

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
3. **Authentication routes/session handling:** the optional client integration uses Supabase Auth email + password sign-up/sign-in with token refresh and sign-out, so password storage is not hand-rolled. If you need OAuth/SSO, MFA, custom SMTP/email templates, `HttpOnly` cookie sessions or CSRF-protected server routes, configure or add those through Supabase or your own service.
4. **Database with access control:** [`supabase/schema.sql`](supabase/schema.sql) provides one `ruvia_user_data` row per user with RLS (`auth.uid() = user_id`), no `anon` grants, a `delete_my_account()` function and verification queries. Notes and shopping lists are not synced. For production, the project owner should add migrations, backups/PITR, retention/deletion jobs, encryption-at-rest review, abuse/rate controls and monitoring; keep local mode and local backup files as the no-account path.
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
3. Commit and push to `main`; GitHub Pages serves `index.html` at https://sreeharipraneeth16-cell.github.io/ruvia/. No build step is required; `supabase/schema.sql` ships alongside the page as documentation/SQL for users who opt into cloud sync and is not executed by Pages.
4. If you maintain the second public copy in `ai-expense-tracker`, sync `ruvia.html` byte-for-byte from `index.html` and push that repository separately.
5. Verify the live URL with a cache-busting query string after Pages finishes deploying; the live copy must match the repository file's SHA-256.

Cloud sync remains off until someone pastes their own Supabase project URL and public key into the app; deploying the page does not expose or activate any backend.

## Verification performed for this release

All checks were run against the final single-file `index.html` with the real CSP meta tag active (no CSP console errors):

- **Real Chrome (Puppeteer), desktop 1440 and mobile 390×844, Explore:** 121 passed, 0 failed — curated boot, 33-recipe catalog hydration, all 9 catalog cuisines present as filter chips with live recipe counts (including International, 5 recipes, suggested and selectable from search suggestions), trending picks restricted to recipes added within the last 7 days using calendar-day math (verified across month-end and leap-year boundaries), hero/toolbar search by name, ingredient, cuisine, meal and category (including “international”), highlighted search terms in matching card titles (single and multi-token queries, markup escaped, curated cards left unhighlighted), suggestions keyboard flow, popular-search buttons, category/cuisine/dietary/cooking-time/difficulty multi-filter combinations (up to five simultaneously), every sort mode (popular, highest rated, newest, quickest, A–Z) under active filters, active chips and chip removal, clear-all from toolbar/panel/empty state, cooking-time chips, empty state actions, show-all/Load More pagination with focus moved to the first newly revealed card, simulated filter error with retry, simulated hydration error with recovery (including interactions during failure staying on the error panel with no endless skeleton), fallback lifecycle (present pre-hydration, kept on hydration failure, removed only after successful render), desktop and mobile reload initialization, card keyboard/tap open and focus return, favourite toggle without opening details, editorial imagery checks (five licensed image hosts, Unsplash `auto=format` / Pexels `auto=compress` negotiation, Burst `width`+`format=pjpg` srcset, Rawpixel `image_1000` src + 782/800/1017w srcset, Wikimedia standard-bucket mapping, responsive `srcset`/`sizes`, descriptive alt text, lazy/eager/async decoding attributes, no duplicate images across 33 recipes + 8 categories + 8 cuisines, unknown-host and unsafe-image rejection), detail hero responsive srcset with eager/high-priority loading, zero console/page errors, no horizontal overflow. The same 121 checks also pass against both live URLs.
- **Visual + live-network audit (Puppeteer, desktop 1440 and mobile 390×844):** homepage hero, Explore hero, all 8 category tiles, all 8 cuisine tiles (including four Wikimedia thumbnails), trending cards, all four profile cards, Creamy Tomato Pasta detail hero (Burst), Strawberry Chia Smoothie Bowl detail hero (Rawpixel) and generated cards all loaded with `naturalWidth > 0`, zero console errors, zero failed requests and zero horizontal overflow. Generated cards with four sample recipes showed four distinct, keyword-relevant photos (pasta bowl, fruit bowl, curry bowl, smoked salmon).
- **Explore v2 visual audit (Puppeteer, desktop 1440, mobile 390×844, light + dark):** all 9 cuisine chips with counts fit on one row on desktop (1038/1116 px panel) and wrap cleanly at 44 px touch height on mobile; the International chip shows its selected state and yields 5 results; search-term highlights render with readable contrast in light and dark themes; zero console errors and zero horizontal overflow at both sizes.
- **Real Chrome, recipe detail + cooking guide (Puppeteer, CSP active, desktop 1280×900 and mobile 390×844):** 37 passed, 0 failed — deep link to Creamy Tomato Pasta, responsive two-column desktop / single-column mobile layout, photo lightbox opens with focus on Close + scroll lock, large photo loads at natural size and fits the viewport, Esc closes lightbox first and restores focus to the hero photo button while details stay open, backdrop click closes, 1× / 2× / 3× serving presets rescale checklist quantities and notes, adding all 8 ingredients to the shopping list and scaling to 2× updates existing items in place (no duplicates, bought tick reset, status message), interactive swap toggles checklist row + pressed button + shopping item and restores on undo while method text stays unchanged, step position indicator follows Next/Previous, cooking mode opens focused with 4-dot step rail, timer starts/pauses/resets, dot jump, done tick, ArrowLeft navigation, Finish appears only after all steps are done and exits with focus restored and confirmation message, plus zero overflow, page errors or CSP violations at both sizes.
- **JSdom detail/cook-mode upgrade section:** included in the AI suite below (lightbox focus trap/Esc/backdrop, presets, shopping sync with no duplicates, swap apply/undo + copied ingredients, step position, cook-mode rail/finish, in-overlay timer live region, over-limit presets for an 8-serving recipe, state reset when opening another recipe).
- **Real Chrome, production hardening:** 48 passed, 0 failed — corrupted localStorage sanitization, profile/form limits, theme persistence/fallback, key panel validation/save/remove/reload behavior, mobile nav and profile popover Escape ordering/focus, ingredient/step/cooking-mode progress ARIA, cooking-mode focus trap, offline banner and offline on-device fallback, duplicate request guard, deep link to an Explore recipe.
- **Real Chrome, no-JavaScript mode:** fallback message renders visibly (`1152×52` at 1440px), curated sections and search results are absent, and scripts do not run.
- **Real Chrome, AI cooking-assistant smoke (mocked fetch, CSP active):** 16 passed, 0 failed — timeout on the first Gemini model skips to the next model in the same round, every Gemini request carries an `AbortSignal`, all-3-model timeout falls back once to the free AI with a 2400-token budget and the honest “saved-key AI was unavailable” notice (never blaming the key, never exposing it), use-first ⏳ badge on all generated cards, and fractional quantities (`1/2 cup`, `1 1/2 small`) scale correctly through 2 → 4 → 2 servings in the details view.
- **jsdom regression suites:** upgrade 36/36, redesign 85/85, AI 375/375 (includes use-first enforcement, duplicate/regenerate rejection, mandatory ingredient quantities, substitution safety filtering, nutrition consistency, fraction scaling, Gemini timeout/HTTP-400 fallback paths, free-AI token budget, and the recipe-detail/cooking-guide upgrade section with lightbox, serving presets, shopping sync, interactive swaps, step position, cook-mode step rail/finish and timer announcements).
- **Personalised discovery — jsdom suite:** 54 passed, 0 failed — no-JS/raw-markup safety (personalisation root hidden without scripts, no baked-in cards, unique ids, rail controls wired), viewed-history storage (snapshot sanitisation, origin fallback, case-insensitive dedupe, newest-first cap 12, corrupt/mixed storage handling, human time labels, remove/clear semantics, oversized-name truncation), deterministic scoring (identical repeated builds/rankings, no `Math.random`, cuisine/time/skill/pantry/use-first signals shift scores, hard diet and allergen filters including token boundaries, seen items excluded, new-user section shape, all-filtered empty engine state), DOM rendering (reasons, privacy of name/bio/notes, profile save, meal filter, typed chickpeas, detail-save refresh, Viewed rail content, reopen/remove/clear lifecycle with focus and announcements, stale-entry refusal, XSS-named history entry inert, two-step clear saved/recent refresh, export payload includes `recentlyViewed`, no adapter no-op, no fetch/XHR) and the optional cloud-sync adapter contract (disabled no-op, enabled debounced versioned payload, no notes, throwing and rejecting providers swallowed).
- **Personalised discovery — real Chrome (Puppeteer, CSP active, desktop 1440×1000 + mobile 390×844, isolated browser contexts, light + dark):** 67 passed, 0 failed — clean new-user rails and empty states, no duplicate recipes across rails, real horizontal carousel scrolling and 44 px arrow controls, keyboard Enter opens a recommendation and records it, vegetarian profile hard filter with dynamic "Because You Like Indian Food" rail, 30-minute Quick Meals preference, "Similar to Your Favourites" excluding seeds, privacy of profile name/bio/notes in DOM and reasons, zero fetch/XHR network calls, favouriting refreshes rails, Vegan + generator Non-veg stays vegan, dairy + peanut filtering and an all-filtered empty state that never crashes Explore, Recently viewed lifecycle (record, newest-first order, dedupe on reopen, remove with focus return, persistence across reload, clear history, stale-entry refusal), history cap 12 + XSS hardening, profile/preference UI saves, Breakfast meal reasons, chickpea ingredient rail + use-first, detail-save refresh, clean-user save → Similar appears, optional adapter payload/debounce/no network/no notes, mobile no-overflow with 310 px cards and 40×40 px remove controls, tap opens detail, dark theme.
- **Cloud accounts, sync + backup/restore — jsdom suites (mocked Supabase REST/Auth at the fetch layer, protocol-faithful):** suite A 136 passed / 0 failed, suite B 242 passed / 0 failed. Coverage includes: URL and key validation (valid anon JWT, publishable key, service-role/secret/mismatched-project rejections), local mode makes zero cloud requests, config save/change/cancel, sign-up (with and without email confirmation), sign-in errors, session refresh and expiry, sign-out, sync status labels, first sync insert, pull/adopt, conditional PATCH, concurrent-write detection with retry, 3-way merge (profile/favourites/saved/collections/recent/viewed), conflict backup copy, repeated-conflict retry error then later merge, offline queueing → online push, network failure keeps dirty data, 404 setup hint, notes and shopping excluded from cloud payloads, backup export payload (includes notes + shopping), import validation (empty, non-JSON, wrong schema/too large, unrecognised), merge vs replace restore, two-step account deletion (calls `delete_my_account`, keeps local data, returns to local mode), storage corruption tolerance, XSS-named data inert, and the legacy `window.ruviaCloudSync` adapter contract.
- **Cloud accounts, sync + backup/restore — real Chrome E2E (Puppeteer, CSP active, Supabase mock injected via request interception with CORS preflight):** 117 passed, 0 failed — mobile 390×844 flow from local mode through cloud setup, account creation, sign-in, sync, second-device merge, conflict handling, backup export/import, offline/reconnect and two-step account deletion, with zero page errors, CSP violations or unexpected network requests.
- **Real Chrome, Explore/cookbook/profile checks against the final build (Puppeteer, desktop 1280×900, CSP active):** 32 passed, 0 failed — JavaScript-disabled page shows the `<noscript id="exploreNojsFallback">` message visibly (1152×52 px) with zero Explore cards and the CSP meta present in the delivered HTML; with JavaScript enabled, Explore hydrates, the fallback element is gone, a trending recipe can be saved and favourited through the details view, all four cookbook tabs switch panels with real mouse clicks (Favourites, Recently generated, Collections, Saved), a collection is created from the Collections tab, ArrowLeft / Home / End move focus and panels with correct `aria-selected`, the count reflects the active panel, and there are zero CSP violations, console errors or page errors.
- **Explore / personalisation / cookbook / profile regression — jsdom suite:** 445 passed, 0 failed — Explore hydration and curated sections, no-JS fallback markup, search debounce and loading skeletons, suggestions keyboard flow, combined filters/sort/chips/clear-all, empty state and Load More pagination, personalisation baseline/reasons/dedupe/favourite-cuisine/ingredients/recently viewed/similar/vegan + peanut hard filters, cookbook tabs (mouse + keyboard, counts, search, sort, remove via details), collections create/rename/add/remove/two-step delete, stored-profile reload persistence, profile validation, theme and two-step clears. **This suite caught a real bug:** the cookbook tabs had no click/keyboard handlers, so Saved / Favourites / Recently generated / Collections could not be switched by the user. Fixed in `index.html` (`bindCookbookTabs()`) and covered in both jsdom and Chrome.
- **AI generation — jsdom suite (mocked network):** 255 passed, 0 failed — 15 scenarios: no-ingredients guard (no network), own-key panel validation/save/remove, Free AI POST success with 3 validated cards + recent + cooldown countdown and guards, Gemini own-key success and 429 model failover, Gemini 400 bad-key fallback with honest notice, Gemini 503 on all models (three models × three rounds) then free-AI fallback, malformed Free AI output twice → on-device ideas, validation-failed answers → on-device ideas, POST blocked → GET route success, POST+GET garbage → on-device ideas, AbortError timeout → on-device ideas, offline (zero network), rate-limit 429 with parsed wait + countdown, duplicate-submit guard, and regenerate-in-place (different-dish prompt, only one card changed, recent + count updated).
- **Responsive / mobile audit — real Chrome (Puppeteer), widths 320, 360, 375, 390, 414, 768, 1024, 1440:** Explore hydrated on every width, 28 cards in the initial Explore view, 0 document-level horizontal overflow (`scrollWidth == innerWidth`) and 0 console/page errors at every width, and the cloud card/badge stay inside the viewport at every width. At 320 px the page body has 9 px of clipped overflow from pre-existing content and 6 small tap targets (ingredient/goal/filter controls that predate this release); all cloud buttons/inputs are at least 48 px tall, full-width on small screens, and use 16 px input text on mobile to prevent iOS focus zoom.
- **CSP:** hashes restamped after the final script edit — `'sha256-/4YwfnMGTDJ7IK9Z9M5/IpfpD+lm33FAYtKS2vDG9Eg='` (main script) and `'sha256-McgKR72lQ5M85m6pEB4zxq39EALElLHWqvgHTn0ulIg='`; the verifier confirmed both scripts compile, both hashes match, the placeholder is gone, and `connect-src` includes `https://*.supabase.co`.
- **Not verified against a live Supabase project:** no Supabase project/credentials were available in this environment. The cloud flows were verified against a protocol-faithful in-memory mock implementing the same `/auth/v1/*` and `/rest/v1/ruvia_user_data` + `/rest/v1/rpc/delete_my_account` shapes, CORS preflight, RLS-equivalent per-user isolation checks in the mock, and conditional PATCH semantics. Real-project configuration (schema execution, email confirmation settings, CORS, quotas, RLS behaviour under Supabase Auth) must be confirmed once a project is connected, using the steps in [Optional cloud accounts, sync and backup](#optional-cloud-accounts-sync-and-backup).
- **Live deployment check (both GitHub Pages URLs, after the mirror sync):** `https://sreeharipraneeth16-cell.github.io/ruvia/` and `https://sreeharipraneeth16-cell.github.io/ai-expense-tracker/ruvia.html` each serve bytes identical to the canonical `index.html` (SHA-256 `3A1F1D695C98CD105AA212ECC61490E2193D1FA0EBE626504792AE0D74FCDBB0`, 814,214 bytes). In real Chrome against both live URLs: Explore hydrates, the `#exploreNojsFallback` element is absent with JavaScript enabled, the personalisation root renders, and 3 trending cards load with zero console/page errors; the cloud E2E (mocked Supabase at the network layer) passes 117/117 against each live URL; the no-JS fallback check and cookbook-tab mouse/keyboard checks pass 32/32 against each live URL.
- **Syntax:** both inline script blocks pass `node --check`; CSP meta contains both current hashes and no placeholder.
