# Tasks: First Time Onboarding

**Input**: Design documents from `/specs/001-first-time-onboarding/`

**Prerequisites**: plan.md, spec.md, research.md, data-model.md, contracts/onboarding-ui-contract.md, quickstart.md

**Tests**: Not requested — manual validation via quickstart.md only.

**Organization**: Tasks grouped by user story for independent implementation and testing.

## Format: `[ID] [P?] [Story] Description`

- **[P]**: Can run in parallel (different files, no dependencies)
- **[Story]**: User story label (US1, US2)

## Path Conventions

- Flutter app root: `lib/`
- Feature docs: `specs/001-first-time-onboarding/`

---

## Phase 1: Setup (Shared Infrastructure)

**Purpose**: Add dependency and scaffold onboarding module files

- [X] T001 Add `onboarding_overlay: ^3.2.3` to `pubspec.yaml` and run `flutter pub get`
- [X] T002 [P] Create `lib/features/main_layout/main_layout_onboarding.dart` with step ID constants and exact Burmese `bodyText` strings from `specs/001-first-time-onboarding/contracts/onboarding-ui-contract.md`

---

## Phase 2: Foundational (Blocking Prerequisites)

**Purpose**: Persistence and step definitions MUST exist before `MainLayoutScreen` integration

**⚠️ CRITICAL**: No user story work can begin until this phase is complete

- [X] T003 Add `MAIN_LAYOUT_ONBOARDING_COMPLETED` key plus `isMainLayoutOnboardingCompleted()` and `setMainLayoutOnboardingCompleted(bool)` helpers in `lib/core/services/sp_services.dart` per `specs/001-first-time-onboarding/data-model.md`
- [X] T004 Implement `buildMainLayoutOnboardingSteps({required List<FocusNode> focusNodes, required BuildContext context})` returning four `OnboardingStep` entries in `lib/features/main_layout/main_layout_onboarding.dart` per `specs/001-first-time-onboarding/contracts/onboarding-ui-contract.md` (overlay color, `hasLabelBox`, `hasArrow`, `ArrowPosition.autoVertical`, Pyidaungsu styles)
- [X] T005 Map `focusNodes[0..3]` to steps: profile refresh, bell, summary tab (index 2), settings tab (index 3) in `lib/features/main_layout/main_layout_onboarding.dart`

**Checkpoint**: Foundation ready — persistence API and step factory callable from screen

---

## Phase 3: User Story 1 - First launch walkthrough (Priority: P1) 🎯 MVP

**Goal**: First-time users see a four-step guided overlay on `MainLayoutScreen` highlighting refresh, notifications, summary tab, and settings tab with Burmese copy; completion persisted after step 4.

**Independent Test**: Clear onboarding flag → open `MainLayoutScreen` → complete all four steps in order → overlay closes → relaunch shows no overlay (see `specs/001-first-time-onboarding/quickstart.md` Scenario A).

### Implementation for User Story 1

- [X] T006 [US1] Add four `FocusNode` fields (`_focusProfileRefresh`, `_focusNotificationBell`, `_focusTabSummary`, `_focusTabSettings`), initialize in `initState`, dispose in `dispose` in `lib/features/main_layout/main_layout_screen.dart`
- [X] T007 [US1] Import `onboarding_overlay` and wrap existing `Scaffold` with `Onboarding` (`autoSizeTexts: true`, `steps: buildMainLayoutOnboardingSteps(...)`, `onChanged: _onOnboardingChanged`) in `lib/features/main_layout/main_layout_screen.dart`
- [X] T008 [US1] Wrap `ProfileRefreshButton` with `Focus(focusNode: _focusProfileRefresh, child: ...)` in `lib/features/main_layout/main_layout_screen.dart`
- [X] T009 [US1] Wrap bell `IconButton` with `Focus(focusNode: _focusNotificationBell, child: ...)` in `lib/features/main_layout/main_layout_screen.dart`
- [X] T010 [US1] Replace `bottomNavigationBar` with `Stack` containing `ConvexAppBar` plus `IgnorePointer` > `Row` of four `Expanded` > `Focus` > `SizedBox(height: 50)` widgets using tab focus nodes in `lib/features/main_layout/main_layout_screen.dart` per `specs/001-first-time-onboarding/contracts/onboarding-ui-contract.md`
- [X] T011 [US1] Implement `_onOnboardingChanged(int index)` to call `SpServices.setMainLayoutOnboardingCompleted(true)` when `index == 3` (last step, 0-based) in `lib/features/main_layout/main_layout_screen.dart`
- [X] T012 [US1] Implement `_maybeStartOnboarding()` async: skip if completed, skip if `Onboarding.of(context)?.controller.isVisible == true`, ensure `_selectedIndex == 0`, then `WidgetsBinding.instance.addPostFrameCallback` → `Onboarding.of(context)?.show()` in `lib/features/main_layout/main_layout_screen.dart`
- [X] T013 [US1] Invoke `_maybeStartOnboarding()` from notification permission `_requestNotificationPermission` `onCompleted` callback (after allow/decline) in `lib/features/main_layout/main_layout_screen.dart` per `specs/001-first-time-onboarding/research.md`
- [X] T014 [US1] Manual smoke test steps 1–4 copy and focus targets on home tab per `specs/001-first-time-onboarding/spec.md` acceptance scenarios 1–5

