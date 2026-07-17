# Tasks: Live Score Cache & Slow-Network UX

**Input**: Design documents from `/specs/004-live-score-cache/`

**Prerequisites**: plan.md, spec.md, research.md, data-model.md, contracts/, quickstart.md

**Tests**: Not requested in spec — no automated test tasks

**Organization**: Tasks grouped by user story; web audit work from plan/research in Phase 6–7

## Format: `[ID] [P?] [Story] Description`

- **[P]**: Can run in parallel (different files, no dependencies on incomplete tasks)
- **[Story]**: US1 / US2 / US3 maps to spec user stories
- Descriptions include exact file paths

## Path Conventions

Flutter paths under `lib/`, `web/`; feature docs under `specs/004-live-score-cache/`

---



## Phase 1: Setup (Shared Infrastructure)

**Purpose**: Confirm feature scope and touch points before code changes

- [x] T001 Confirm feature scope from `specs/004-live-score-cache/plan.md` and `specs/004-live-score-cache/contracts/result23d-cache-ui.md` (Result23d + LiveCubit last-success; web fixes from audit are additive)
- [x] T002 [P] Inventory call sites of `live()` / `tempLiveScoreResp()` in `lib/features/gaming/presentation/widgets/result_23d.dart`, `lib/features/gaming/presentation/bloc/live_cubit.dart`, and `lib/core/constants/data_const.dart`

---



## Phase 2: Foundational (Blocking Prerequisites)

**Purpose**: Session last-success holder on `LiveCubit` — required before UI stories

**⚠️ CRITICAL**: No user story UI work until this phase is complete

- [x] T003 Add session `lastKnownLiveScore` field on `LiveCubit` in `lib/features/gaming/presentation/bloc/live_cubit.dart` per `specs/004-live-score-cache/data-model.md`
- [x] T004 Update successful `live()` path in `lib/features/gaming/presentation/bloc/live_cubit.dart` to set last-success only on usable `liveData`; never clear on `LiveScoreLoading` / `LiveScoreFail` / cancel
- [x] T005 Expose `lastKnownLiveScore` getter on `LiveCubit` in `lib/features/gaming/presentation/bloc/live_cubit.dart` for `Result23d` seeding

**Checkpoint**: Cubit holds last-success across loading/fail

---



## Phase 3: User Story 1 - Instant last-known score on home (Priority: P1) 🎯 MVP

**Goal**: `Result23d` paints last-known 2D/3D immediately when session last-success exists

**Independent Test**: After one successful live fetch, throttle network and rebuild/reopen home `Result23d`; last-known values appear on first paint (quickstart Scenario A)

### Implementation for User Story 1

- [x] T006 [US1] Seed `Result23d` display from `LiveCubit.lastKnownLiveScore` (or current `LiveScoreLoaded`) in `lib/features/gaming/presentation/widgets/result_23d.dart`
- [x] T007 [US1] Render last-known for non-loaded `LiveScoreState` paths in `lib/features/gaming/presentation/widgets/result_23d.dart` per `contracts/result23d-cache-ui.md`
- [x] T008 [US1] Use `tempLiveScoreResp()` only when no last-success exists in `lib/features/gaming/presentation/widgets/result_23d.dart`
- [x] T009 [US1] Remove build-time mutation as sole cache source of truth in `lib/features/gaming/presentation/widgets/result_23d.dart`

**Checkpoint**: US1 independently testable on home card

---



## Phase 4: User Story 2 - Non-blocking background refresh (Priority: P1)

**Goal**: Refresh stays async; loading/fail never blank the card when last-known exists

**Independent Test**: With last-known present, trigger `live()` under high latency / offline (quickstart Scenarios A–B)

### Implementation for User Story 2

- [x] T010 [US2] Keep async `doAfterBuild(() => liveCubit.live())` in `lib/features/gaming/presentation/widgets/result_23d.dart` without awaiting network before painting last-known
- [x] T011 [US2] Ensure `LiveScoreLoading` / `LiveScoreFail` in `lib/features/gaming/presentation/widgets/result_23d.dart` do not revert to placeholders when last-success exists
- [x] T012 [US2] On `LiveScoreLoaded` in `lib/features/gaming/presentation/widgets/result_23d.dart`, replace values only from successful payload (no blank flash)

**Checkpoint**: US1 + US2 stale-while-revalidate on home card

---



## Phase 5: User Story 3 - Lightweight session cache without traffic bloat (Priority: P2)

**Goal**: In-memory only; placeholders ≠ cache; reduce duplicate in-flight `live()` (DevTools saw ×3 after login)

**Independent Test**: One in-memory snapshot; home open does not spam overlapping `GET /api/live` (quickstart Scenario D)

### Implementation for User Story 3

- [x] T013 [P] [US3] Clarify in `lib/core/constants/data_const.dart` that `tempLiveScoreResp()` is a placeholder factory (not API cache)
- [x] T014 [US3] Remove unused `_defaultWidget` dead code from `lib/features/gaming/presentation/widgets/result_23d.dart` if still present
- [x] T015 [US3] Verify no new timers/polling were added in `lib/features/gaming/presentation/widgets/result_23d.dart` and `lib/features/gaming/presentation/bloc/live_cubit.dart`
- [x] T016 [US3] Add single-flight / coalesce for overlapping `live()` in `lib/features/gaming/presentation/bloc/live_cubit.dart` so concurrent callers share one in-flight request (keep cancel semantics for intentional supersede; avoid ×3 `/api/live` after login)
- [x] T017 [US3] Manually verify with Chrome Network (or proxy) that a single home open after login yields at most one in-flight `GET /api/live` per `specs/004-live-score-cache/quickstart.md` Scenario D

