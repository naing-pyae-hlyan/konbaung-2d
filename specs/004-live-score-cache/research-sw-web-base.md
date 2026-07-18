# Research addendum: Production SW registration under `/web/`

**Date**: 2026-07-18  
**Evidence**: Console + `curl -I` against `https://shwebo2d.com`

## Console noise (ignore)

| Log | Source | Action |
|-----|--------|--------|
| `contentscript.js` MaxListenersExceededWarning / ObjectMultiplex | Browser extension (e.g. wallet), not Flutter | **Ignore** — not app-owned |

## SW failure (fix)

**Error:**
```text
Service worker registration failed: SecurityError: Failed to register a ServiceWorker
for scope ('https://shwebo2d.com/') with script ('https://shwebo2d.com/firebase-messaging-sw.js'):
The script resource is behind a redirect, which is disallowed.
```

### Decisions

**Decision 1: App is served under `/web/`**  
**Rationale:** Live HTML has `<base href="/web/">`. Correct SW file returns **200** `text/javascript` at  
`https://shwebo2d.com/web/firebase-cloud-messaging-push-scope/firebase-messaging-sw.js`.  
Root `https://shwebo2d.com/firebase-messaging-sw.js` returns **302 → `/web/`** (HTML), which browsers reject for SW scripts.

**Decision 2: Register SW with base-relative URLs**  
**Rationale:** `web/index.html` and `FCMUtils` used absolute paths starting with `/…`, which resolve to the **domain root**, not `/web/`.  
**Fix:** Resolve against `<base href>` / `Uri.base` so paths become `/web/firebase-cloud-messaging-push-scope/…`.

**Decision 3: Keep FCM scope under the Flutter app base**  
**Rationale:** Flutter asset SW owns `/web/` (not site `/`). FCM scope must be  
`/web/firebase-cloud-messaging-push-scope/` so it does not compete with Flutter’s SW.

**Alternatives considered:**
- Move app to domain root — ops change; not required if base-relative registration works.
- Put SW at domain root without redirect — server config; still wrong while app lives under `/web/`.
- Ignore FCM on web — loses push; rejected.

## Build / deploy note

```bash
flutter build web --release --base-href /web/
```

Upload `build/web/` to the server’s `/web/` directory. After deploy, hard-refresh so stale SW/HTML is replaced.