**Checkpoint**: User Story 1 fully functional — first visit shows walkthrough and persists completion

---

## Phase 4: User Story 2 - Returning user (Priority: P2)

**Goal**: Users who already completed onboarding never see the overlay again.

**Independent Test**: Set `main_layout_onboarding_completed` to `true` → open `MainLayoutScreen` → no overlay (see `specs/001-first-time-onboarding/quickstart.md` Scenario B).

### Implementation for User Story 2

- [X] T015 [US2] Verify `_maybeStartOnboarding()` returns immediately when `isMainLayoutOnboardingCompleted()` is `true` before any `show()` call in `lib/features/main_layout/main_layout_screen.dart`
- [X] T016 [US2] Manual validation: complete onboarding once, kill app, reopen → confirm no overlay on second launch per `specs/001-first-time-onboarding/quickstart.md` Scenario B

**Checkpoint**: User Stories 1 and 2 both satisfied — show once, never again

---

## Phase 5: Polish & Cross-Cutting Concerns

**Purpose**: Quality gates and edge-case validation

- [X] T017 Run `flutter analyze` on `lib/features/main_layout/` and `lib/core/services/sp_services.dart` and fix any issues
- [X] T018 [P] Validate edge case: onboarding starts only after permission dialog dismissed (not overlapping) per `specs/001-first-time-onboarding/quickstart.md` and spec edge cases
- [X] T019 [P] Validate edge case: `_selectedIndex` reset to `0` before show so `ProfileRefreshButton` is visible for step 1 per `specs/001-first-time-onboarding/quickstart.md` Scenario C
- [X] T020 [P] Confirm `FocusNode` dispose on `MainLayoutScreen` dispose — no leak warnings in debug per `specs/001-first-time-onboarding/quickstart.md` Scenario D

---

## Dependencies & Execution Order

### Phase Dependencies

- **Setup (Phase 1)**: No dependencies — start immediately
- **Foundational (Phase 2)**: Depends on T001 (package) and T002 (file scaffold) — **BLOCKS all user stories**
- **User Story 1 (Phase 3)**: Depends on Phase 2 completion
- **User Story 2 (Phase 4)**: Depends on T011–T013 (completion write + guard read); thin validation layer on US1
- **Polish (Phase 5)**: Depends on Phase 3–4 completion

### User Story Dependencies

- **User Story 1 (P1)**: Starts after Foundational — no dependency on US2
- **User Story 2 (P2)**: Depends on US1 completion persistence (T011) and guard (T015); independently testable via flag + relaunch

### Within User Story 1

```text
T006 (FocusNodes) → T007 (Onboarding wrapper) → T008, T009, T010 [P] (Focus targets)
T004/T005 (steps factory) → T007
T003 (persistence) → T011, T012
T011, T012, T013 → T014 (smoke test)
```

### Parallel Opportunities

- **Phase 1**: T002 parallel with T001 (different files; T002 needs no package import until T004)
- **Phase 2**: T003 parallel with T004/T005 if T002 done (T004 needs `onboarding_overlay` from T001)
- **Phase 3**: T008, T009, T010 can run in parallel after T006–T007
- **Phase 5**: T018, T019, T020 parallel

---

## Parallel Example: User Story 1 (after T006–T007)

```bash
# Focus wrappers — different widget regions, same file (sequential edits recommended):
Task T008: Wrap ProfileRefreshButton in lib/features/main_layout/main_layout_screen.dart
Task T009: Wrap bell IconButton in lib/features/main_layout/main_layout_screen.dart
Task T010: Stack bottom nav Focus row in lib/features/main_layout/main_layout_screen.dart
```

---

## Implementation Strategy

### MVP First (User Story 1 Only)

1. Complete Phase 1: Setup (T001–T002)
2. Complete Phase 2: Foundational (T003–T005)
3. Complete Phase 3: User Story 1 (T006–T014)
4. **STOP and VALIDATE**: quickstart Scenario A
5. Demo/deploy if ready

### Incremental Delivery

1. Setup + Foundational → step factory + persistence ready
2. Add US1 → four-step walkthrough + persist on complete → **MVP**
3. Add US2 validation → confirm no repeat overlay
4. Polish → analyze + edge cases

### Suggested MVP Scope

**User Story 1 only** (T001–T014): delivers full first-time walkthrough and persistence. US2 (T015–T016) is largely enforced by the same guard in T012/T015.

---

## Notes

- No automated widget tests in v1 — follow `specs/001-first-time-onboarding/quickstart.md`
- Do not export `onboarding_overlay` from `lib/core_exp.dart` unless other features need it
- Mid-onboarding app kill: completion NOT saved until step 4 — acceptable per spec edge case
- Guest users still see onboarding (educational); no login gate required

---

## Task Summary

| Metric | Count |
|--------|-------|
| **Total tasks** | 20 |
| **Phase 1 (Setup)** | 2 |
| **Phase 2 (Foundational)** | 3 |
| **User Story 1 (P1)** | 9 |
| **User Story 2 (P2)** | 2 |
| **Polish** | 4 |
| **Parallelizable [P]** | 8 |

**Format validation**: All tasks use `- [ ]`, Task ID (T001–T020), story labels on US phases, and explicit file paths.
