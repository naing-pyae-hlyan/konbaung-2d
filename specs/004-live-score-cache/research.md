# Research: Live Score Cache & Slow-Network UX

**Feature**: `004-live-score-cache`  
**Date**: 2026-07-17  
**Evidence**: Chrome DevTools MCP on Flutter Web (`debug` :8080 + `release` :8081) + code review of `Result23d` / `LiveCubit` / `dio_client` / `web/index.html`

## A. Live-score session cache (product scope)

### Review findings (current implementation)

In `result_23d.dart`:

- Widget field `latestUpdate`, initialized to `LiveScoreData.empty()`.
- On `LiveScoreLoaded`, assigns `latestUpdate = state.success.liveData ?? tempLiveScoreResp()`.
- On non-loaded `LiveScoreState` (loading/fail), renders `latestUpdate` instead of placeholders.

| Goal | Met? | Notes |
|------|------|-------|
| Avoid long `---` while **refetching** after a success | Partially | Same `State` instance only |
| Show cached data ASAP on slow network | No (cold / recreate) | Starts empty; not a real API cache |
| Duplicate `/api/live` traffic | Observed live | See §B.3 |

### Decisions (live score)

1. **Cache = last successful `LiveScoreData` on `LiveCubit`** (session), not `tempLiveScoreResp()`.
2. **UI policy**: paint last-success on loading/fail; placeholders only when no last-success.
3. **Keep emitting `LiveScoreLoading`**; UI ignores it for content when last-success exists.
4. **v1 no disk**; optional later.
5. **Coalesce in-flight `live()`** (nice-to-have) — confirmed needed by DevTools (3× `/api/live` after login).

---

## B. Chrome DevTools audit (Flutter Web × slow networks)

**Method**: `flutter run -d web-server --web-port=8080` (debug) + `flutter build web --release` served on `:8081`. Inspected Console, Network, Application (SW/Cache), Performance, Memory. User completed login on debug session.

### B.1 Console

| Issue | Root cause | Impact | Minimal fix |
|-------|------------|--------|-------------|
| `Refused to set unsafe header "Accept-Encoding"` / `"User-Agent"` (repeated) | `DioClient` sets both in `BaseOptions` / interceptor (`lib/core/network/dio_client.dart`). Browsers forbid these on XHR/fetch. | Console noise every API call; UA branding never applied on web; no functional break (browser sets real headers). | Guard with `kIsWeb`: omit `Accept-Encoding` and do not set `User-Agent` on web. |
| Issue: Deprecated feature used | Flutter/CanvasKit or browser API deprecation (count: 1). | Low until identified; track in release. | Re-check after next Flutter upgrade; ignore if framework-only. |
| Issue: form field missing `id`/`name`; password not in `<form>` | Flutter Web text fields map to bare `<input>`. | A11y / password-manager hints only. | Out of scope unless web login UX is a goal. |
| CORS errors loading `shwebo2d.com/download/bank_logo/*.png` | Cross-origin image fetch without CORS; canvas/`Image.network` needs CORS for some paths. | Broken bank logos on web wallet/topup; failed requests on slow nets waste retries. | Host logos under CORS (S3/CDN with ACAO) **or** bundle as assets **or** use `<img>` HTML view that does not taint. Prefer assets/S3 like other images. |

### B.2 Application — Service Worker & Cache Storage

| Mode | Service Worker | Cache Storage |
|------|----------------|---------------|
| **Debug** | Only `firebase-messaging-sw.js` (scopes `/` and FCM push scope). No Flutter asset SW. | Empty |
| **Release** | Controller: `flutter_service_worker.js?v=…`. Caches: `flutter-app-manifest`, `flutter-app-cache` (~31 entries incl. **all** `icons_plus` fonts). | Precaches app shell + fonts |