**Checkpoint**: Lightweight cache + no duplicate live spam

---



## Phase 6: Web Slow-Network Hardening (from plan / `contracts/web-slow-network.md`)

**Purpose**: DevTools-proven Flutter Web bottlenecks; measure **release** builds only

**Independent Test**: quickstart Scenarios E–G on `flutter build web --release`

### Implementation

- [x] T018 [P] Guard Dio forbidden headers on web in `lib/core/network/dio_client.dart` (`kIsWeb`: omit `Accept-Encoding` and do not set `User-Agent`) per `contracts/web-slow-network.md` C-WEB-004
- [x] T019 [P] Fix FCM vs Flutter SW conflict: change registration in `web/index.html` so `firebase-messaging-sw.js` does not steal root `/` (dedicated push scope or documented merge); keep Flutter `flutter_service_worker.js` as root controller in release per C-WEB-002
- [x] T020 Reduce unused `icons_plus` font payload: stop blanket `export 'package:icons_plus/icons_plus.dart'` in `lib/core_exp.dart` and switch call sites to a single icon family (or Material) so `FontManifest` / SW precache no longer ship all ~~15 TTFs (~~4.3 MB)
- [x] T021 [P] Fix bank logo CORS failures for web: replace `shwebo2d.com/download/bank_logo/*` usage with CORS-safe CDN/S3 or bundled assets (files under wallet/topup payment UI, e.g. `lib/features/wallet/presentation/`)
- [x] T022 [P] Document or request S3/CDN long `Cache-Control` for immutable profile/slider keys (ops note in `specs/004-live-score-cache/research.md` or deploy docs) — app code change only if URL builder lives in-repo

**Checkpoint**: Release web passes Scenarios E–G targets

---



## Phase 7: Polish & Cross-Cutting Concerns

**Purpose**: Validate full quickstart; keep diffs focused

- [x] T023 Run manual validation for Scenarios A–D (mobile or web) per `specs/004-live-score-cache/quickstart.md`
- [x] T024 [P] Run release web validation Scenarios E–G per `specs/004-live-score-cache/quickstart.md` and `contracts/web-slow-network.md`
- [x] T025 [P] Confirm unrelated lottery business rules untouched; scope limited to listed files
- [x] T026 Review FR-005/FR-006/FR-007 and C-WEB-* compliance against final diff

---



## Dependencies & Execution Order



### Phase Dependencies

- **Setup (Phase 1)**: Done
- **Foundational (Phase 2)**: Done — blocked UI stories
- **US1 (Phase 3)**: Done — MVP
- **US2 (Phase 4)**: Done — builds on US1 display
- **US3 (Phase 5)**: T013–T015 done; **T016–T017 remaining**
- **Web (Phase 6)**: Can start in parallel with T016 (different files); T020 may touch many UI imports — sequence after T018/T019 if staffing limited
- **Polish (Phase 7)**: After T016–T022 desired set



### User Story Dependencies

- **US1 (P1)**: Complete
- **US2 (P1)**: Complete (depends on US1 wiring)
- **US3 (P2)**: Remaining coalesce (T016) depends on `live_cubit.dart` from Phase 2



### Parallel Opportunities

- T018 ∥ T019 ∥ T021 ∥ T022 (different files)
- T016 (cubit) can run while T018/T019/T021 progress
- T020 conflicts with many UI files — run alone or after import inventory
- T023 ∥ T024 after implementation (mobile vs web)

---



## Parallel Example: Remaining work

```bash
# Parallel web/header fixes:
Task: "T018 Guard Dio headers on web in lib/core/network/dio_client.dart"
Task: "T019 Fix FCM SW scope in web/index.html"
Task: "T021 Fix bank logo CORS/assets in wallet presentation"

# Sequential / careful:
Task: "T016 Single-flight live() in lib/features/gaming/presentation/bloc/live_cubit.dart"
Task: "T020 Trim icons_plus fonts via lib/core_exp.dart + call sites"
```

---



## Implementation Strategy



### MVP First (already delivered)

1. Phases 1–4 (US1 + US2) — last-known home card — **done**
2. Validate Scenario A–B on device if not yet



### Next increment (recommended)

1. **T016–T017** — single-flight `live()` (closes US3 + DevTools ×3 live)
2. **T018 + T019** — quick web hygiene (headers + SW scope)
3. **T020** — largest slow-net win (~4.3 MB fonts)
4. T021–T022 then Phase 7 validation



### Suggested remaining MVP for “web fast on slow nets”

**T016, T018, T019, T020** then T024.

---



## Notes

- Do not add disk live-score persistence (FR-007)
- Do not treat `tempLiveScoreResp()` as cached API data (FR-004)
- Do not claim debug DDC size/memory as prod KPIs (C-WEB-001)
- Prefer SW scope separation over merging FCM into Flutter SW unless product requires it
- `2d_live_screen.dart` alignment remains optional follow-up

