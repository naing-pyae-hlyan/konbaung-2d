# Konbaung 2D Material 3 handoff

Work in the standalone `konbaung2d` repository on `v2-clone`. Start with the [project UI guidelines](../../AGENTS.md) and [commission rules](commission-and-roadmap.md).

## Finished

- **App shell and Home.** Material 3 theme, native bottom navigation, shared AppBar, account and balance, announcements, results entry, and 2D/3D actions.
- **Wallet.** Main tab, top-up amount and account selection, transfer confirmation, withdrawal account list and request, and transaction history with details. The top-up minimum is 5,000 kyat.
- **Summary.** Main tab, daily 2D, 3D, and weekly lists and details. Within each weekly period, morning appears first and evening second. Dates run newest to oldest within each section. One combined summary follows both sections.
- **Summary commission.** Display the commission recorded by the API when positive. Display the charged amount as `ကျသင့်ငွေ` and calculate profit or loss as payout minus charge. The detail badges are `ပေါက်သီး (P)` for 2D, `ဒဲ့ (P)` for 3D, and `တွတ် (R)`. The log repository uses the live endpoints. Sample payloads live under `test/gaming/fixtures/`.
- **Settings.** Account card and edit entry, balance, security and help actions, version check, logout confirmation, and admin client selection and bet submission wiring.
- **Settings destinations.** Account details use the shared balance display and a separate name form. The photo chooser has Burmese camera and gallery actions. Password change uses one form card. Help groups available contact methods into tappable rows.
- **Notifications.** The shared AppBar opens a Material 3 list with readable messages, timestamps, and a retry action when loading fails.
- **Results history.** Signed-in users open separate 2D and 3D result pages by tapping the matching Home cards. The 2D list shows morning and evening results for each date. The 3D list shows the draw date and winning number. The existing result endpoint supplies both.
- **2D and 3D bet entry.** Both screens share the Material 3 list, balance AppBar, totals, and footer actions. Single numbers show their actual stakes. Groups start collapsed. Expanded numbers and stakes align with the shared column heading. Entry and confirmation display 2D wildcard groups as `8ထိပ်` for `8*` and `8နောက်` for `*8`. The original group name still drives edits and removal.
- **2D and 3D Quick Select.** Both screens share the Material 3 selection cards, amount field, and submit action. Each keeps its own options, validation, and selection output.
- **2D keyboard.** The Material 3 sheet shows live bet count and gross stake, 48 dp keys, and labeled shortcuts for Quick Select, ခွေ, filled numbers, and Copy/Paste. The owner approved the keyboard after testing it.
- **Bet confirmation.** The compact receipt uses the shared table layout and Material 3 card shape. Rows build as the user scrolls. A single totals section shows gross stake, commission, and net payable when applicable. The balance check and submission continue to use gross stake.

## Next UI work

1. Update the 3D keyboard after reviewing the owner’s reference. Cross-check the 3D-specific keys, reverse bets, and confirmation flow against the current behavior.
2. Finish Wallet’s add/edit withdrawal account dialog and the shared password and alert dialogs used by Wallet. Check their other callers before changing shared defaults.
3. Review the remaining login, registration, recovery, ranking, and lottery screens as separate flows.

Treat the order as a suggested starting point. For each screen, trace its current route, Cubit, and callbacks. Reuse `AppTheme.mainTab`, `appPageBar`, `appPagePadding`, `AppFontSize`, and the existing cards, text and input helpers. Keep shared actions at least 48 × 48 dp and allow Pyidaungsu text to wrap at large system font sizes.

## Verification and follow-ups

- Settings widget tests cover the three destinations at 280 dp with 300% text scaling, photo chooser entry, unchanged-name and empty-password validation, and contact row size. Native image picking, profile updates, and launches into external contact apps still require device or backend verification.
- `flutter analyze --no-pub` passed. The full test run had 68 passes and one existing Viber URI failure in [contact_link_utils_test.dart](../../test/core/contact_link_utils_test.dart). The test expects three URIs while the implementation returns one HTTPS URI.
- Betting widget tests cover table alignment at 320 dp, lazy confirmation rows, 3D reverse stake edits, and the 2D keyboard at 280 dp with 300% text scaling.
- Home widget tests cover guest result cards, both signed-in history routes, and the 2D and 3D results at 280 dp with 300% text scaling.
- Notification widget tests cover loading, dates, long text, empty results, and retry at 280 dp with 300% text scaling.
- Summary widget coverage exercises the three log routes, weekly section order, commission amounts, and result badges at 280 dp with 300% text scaling. The repository test uses a fake Dio client to verify the two endpoint paths and the weekly query.
- Admin client selection and request payloads have mock coverage. Test both 2D and 3D on an authorized test backend before release. Confirm the client’s balance and commission, attribution, and that the admin session stays active.
- For release setup and backend configuration, see the [branding checklist](setup-and-branding.md).
