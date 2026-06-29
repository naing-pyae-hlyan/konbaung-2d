# Research: First Time Onboarding

## 1. Package selection — `onboarding_overlay`

**Decision**: Use `onboarding_overlay: ^3.2.3` from pub.dev.

**Rationale**:
- Provides `Onboarding` widget wrapping child tree, `List<OnboardingStep>`, and `FocusNode`-based hole highlighting.
- Supports `hasLabelBox`, `hasArrow`, `ArrowPosition.autoVertical` for pointing at app bar / bottom nav targets.
- `Onboarding.of(context)?.show()` fits post-frame trigger after permission dialogs.
- `onChanged` callback can persist completion on final index.
- `OverlayController.isVisible` available for guarding duplicate triggers.

**Alternatives considered**:
- `showcaseview` — simpler API but less control over overlay behavior and hole tap forwarding.
- Custom `OverlayEntry` — more code, duplicates package features.
- `tutorial_coach_mark` — less maintained; onboarding_overlay already specified by stakeholder.

## 2. Widget tree placement

**Decision**: Wrap `MainLayoutScreen` scaffold body + chrome inside `Onboarding` at the top of `build()`, as direct child of existing `Theme` widget.

**Rationale**: Package requires `Onboarding` below `MaterialApp` (satisfied — `MainLayoutScreen` is pushed under `MaterialApp`). Keeps onboarding scoped to main shell without affecting login/splash routes.

**Alternatives considered**:
- Wrap at `MaterialApp` level — would affect all routes; rejected.
- Separate overlay route — harder to align holes with live widgets; rejected.

## 3. Focus targets for `ConvexAppBar` tabs

**Decision**: Stack a transparent `Row` of four `Expanded` + `Focus` + `SizedBox(height: 50)` widgets on top of `ConvexAppBar`, each bound to `_tabFocusNodes[0..3]`. Steps 3 and 4 use nodes at indices 2 and 3.

**Rationale**: `ConvexAppBar` does not expose per-`TabItem` builders for `Focus` attachment. Aligned overlay row matches tab widths (`screenWidth / 4`) and lets `onboarding_overlay` compute hole geometry.

**Alternatives considered**:
- `fullscreen: true` steps without focus — poor UX, no precise highlight; rejected.
- Replace `ConvexAppBar` with custom `BottomNavigationBar` — unnecessary refactor; rejected.
- Navigate to tab before highlight — wrong for steps 1–2; only needed if hole misaligned; overlay row preferred.

## 4. `ProfileRefreshButton` visibility

**Decision**: Force `_selectedIndex = 0` before calling `onboarding.show()`; steps 1–2 only valid on non-summary tabs where refresh button is visible (`_selectedIndex != 2`).

**Rationale**: `main_layout_screen.dart` hides `ProfileRefreshButton` when `_selectedIndex == 2`.

## 5. First-time persistence

**Decision**: Add `SpServices` key `MAIN_LAYOUT_ONBOARDING_COMPLETED` (`bool`), default `false`. Set `true` in `Onboarding.onChanged` when `index == 3` (last step, 0-based) or when overlay hides after final step.

**Rationale**: Matches existing `SpServices.getBool` / `setBool` patterns (`PHONE`, `FCM_TOKEN`, etc.).

**Alternatives considered**:
- Per-user server flag — out of scope, requires API; rejected for v1.
- `getInt` step checkpoint — unnecessary; restart on incomplete is acceptable per spec edge case.

## 6. Trigger timing vs notification permission

**Decision**: Chain onboarding start inside `_requestNotificationPermission` → `onCompleted` callback (after allow/decline), before or after `_checkNotificationPermission`, using `doAfterBuild` + `WidgetsBinding.instance.addPostFrameCallback` to call `Onboarding.of(context)?.show()`.

**Rationale**: Avoids onboarding overlay competing with `MyAlertDialog` permission modal on cold start.

## 7. Step copy and styling

**Decision**: Burmese `bodyText` from spec; `titleText` optional short labels ("အဆင့် ၁" … or feature-specific titles). Use `hasLabelBox: true`, `primaryColor` overlay at ~0.85 opacity, `ArrowPosition.autoVertical`, `fontFamily: Pyidaungsu` via `bodyTextStyle` / `titleTextStyle`.

**Rationale**: Consistent with app theme and readability on small screens; `autoSizeTexts: true` if long Burmese strings overflow.

## 8. `overlayBehavior` per step

**Decision**: Default `HitTestBehavior.opaque` for steps 1–4 (tap anywhere advances). Steps 3–4 do not auto-switch tabs on hole tap.

**Rationale**: Educational walkthrough, not interactive demo. User explores tabs after onboarding.

**Alternatives considered**:
- `deferToChild` on step 1 to let user try refresh — could confuse first-time flow; defer to v2 if requested.
