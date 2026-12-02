# Konbaung 2D Material 3 handoff

Work in the standalone `konbaung2d` repository on `v2-clone`. Start with the [project UI guidelines](../../AGENTS.md) and [commission rules](commission-and-roadmap.md).

## Finished

- **App shell and Home.** Material 3 theme, native bottom navigation, shared AppBar, account and balance, announcements, results entry, and 2D/3D actions.
- **Wallet.** Main tab, top-up amount and account selection, transfer confirmation, withdrawal account list and request, and transaction history with details. The top-up minimum is 5,000 kyat.
- **Summary.** Main tab, daily 2D, 3D, and weekly lists and details. Within each weekly period, morning appears first and evening second. Dates run newest to oldest within each section. One combined summary follows both sections.
- **Summary commission.** Display the commission recorded by the API when positive. Display the charged amount as `ကျသင့်ငွေ` and calculate profit or loss as payout minus charge. The detail badges are `ပေါက်သီး (P)` for 2D, `ဒဲ့ (P)` for 3D, and `တွတ် (R)`. The log repository uses the live endpoints. Sample payloads live under `test/gaming/fixtures/`.
- **Settings.** Account card and edit entry, balance, security and help actions, version check, logout confirmation, and admin client selection and bet submission wiring.
- **Settings destinations.** Account details use the shared balance display and a separate name form. The photo chooser has Burmese camera and gallery actions. Password change uses one form card. Help groups available contact methods into tappable rows.
- **Shared dialogs.** Wallet account forms, bank selection, transaction details, and shared forms and notices use a centered Material 3 modal. The active screen stays visible around it and long content scrolls.
- **Authentication and Help.** Login, Register, and Forgot Password share the Material 3 form page, inputs, and loading action. Login retains both account links. Register and Forgot Password label the first action as requesting an OTP. Help groups the available contact methods and has an empty state. The splash screen accommodates large system text.
- **Notifications.** The shared AppBar opens a Material 3 list with readable messages, timestamps, and a retry action when loading fails.
- **Results history.** Signed-in users open separate 2D and 3D result pages by tapping the matching Home cards. The 2D list shows morning and evening results for each date. The 3D list shows the draw date and winning number. The existing result endpoint supplies both.
- **2D and 3D bet entry.** Both screens share the Material 3 list, balance AppBar, totals, and footer actions. Single numbers show their actual stakes. Groups start collapsed. Expanded groups with more than two numbers use two columns where width and text size allow. The single-column details align with the shared heading. Entry and confirmation display 2D wildcard groups as `8ထိပ်` for `8*` and `8နောက်` for `*8`. The original group name still drives edits and removal.
- **2D and 3D Quick Select.** Both screens share the Material 3 selection cards, amount field, and submit action. Each keeps its own options, validation, and selection output.
- **2D and 3D keyboards.** Both use the shared Material 3 sheet with live bet count and gross stake, 48 dp keys, and labeled Quick Select and ခွေ shortcuts. The 2D keyboard also shows filled numbers and Copy/Paste. The 3D keyboard follows the owner’s reference.
- **Bet confirmation.** The compact receipt uses the shared table layout and Material 3 card shape. Rows build as the user scrolls. A single totals section shows gross stake, commission, and net payable when applicable. The balance check and submission continue to use gross stake.
- **Ranking.** The 2D and 3D winner lists use the shared app bar and cards. Ranks follow API order. First place has a primary-color card, second and third share a card, and the remaining ranks have a grouped list. Amounts use a kyat label. Home opens Ranking via a temporary entry below the 3D action and uses the existing login gate for guests.
- **Lottery landing.** The shared page bar and balance display accompany an empty-state card. Home has a temporary entry that uses the existing login gate. The landing page currently displays the empty state in all builds.

## Next UI work

Remove the temporary Home Ranking and Lottery entries after the UI review. The existing 2D and 3D results history pages are complete.

## Verification and follow-ups

- Lottery widget tests cover the Home route, the guest login gate, the empty state at 280 dp and 300% text, and balance visibility.
- Ranking widget tests use local winner data for the guest gate, 2D and 3D switching at 280 dp and 300% text, and the error and empty states.
- Auth widget tests check Login, both form routes, keyboard insets, loading feedback, and the Help empty state at 280 dp and 300% text. Live login, registration, password recovery, and OTP submission still require device or backend verification.
- Settings widget tests cover the three destinations at 280 dp with 300% text scaling, photo chooser entry, unchanged-name and empty-password validation, and contact row size. Native image picking, profile updates, and launches into external contact apps still require device or backend verification.
- `flutter analyze --no-pub` passed. The full test run had 70 passes and one existing Viber URI failure in [contact_link_utils_test.dart](../../test/core/contact_link_utils_test.dart). The test expects three URIs while the implementation returns one HTTPS URI.
- Betting widget tests cover table alignment at 320 dp, lazy confirmation rows, 3D reverse stake edits, and both keyboards at 280 dp with 300% text scaling.
- Home widget tests cover guest result cards, both signed-in history routes, and the 2D and 3D results at 280 dp with 300% text scaling.
- Notification widget tests cover loading, dates, long text, empty results, and retry at 280 dp with 300% text scaling.
- Summary widget coverage exercises the three log routes, weekly section order, commission amounts, and result badges at 280 dp with 300% text scaling. The repository test uses a fake Dio client to verify the two endpoint paths and the weekly query.
- Admin client selection and request payloads have mock coverage. Test both 2D and 3D on an authorized test backend before release. Confirm the client’s balance and commission, attribution, and that the admin session stays active.
- For release setup and backend configuration, see the [branding checklist](setup-and-branding.md).
