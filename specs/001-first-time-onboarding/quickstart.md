# Quickstart: First Time Onboarding

## Prerequisites

- Flutter SDK ^3.10.4
- Device/emulator with clean app data (or cleared `SharedPreferences`)
- Logged-in or guest user able to reach `MainLayoutScreen`

## Setup

```bash
cd /path/to/shwebo2d_v2
flutter pub add onboarding_overlay
flutter pub get
```

See [contracts/onboarding-ui-contract.md](./contracts/onboarding-ui-contract.md) and [data-model.md](./data-model.md) for integration details.

## Reset onboarding (testing)

After implementation, clear the completion flag:

```dart
// Debug only — or uninstall/reinstall app
await SpServices.setBool('main_layout_onboarding_completed', false);
```

Or use `flutter run` on a fresh install.

## Validation scenarios

### Scenario A — First-time four-step flow

1. Launch app → login or splash → `MainLayoutScreen`.
2. Complete or decline notification permission dialog.
3. **Expected**: Overlay step 1 highlights refresh button (top-right arrow icon) with text *ငွေသွင်းပြီး ငွေမရောက်ခဲ့ပါကနှိပ်ရန်*.
4. Tap overlay → step 2 highlights bell icon with *ကြေငြာချက်၊ ထွက်ဂဏန်းများကြည့်ရန်*.
5. Tap → step 3 highlights **စာရင်းချုပ်** bottom tab with bet history text.
6. Tap → step 4 highlights **ကျွန်ုပ်** tab with password/contact text.
7. Tap → overlay closes.
8. Kill app, reopen → **Expected**: no overlay.

### Scenario B — Returning user

1. Complete Scenario A once.
2. Navigate away and return to `MainLayoutScreen`.
3. **Expected**: no overlay at any tab index.

### Scenario C — Profile button hidden edge case

1. Reset onboarding flag.
2. Manually switch to **စာရင်းချုပ်** tab before onboarding triggers (if possible in test build).
3. **Expected**: implementation resets to home tab (`index 0`) before `show()` so step 1 target is visible.

### Scenario D — Focus cleanup

1. Complete onboarding.
2. Navigate login → main layout repeatedly.
3. **Expected**: no `FocusNode` leak warnings in debug console; `flutter analyze` clean.

## Run

```bash
flutter run
```

## Success checklist

- [ ] All four steps appear in order with correct Burmese copy
- [ ] Completion persisted in `SharedPreferences`
- [ ] No overlay on second launch
- [ ] Notification dialog does not overlap onboarding
- [ ] Bottom nav tabs still tappable after onboarding ends

## Next step

Generate implementation tasks:

```text
/speckit-tasks
```

Branch: `001-first-time-onboarding`
