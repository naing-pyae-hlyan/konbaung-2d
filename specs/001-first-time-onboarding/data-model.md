# Data Model: First Time Onboarding

## Persistence

### OnboardingCompletionRecord

| Field | Type | Storage | Default | Description |
|-------|------|---------|---------|-------------|
| `mainLayoutOnboardingCompleted` | `bool` | `SharedPreferences` via `SpServices` | `false` | `true` after user finishes step 4 |

**Key constant**: `MAIN_LAYOUT_ONBOARDING_COMPLETED` (add to `sp_services.dart` or dedicated `onboarding_constants.dart`).

**Operations**:
- `OnboardingRepository.isCompleted()` → `SpServices.getBool(MAIN_LAYOUT_ONBOARDING_COMPLETED)`
- `OnboardingRepository.markCompleted()` → `SpServices.setBool(MAIN_LAYOUT_ONBOARDING_COMPLETED, true)`

No server sync in v1.

---

## In-memory state (`MainLayoutScreen`)

### OnboardingFocusRegistry

| Index | FocusNode | UI target | Step |
|-------|-----------|-----------|------|
| 0 | `_focusProfileRefresh` | `ProfileRefreshButton` | 1 |
| 1 | `_focusNotificationBell` | App bar bell `IconButton` | 2 |
| 2 | `_focusTabSummary` | Bottom nav tab index 2 (စာရင်းချုပ်) | 3 |
| 3 | `_focusTabSettings` | Bottom nav tab index 3 (ကျွန်ုပ်) | 4 |

**Lifecycle**: Created in `initState`, disposed in `dispose`.

### OnboardingControllerState (from package)

| Property | Source | Usage |
|----------|--------|-------|
| `currentIndex` | `OnboardingState.controller` | Debug / optional analytics |
| `isVisible` | `OnboardingState.controller` | Guard duplicate `show()` calls |

---

## OnboardingStep definitions (logical model)

| Step | focusNode | titleText (suggested) | bodyText (required) |
|------|-----------|----------------------|---------------------|
| 1 | `_focusProfileRefresh` | လက်ကျန်ငွေ ပြန်စစ် | ငွေသွင်းပြီး ငွေမရောက်ခဲ့ပါကနှိပ်ရန် |
| 2 | `_focusNotificationBell` | အသိပေးချက်များ | ကြေငြာချက်၊ ထွက်ဂဏန်းများကြည့်ရန် |
| 3 | `_focusTabSummary` | စာရင်းချုပ် | 2D၊ 3D ထိုးပြီးတိုင်း ထိုးစာရျားပြန်ကြည့်ရန် |
| 4 | `_focusTabSettings` | ကျွန်ုပ် | လျှို့ဝှက်နံပါတ်ပြောင်းရန်၊ Viber၊ Telegram များဆက်သွယ်ရန် |

---

## State transitions

```text
[App install / prefs cleared]
        │
        ▼
mainLayoutOnboardingCompleted = false
        │
        ▼
User opens MainLayoutScreen
        │
        ├── notification permission flow completes
        │
        ▼
Onboarding.show() ──► Step 0..3 (user taps through)
        │
        ▼
onChanged(index == 3) or final dismiss
        │
        ▼
markCompleted() ──► mainLayoutOnboardingCompleted = true
        │
        ▼
[Subsequent visits] ──► no overlay
```

---

## Validation rules

- Do not call `show()` if `isCompleted == true`.
- Do not call `show()` if `Onboarding.controller.isVisible == true`.
- `_selectedIndex` must be `0` before `show()` for steps 1–2 alignment.
- All four `FocusNode`s must have `debugLabel` for debugging.
