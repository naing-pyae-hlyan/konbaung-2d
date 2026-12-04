# Konbaung 2D App

See [AGENT.md](./AGENT.md) for clone configuration (`com.konbaung.app2d`, version `1.0.0+1`, Dart package `shwebo2d_v2`), commission rules, the roadmap, and Git conventions.

See the [Material 3 handoff](docs/v2-clone/ui-migration-handoff.md) for completed work, verification, and suggested next screens.

## Architecture

- `lib/main.dart` installs the repositories and Cubits from `lib/app/app_providers.dart`. `MainApp` configures the theme and starts at `SplashScreen`. `AppBootstrap` handles deferred startup services.
- `lib/features/` groups auth, gaming, wallet, information, ranking, lottery, and the main layout. Data-backed features keep models and repositories under `data/` and Cubits, states, screens, and widgets under `presentation/`.
- `lib/core/` holds the shared Dio client, services, constants, themes, extensions, and utilities. Screens consume existing Cubits through `flutter_bloc`. Keep refresh timing, state filters, and repository calls intact during visual changes.
- `lib/features/main_layout/` owns Home, Wallet, Summary, and Settings. The shell owns the selected tab. Page navigation uses the Navigator helpers and `CustomPageRoute` in `lib/core/extensions/context_ext.dart`.

## Shared UI

- Look in `lib/features/widgets/` for `MyCard`, `Clickable`, `MyAppBar`, action buttons, text helpers, inputs, image helpers, the announcement marquee, ad slider, and `dialogs/`.
- Home and Settings share `AccountInfo` in `lib/features/auth/presentation/widgets/`. `AccountInfo` and Wallet’s `BankCard` use `BalanceInfo` in `lib/features/widgets/balance_info.dart`. Home’s live result panel is `Result23d` in `lib/features/gaming/presentation/widgets/`.
- The shared native `AppBottomNavBar` lives in `lib/core/theme/bottom_navbar_style.dart`. Preserve destination order and labels.

## Material 3 and Myanmar UX

- For every Flutter UI update, match the migrated Home, Wallet, Summary, and Settings screens. Reuse existing widgets and text helpers, `AppTheme.mainTab`, `AppFontSize`, `appPageBar`, `appPagePadding`, `defaultPadding`, and the shared spacing constants. Keep colors, typography, card margins, corner radii, padding, and gaps consistent. Add a missing reusable style to its shared source and check narrow layouts at large system text sizes.

- `AppTheme.mainTab` builds on `AppTheme.light` in `lib/core/theme/app_theme.dart`. Use primary `#80391E` with white text for main actions, warm off-white `#FAF7F5` for page backgrounds, and white cards with the theme’s subtle outline.
- Give actions a visible Myanmar label, a recognizable button shape, tap feedback, and a target of at least 48 × 48 logical pixels. Use quiet surfaces for balances, dates, and scores. Show a link affordance only when the user can follow it.
- Use the bundled Pyidaungsu font for Myanmar. Pass it explicitly to `normalText` and `headerText`, which default to Roboto. Keep the existing `TextScaler.noScaling` default for legacy screens. Home uses `textScaler: null` and `maxLine: null` so text follows the system setting and can wrap. Allow enough height for stacked glyphs on narrow phones.

## Migration checklist

- [x] Step 1 — Install the Material 3 theme and brand color scheme at `MaterialApp`. The main shell still supplies a local `ThemeData` to its tabs.
- [x] Step 2 — Replace the convex bar with `AppBottomNavBar` and remove `convex_bottom_bar` from the manifest and lockfile.
- [x] Step 3 — Migrate the Home layout, app bar, shared account and balance card, announcement, results history action, and stacked 2D and 3D actions to Material 3.
- [x] Share the AppBar presentation across tabs. Home requests its live-score refresh through the shared profile button callback.
- [x] Wallet tab — Migrate the balance card, transaction actions, history entry, and payment notice to Material 3.
- [x] Settings tab — Migrate account details, shared balance visibility, account actions, version feedback, and logout confirmation to Material 3. Admins can select a client for 2D or 3D betting.
- [ ] Admin proxy betting — After the UI updates, verify 2D and 3D on the test backend with an authorized admin and a test client. Check client selection, balance and commission, bet attribution, and that the admin session stays active. Widget and request-payload tests use mocks.
- [x] Summary tab — Reuse the shared balance card and Wallet history action styling for 2D, 3D, and weekly log entries.
- [x] Summary history — Migrate 2D, 3D, and weekly lists and details to Material 3. Show recorded commission and calculate net results from the charged amount. Separate weekly morning and evening sessions and localize result badges.
- [x] Wallet withdrawal — Migrate account selection and the withdrawal request form to Material 3 with shared balance and input widgets.
- [x] Wallet transaction history — Migrate transaction cards, empty and retry states, and details to Material 3.
- [x] Wallet top-up — Migrate the amount form, bank selector, and transfer confirmation to Material 3.
- [x] Wallet and shared dialogs — Use the centered `AppDialog` with a visible backdrop and scrollable body for account forms, bank selection, transaction details, notices, and help.
- [x] Settings destinations — Migrate account details, password change, and contact support.
- [x] Authentication — Use the shared Material 3 form layout for Login, Register, and Forgot Password. Keep the splash layout readable at large system text sizes.
- [x] Notifications — Migrate the message list and its loading, empty, and retry states.
- [x] Results history — Home opens separate Material 3 2D and 3D result pages from their matching result cards.
- [x] Ranking — Migrate the 2D and 3D winner lists to Material 3. The temporary Home entry was removed after review.
- [x] Lottery landing — Migrate the balance and empty state to Material 3. The temporary Home entry was removed after review.
