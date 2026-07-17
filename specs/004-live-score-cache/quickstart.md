# Quickstart: Validate Live Score Cache + Web Slow-Network

## Prerequisites

- Ability to throttle network (Chrome DevTools Slow 3G, or OS throttle).
- Home shows `Result23d`.
- Spec/contracts: [spec.md](./spec.md), [contracts/result23d-cache-ui.md](./contracts/result23d-cache-ui.md), [contracts/web-slow-network.md](./contracts/web-slow-network.md).

## Setup

```bash
# from repo root
flutter pub get

# Mobile / default
flutter run

# Web — prefer RELEASE for size/SW claims
flutter build web --release
cd build/web && python3 -m http.server 8081
# open http://localhost:8081 and Chrome DevTools

# Debug web (DDC) — OK for API/logic only, NOT for size/memory claims
flutter run -d web-server --web-hostname=localhost --web-port=8080 lib/main.dart
```

```bash
export SPECIFY_FEATURE=004-live-score-cache
```

## Scenario A — After first success, slow refresh (P1)

1. Normal network: wait until `Result23d` shows real 2D/3D (not `---`).
2. Throttle to Slow 3G.
3. Re-trigger `live()` (home rebuild / profile refresh).
4. **Expect**: Previous values stay visible immediately; no placeholder-only flash.
5. On response: update if changed; no blank flash.

## Scenario B — Failure keeps last-known (P1)

1. After success, go offline / block `api/live`.
2. Trigger `live()`.
3. **Expect**: Last-known remains (not placeholders).

## Scenario C — Cold start without last-known (acceptable v1)

1. Kill session (no disk cache).
2. Launch on slow network.
3. **Expect**: Placeholders until first success.

## Scenario D — No traffic bloat / single-flight

1. Chrome Network: filter `live`.
2. Open home once after login.
3. **Expect**: At most one in-flight `GET /api/live` (no ×3 spam). Cache itself adds no timers.

## Scenario E — Web Console (release)

1. Open release build; clear console; login + home.
2. **Expect**: No repeated `Refused to set unsafe header "Accept-Encoding"` / `"User-Agent"`.
3. Wallet/topup: bank logos load (no CORS `net::ERR_FAILED` for logos; no `Unable to load asset: "assets/images/bank_logo/..."`).
4. Confirm `pubspec.yaml` lists `- assets/images/bank_logo/` (subdir not covered by `assets/images/` alone).

## Scenario F — Service Worker & Cache (release)

1. Application → Service Workers: Flutter `flutter_service_worker.js` controls `/`.
2. FCM worker must **not** steal `/` (dedicated push scope or merged).
3. Cache Storage `flutter-app-cache` present after first load.
4. Hard reload after deploy still gets new hashed assets (no permanent old-shell stuck).

## Scenario G — Font / first-load budget (release + Slow 3G)

1. Empty cache; Network throttle Slow 3G; reload.
2. **Expect**: Not downloading all 15 `icons_plus` TTF families after font trim fix.
3. Memory: release heap roughly tens of MB (not hundreds — debug DDC is invalid).

## Pass criteria

- [ ] SC-001 / SC-002 for A–B
- [ ] SC-004: one in-memory last-success snapshot
- [ ] D: no duplicate in-flight live spam
- [ ] E–G: web contracts in `web-slow-network.md`

## Out of scope for this quickstart

- Disk live-score persistence
- Full `2d_live_screen` rewrite
- Changing dedicated live-screen polling interval
