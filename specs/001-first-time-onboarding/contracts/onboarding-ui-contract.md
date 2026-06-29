# UI Contract: Main Layout First-Time Onboarding

## Scope

Applies to `MainLayoutScreen` when `mainLayoutOnboardingCompleted == false`.

## Package API surface

```yaml
dependency: onboarding_overlay ^3.2.3
primary_types:
  - Onboarding
  - OnboardingState
  - OnboardingStep
  - ArrowPosition
  - OnboardingStepRenderInfo  # if stepBuilder used
```

## Widget contract

### Wrapper

```text
Theme
└── Onboarding(key, steps, onChanged, autoSizeTexts: true, child: ...)
    └── Scaffold (existing MainLayoutScreen)
```

### Focus attachment

| Step | Widget path | Wrapper |
|------|-------------|---------|
| 1 | `appBar.actions[0]` ProfileRefreshButton | `Focus(focusNode: _focusProfileRefresh, child: ProfileRefreshButton())` |
| 2 | Bell IconButton | `Focus(focusNode: _focusNotificationBell, child: IconButton(...))` |
| 3 | Bottom nav tab 2 | `Focus` in overlay `Row` index 2 above `ConvexAppBar` |
| 4 | Bottom nav tab 3 | `Focus` in overlay `Row` index 3 above `ConvexAppBar` |

### Bottom nav overlay row (contract)

```text
bottomNavigationBar: Stack(
  alignment: Alignment.bottomCenter,
  children: [
    ConvexAppBar(...),  // unchanged behavior
    IgnorePointer(
      child: Row(
        children: [
          Expanded(child: Focus(focusNode: tab0, child: SizedBox(height: 50))),
          Expanded(child: Focus(focusNode: tab1, child: SizedBox(height: 50))),
          Expanded(child: Focus(focusNode: tab2, child: SizedBox(height: 50))),
          Expanded(child: Focus(focusNode: tab3, child: SizedBox(height: 50))),
        ],
      ),
    ),
  ],
)
```

`IgnorePointer` prevents overlay row from stealing taps outside onboarding; during onboarding, package handles hit testing.

## Step content contract

| Step ID | bodyText (exact) |
|---------|------------------|
| `profile_refresh` | ငွေသွင်းပြီး ငွေမရောက်ခဲ့ပါကနှိပ်ရန် |
| `notification_bell` | ကြေငြာချက်၊ ထွက်ဂဏန်းများကြည့်ရန် |
| `tab_summary` | 2D၊ 3D ထိုးပြီးတိုင်း ထိုးစာရျားပြန်ကြည့်ရန် |
| `tab_settings` | လျှို့ဝှက်နံပါတ်ပြောင်းရန်၊ Viber၊ Telegram များဆက်သွယ်ရန် |

## Trigger contract

```text
WHEN MainLayoutScreen mounts
AND mainLayoutOnboardingCompleted == false
AND notification permission onCompleted fired
AND mounted == true
THEN
  setState(_selectedIndex = 0) if needed
  postFrameCallback → Onboarding.of(context)?.show()
```

## Completion contract

```text
WHEN onChanged(index) where index == 3 (last step, 0-based)
OR user dismisses final step
THEN
  OnboardingRepository.markCompleted()
```

## Visual contract

| Property | Value |
|----------|-------|
| `overlayColor` | `primaryColor` @ 0.85 opacity |
| `hasLabelBox` | `true` |
| `hasArrow` | `true` |
| `arrowPosition` | `ArrowPosition.autoVertical` |
| `labelBoxDecoration` | white card, `defaultRadius`, padding 16 |
| `shape` (steps 1–2) | `CircleBorder()` or default |
| `showPulseAnimation` | `true` on steps 1–2 (optional, recommended) |

## Non-goals (v1)

- No skip button (tap overlay to advance per package default).
- No replay from settings.
- No onboarding on wallet/game routes.

## Files to create/modify (implementation reference)

| File | Action |
|------|--------|
| `pubspec.yaml` | Add `onboarding_overlay` |
| `lib/core/services/sp_services.dart` | Add completion key constant + helpers (or new repository) |
| `lib/features/main_layout/main_layout_onboarding.dart` | Step list factory |
| `lib/features/main_layout/main_layout_screen.dart` | Integrate `Onboarding`, `Focus`, trigger, bottom nav stack |