| Issue | Root cause | Impact | Minimal fix |
|-------|------------|--------|-------------|
| Dual SW registration on `/` | `web/index.html` registers `/firebase-messaging-sw.js` **and** Flutter bootstrap registers `flutter_service_worker.js` (same scope). | Whichever activates last wins. Release visit showed Flutter SW as controller → **FCM background SW may be displaced**. Debug has no Flutter SW → FCM-only. Risk of stale/wrong SW after deploy. | Register FCM SW under a **dedicated scope** (e.g. `/firebase-cloud-messaging-push-scope/`) **or** merge push handlers into Flutter SW custom script; do not compete for `/`. |
| Old asset cache problems | Flutter SW hashes assets; version bump updates SW. Competing FCM SW can interrupt activation. Debug `cache-control: max-age=0` is expected for DWDS. | Users may keep old JS/fonts until SW activates; dual registration increases confusion. | Keep single root SW (Flutter); document hard-refresh after deploy; avoid custom long-lived caches outside Flutter SW. |
| Precache of unused icon fonts | `icons_plus` registers **15** font families in `FontManifest.json`; Flutter SW precaches them. | First install / cold cache downloads ~**4.3 MB** icon fonts alone (~4.9 MB all fonts). Slow networks: long TTI before home is usable. | Stop exporting full `icons_plus` from `core_exp.dart`; use **one** icon set (or Material) + tree-shake / selective imports; or replace with SVG/icon font subset. |

### B.3 Network

**Debug cold start (not production-representative):** ~1200 module requests; ~**27 MB** JS (`dart_sdk.js` alone ~16 MB); heap ~**360–400 MB**. Use **release** for slow-network claims.

**Release (warm SW):** ~42 requests; ~**0.05 MB** transfer (most from SW cache); heap ~**46 MB**.

| Issue | Root cause | Impact | Minimal fix |
|-------|------------|--------|-------------|
| Duplicate `GET /api/live` (×3 after login) | Multiple callers: `Result23d.init` `doAfterBuild(live())`, profile refresh path, home rebuild. Cubit cancels prior token but still re-fetches. | Extra RTT + OPTIONS on web; on slow nets delays perceived “settled” UI; cancels in-flight useful response. | Single-flight / coalesce in `LiveCubit.live()`; seed UI from last-success (this feature). |
| Duplicate `POST /api/profile` (×2) | Profile refresh + post-login flow both fetch. | Extra payload on login; slow nets feel sticky. | Share one profile load after login; debounce refresh button. |
| Unnecessary `icons_plus` font downloads (15 TTF) | Package exports all icon fonts; app imports package broadly. | Dominant startup bandwidth after CanvasKit/`main.dart.js`. | See §B.2 fonts fix. |
| CanvasKit from gstatic (~5 MB wasm cold) | Default Flutter Web renderer. | First visit heavy; then browser/CDN cache. | Keep chromium CanvasKit; ensure CDN cache; optional `--web-renderer` / skwasm experiment later (not v1). |
| Failed bank logo requests | CORS (§B.1). | Failures + retries on wallet screens. | Bundle or CORS CDN. |
| **Bank logos “Unable to load asset” after T021 (29bc55a)** | PNGs lived in `assets/images/bank_logo/` but `pubspec.yaml` only declared `assets/images/` — Flutter **does not** include subdirectory files unless listed. | Android + Web: `Asset not found` for `assets/images/bank_logo/*.png`. | Add `- assets/images/bank_logo/` to `pubspec.yaml` assets; hot-restart / rebuild. |
| S3 profile/slider `Cache-TTL: 0` (Perf insight) | Object/CDN cache headers short/missing. | Repeat visits re-download images on slow nets. | Set long `Cache-Control` on S3/CloudFront for immutable keys; keep `?v=` busting. |

### B.4 Performance

| Metric / observation | Evidence | Notes |
|----------------------|----------|-------|
| Startup | Debug: many seconds + huge download. Release warm: shell from SW, fast. | Always measure **release** + Slow 3G. |
| CLS | Trace CLS ~0.01 | Splash → Flutter paint; acceptable. |
| Cache insight | ~1.2 MB wasted on DWDS client TTL=0 (debug only) | Ignore for prod; fix hosting headers for `main.dart.js` / assets if CDN not Flutter SW. |
| Third parties | gstatic CanvasKit ~573 ms main-thread cost in trace | Expected for Flutter Web. |
| Memory | Debug ~360 MB vs Release ~46 MB | Never profile memory in debug DDC. |
| Rendering | No blank canvas after load; login + home usable | Live card still depends on API unless last-success exists. |

### B.5 Goal mapping: “fast on slow networks”

