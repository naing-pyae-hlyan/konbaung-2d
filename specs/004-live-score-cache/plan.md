# Implementation Plan: Live Score Cache & Slow-Network UX

**Branch**: `004-live-score-cache` (artifacts on `dev`) | **Date**: 2026-07-17 | **Spec**: [spec.md](./spec.md)

**Input**: Feature specification from `/specs/004-live-score-cache/spec.md` + Chrome DevTools MCP audit of Flutter Web (debug + release)

## Summary

Improve slow-network UX for home live results **and** address DevTools-proven Flutter Web bottlenecks that make the app feel broken on slow nets:

1. **P1 (spec)**: Session **last-success `LiveScoreData`** on `LiveCubit`; paint immediately during loading/fail; refresh async. Coalesce duplicate `live()` (observed ×3 after login).
2. **P1 (web, from audit)**: Cut unused `icons_plus` font payload (~4.3 MB); resolve FCM vs Flutter **service worker scope conflict** on `/`.
3. **P2**: Stop setting forbidden Dio headers on web; fix bank logo CORS/assets (**must declare `assets/images/bank_logo/` in pubspec — Flutter does not recurse `assets/images/`**); improve S3 cache headers.
4. **P1 (prod)**: FCM SW registration must resolve against `<base href="/web/">` — root-absolute `/firebase-…` hits a **302 → /web/** and browsers throw SecurityError. See [research-sw-web-base.md](./research-sw-web-base.md).

`tempLiveScoreResp()` remains a placeholder factory only—not a cache.

## Technical Context

**Language/Version**: Dart 3 / Flutter (app `2.0.2+25`)

**Primary Dependencies**: `flutter_bloc` (`LiveCubit`), `LiveRepository` + Dio `CancelToken`, Flutter Web bootstrap + `firebase-messaging-sw.js`

**Storage**: In-memory session last-success (v1). Release web uses Flutter SW Cache Storage for assets (not live API data).

**Testing**: Manual slow-network + Chrome DevTools checks per [quickstart.md](./quickstart.md); optional cubit tests if patterned

**Target Platform**: Flutter mobile (primary) + **Flutter Web** (audit/evidence; web fixes where minimal)

**Project Type**: Existing Flutter app (`lib/features/gaming/`, `lib/core/network/`, `web/`)

**Performance Goals**:
- Last-known score paint with no wait on HTTP when last-success exists
- No duplicate in-flight `live()` from the same session triggers where easy to prevent
- Web first-load: avoid shipping unused icon fonts; reliable Flutter asset SW
- Measure release builds only for size/memory claims

**Constraints**: No unrelated refactors; no lottery rule changes; no build side effects; placeholders only when no last-success

**Scale/Scope**: `result_23d.dart` + `LiveCubit`; small web/`dio_client`/`icons_plus` import fixes from audit

**Unknowns resolved**: See [research.md](./research.md) §B (DevTools: console, SW/cache, network, performance)

## Constitution Check

*GATE: Must pass before Phase 0 research. Re-check after Phase 1 design.*

Constitution file is still a Spec Kit placeholder. Applied practical gates:

| Gate | Status | Notes |
|------|--------|-------|
| Spec completeness | PASS | P1 stories + DevTools-backed web slow-net items |
| Simplicity / YAGNI | PASS | In-memory last-success; targeted web fixes only |
| Scope discipline | PASS | Cache/network UX + audit-minimal web fixes |
| Correctness over rename | PASS | Placeholder vs last-success kept distinct |
| Performance honesty | PASS | Debug DDC size not claimed as prod; release measured |

**Post-design re-check**: PASS — research/data-model/contracts/quickstart align with stale-while-revalidate + web audit findings.

## Project Structure

### Documentation (this feature)

```text
specs/004-live-score-cache/
├── plan.md
├── research.md              # Phase 0 — code review + DevTools decisions
├── data-model.md
├── quickstart.md
├── contracts/
│   ├── result23d-cache-ui.md
│   └── web-slow-network.md  # DevTools-derived web contracts
└── tasks.md
```

### Source Code (touch points)

```text
lib/core/network/dio_client.dart          # web-safe headers
lib/core_exp.dart                         # avoid blanket icons_plus export if possible
web/index.html                            # FCM SW scope (do not steal /)
web/firebase-messaging-sw.js
lib/features/gaming/presentation/
  ├── bloc/live_cubit.dart                # last-success + single-flight
  └── widgets/result_23d.dart             # paint last-success
```

**Structure Decision**: Keep gaming feature module; web SW/header/font fixes stay minimal and local.

## Complexity Tracking

> No constitution violations requiring justification.

Web SW merge into Flutter SW is **higher complexity** than scoping FCM to a non-`/` path — prefer scope separation unless product requires custom Flutter SW hooks.
