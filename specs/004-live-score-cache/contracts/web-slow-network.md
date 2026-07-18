# Contract: Flutter Web Slow-Network Behavior

**Feature**: `004-live-score-cache`  
**Evidence**: Chrome DevTools MCP (2026-07-17) on debug `:8080` and release `:8081`

## C-WEB-001 — Measure release, not debug DDC

- **MUST NOT** treat debug module graphs (~1200 requests, ~27 MB JS, ~360 MB heap) as production performance.
- **MUST** validate size, SW, Cache Storage, and Slow 3G on `flutter build web --release`.

## C-WEB-002 — Service Worker ownership of `/`

- Flutter release **MUST** own root scope via `flutter_service_worker.js` for asset caching.
- FCM registration **MUST NOT** permanently replace Flutter’s root SW.
- Acceptable: FCM under dedicated push scope, or push handlers merged into Flutter SW.
- FCM SW script/scope URLs **MUST** resolve against `<base href>` / `Uri.base` (e.g. `--base-href /web/`). Domain-root absolute paths that redirect to the app base break registration (`SecurityError: script resource is behind a redirect`).

## C-WEB-003 — Cache Storage

- After first successful release load, Cache Storage **SHOULD** contain `flutter-app-cache` (and manifest).
- Precache **MUST NOT** require shipping unused multi-MB icon font families after the font-trim fix.
- Old-asset recovery: new deploy updates SW version; users get new shell after activation (no custom eternal cache outside Flutter SW).

## C-WEB-004 — Network

- Post-login home open: at most **one** in-flight `GET /api/live` (coalesced).
- Web Dio client **MUST NOT** set forbidden headers `Accept-Encoding` or `User-Agent`.
- Bank logo URLs used on web **MUST** succeed (CORS-enabled CDN/S3 or local assets)—no repeated CORS failures.
- Bundled bank logos under `assets/images/bank_logo/` **MUST** be listed explicitly in `pubspec.yaml` (Flutter does **not** recurse into subdirectories of `assets/images/`).

## C-WEB-005 — Startup budget (targets after fixes)

| Asset class | Target guidance |
|-------------|-----------------|
| Unused `icons_plus` fonts | Remove from cold load / precache (today ~4.3 MB all 15) |
| App JS | `main.dart.js` ~3.3 MB release (gzip on host) |
| CanvasKit | CDN chromium wasm; rely on browser cache after first visit |
| Live API | Stale-while-revalidate UI; do not block first paint when last-success exists |

## C-WEB-006 — Console hygiene (web)

- After Dio web guard: no spam of “Refused to set unsafe header”.
- Remaining Flutter/framework deprecation issues: track, not block, unless app-owned.

## Non-goals

- Claiming debug-mode TTI as product KPI
- Disabling Flutter SW entirely to “fix” FCM
- Cross-session disk cache of live scores (optional later)