| Lever | Effect on slow nets | Priority for this feature |
|-------|---------------------|---------------------------|
| Last-success live UI + single-flight `live()` | Instant score paint; fewer API RTTs | **P1 (in scope)** |
| Drop unused `icons_plus` fonts | Saves ~4 MB first load / precache | **P1 follow-up** (web-critical) |
| Fix Dio forbidden headers on web | Cleaner console; correct web HTTP | **P2 (tiny)** |
| Resolve dual SW (FCM vs Flutter) | Reliable asset cache + FCM | **P1 follow-up** (web deploy) |
| Bank logo CORS / assets | Fewer failed downloads | **P2** |
| S3 cache headers | Faster repeat media | **P2** (ops) — see §C |
| Disk live-score cache | Cold-start instant score | Out of scope v1 |

---

## C. S3/CDN Cache-Control (ops note — T022)

**Evidence**: Chrome DevTools Performance insight flagged S3 profile/slider objects with **Cache-TTL ≈ 0** (§B.3). Repeat visits re-download media on slow networks.

**Affected assets** (URLs from API, not built in-repo):

| Asset | Source | App usage |
|-------|--------|-----------|
| Profile avatars | `profile_url` on profile/login responses | `CircularProfile` in `lib/features/widgets/circular_profile.dart` |
| Home slider images | `slider[].url` on login response | `AdsSlider` in `lib/features/widgets/ads_slider.dart` |

**In-repo URL handling** (no S3 header builder exists — **docs/ops only**):

- **Profiles**: app appends `?v=<random>` on every widget build — intentional client cache-bust when avatar changes; CDN should still cache each distinct URL long-term.
- **Sliders**: app uses API URL as-is (no `?v=`). Backend should return versioned keys or `?v=<content-hash>` when slider image changes.

### Ops recommendation

Set long `Cache-Control` on **immutable object keys** (content-addressed paths or stable filenames replaced on update):

```
Cache-Control: public, max-age=31536000, immutable
```

| Layer | Action |
|-------|--------|
| **S3 object metadata** | Set `Cache-Control` on upload or via bucket default for `download/profile/*`, `download/slider/*` (and similar media prefixes). |
| **CloudFront behavior** | Respect origin `Cache-Control`; do **not** force `min-ttl=0` / `max-ttl=0` on media paths. Invalidate only when replacing objects in-place (prefer new keys instead). |
| **Content updates** | Publish new object key **or** bump `?v=` in API URL; keep app profile `?v=` busting as-is. |

**Example — set metadata on existing object (AWS CLI):**

```bash
aws s3 cp s3://BUCKET/download/profile/example.jpg s3://BUCKET/download/profile/example.jpg \
  --metadata-directive REPLACE \
  --cache-control "public, max-age=31536000, immutable"
```

**Example — default on upload (backend/uploader):**

```bash
aws s3 cp local.jpg s3://BUCKET/download/profile/user-123.jpg \
  --cache-control "public, max-age=31536000, immutable"
```

**Validation**: After deploy, DevTools → Network → select profile/slider image → Response headers show `cache-control: public, max-age=31536000` (or similar long TTL). Repeat navigation should show `(disk cache)` or `(memory cache)` on slow 3G.

**Out of scope**: No Dart changes unless a central in-repo CDN URL builder is added later.

---

## Resolved clarifications

| Unknown | Resolution |
|---------|------------|
| Is `tempLiveScoreResp` a real cache? | No — empty placeholder factory |
| Is widget-local field enough? | No for session recreate |
| Are duplicate live calls real? | Yes — DevTools saw 3× `/api/live` post-login |
| Does Flutter asset SW work in release? | Yes when it controls `/`; caches fonts + shell |
| Is FCM SW safe with Flutter SW? | No — conflict on `/`; must separate scopes or merge |
| Biggest slow-net download besides engine? | `icons_plus` fonts ~4.3 MB |
| Disk persistence required? | No for v1 |

## Alternatives considered

- Widget-only `latestUpdate` — incomplete.
- SharedPreferences live score — deferred.
- Disabling Flutter SW — hurts repeat visits; fix FCM scope instead.
- Keeping full `icons_plus` — rejected for slow-net web.
