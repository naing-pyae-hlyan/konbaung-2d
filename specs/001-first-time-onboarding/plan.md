# Implementation Plan: First Time Onboarding

**Branch**: `001-first-time-onboarding` | **Date**: 2026-06-29 | **Spec**: [spec.md](./spec.md)

**Input**: Feature specification from `/specs/001-first-time-onboarding/spec.md`

## Summary

Add a one-time guided overlay on `MainLayoutScreen` using [`onboarding_overlay`](https://pub.dev/packages/onboarding_overlay) (^3.2.3). Four steps highlight: (1) `ProfileRefreshButton`, (2) bell notification icon, (3) **စာရင်းချုပ်** bottom tab, (4) **ကျွန်ုပ်** bottom tab — with Burmese instructional copy. Completion is stored in `SharedPreferences` via `SpServices` so repeat users never see it again.

## Technical Context

**Language/Version**: Dart 3.10+ / Flutter (SDK ^3.10.4)

**Primary Dependencies**: `onboarding_overlay ^3.2.3`, `flutter_bloc`, `convex_bottom_bar`, existing `SpServices` (`shared_preferences`)

**Storage**: `SharedPreferences` boolean `main_layout_onboarding_completed`

**Testing**: Manual quickstart scenarios (no automated widget tests in v1)

**Target Platform**: Android, iOS (primary); web supported if `MainLayoutScreen` runs on web

**Project Type**: Flutter mobile app (`lib/features/...` feature modules)

**Performance Goals**: Overlay show within 1 frame after permission flow; no jank on tab highlights

**Constraints**: Must not block notification permission dialog; `ProfileRefreshButton` only visible when `_selectedIndex != 2`

**Scale/Scope**: 4 steps, 1 screen, ~3–4 files touched

## Constitution Check

*GATE: Must pass before Phase 0 research. Re-check after Phase 1 design.*

| Gate | Status | Notes |
|------|--------|-------|
| Simplicity | PASS | Single package, no new global state manager |
| Reuse existing patterns | PASS | `SpServices`, `doAfterBuild`, `FocusNode` lifecycle |
| Scope control | PASS | Only `MainLayoutScreen` shell |
| Test-first mandate | N/A | Constitution template not ratified; manual quickstart defined |

**Post-design re-check**: PASS — no constitution violations.

## Project Structure

### Documentation (this feature)

```text
specs/001-first-time-onboarding/
├── plan.md              # This file
├── spec.md
├── research.md
├── data-model.md
├── quickstart.md
├── contracts/
│   └── onboarding-ui-contract.md
└── tasks.md             # Phase 2 — /speckit-tasks (not yet generated)
```

### Source Code (repository root)

```text
lib/
├── core/
│   └── services/
│       └── sp_services.dart                    # + onboarding completion key
└── features/
    └── main_layout/
        ├── main_layout_screen.dart             # Onboarding wrapper, Focus, trigger
        └── main_layout_onboarding.dart         # NEW: steps factory + constants
pubspec.yaml                                      # + onboarding_overlay
```

**Structure Decision**: Keep onboarding logic colocated under `main_layout` feature; step definitions in a dedicated `main_layout_onboarding.dart` to avoid bloating the screen file.

## Complexity Tracking

> No violations requiring justification.

| Violation | Why Needed | Simpler Alternative Rejected Because |
|-----------|------------|-------------------------------------|
| — | — | — |

---

## Phase 0: Research (complete)

See [research.md](./research.md). All `NEEDS CLARIFICATION` items resolved:

- Package: `onboarding_overlay ^3.2.3`
- Bottom nav focus: transparent `Focus` row stacked on `ConvexAppBar`
- Persistence: `SpServices` bool flag
- Trigger: after notification permission `onCompleted`
- Tab index 0 required before `show()` for step 1

## Phase 1: Design (complete)

### Data model

See [data-model.md](./data-model.md).

### Contracts

See [contracts/onboarding-ui-contract.md](./contracts/onboarding-ui-contract.md).

### Implementation outline

1. **Dependency**: `flutter pub add onboarding_overlay`
2. **`sp_services.dart`**: Add `MAIN_LAYOUT_ONBOARDING_COMPLETED` constant; optional thin `OnboardingRepository` class.
3. **`main_layout_onboarding.dart`**: Export `List<OnboardingStep> buildMainLayoutOnboardingSteps({required List<FocusNode> nodes, required BuildContext context})`.
4. **`main_layout_screen.dart`**:
   - Add `GlobalKey<OnboardingState>` or use `Onboarding.of`
   - Create 4 `FocusNode`s in `initState`, dispose in `dispose`
   - Wrap scaffold in `Onboarding(steps: ..., onChanged: _onOnboardingChanged, child: ...)`
   - Wrap `ProfileRefreshButton` and bell `IconButton` with `Focus`
   - Stack bottom nav focus row (see contract)
   - `_maybeStartOnboarding()`: check flag → ensure index 0 → post-frame `show()`
   - Hook into permission `onCompleted` callback chain
5. **Styling**: Pyidaungsu font, `primaryColor` overlay, label box with arrow

### Agent context

Updated via `update-agent-context.sh` to reference this plan.

---

## Phase 2: Tasks (next command)

Run `/speckit-tasks` to generate `tasks.md` with ordered implementation items.

## Risks & mitigations

| Risk | Mitigation |
|------|------------|
| ConvexAppBar hole misalignment | Use `ArrowPosition.autoVertical`; tune `labelBoxMargin`; test on small phones |
| Permission dialog overlap | Start onboarding only in `onCompleted` |
| Refresh hidden on summary tab | Reset `_selectedIndex` to 0 before `show()` |
| Mid-flow app kill | Only persist on step 4 complete |

## Open questions for user (optional)

None blocking. Optional future enhancements:

- "Skip tutorial" button on step 1
- Replay tutorial from Settings
- Show only when `alreadyLogin == true`
