# AGENT.md — Konbaung 2D App (`v2-clone`)

This document is the primary architectural and operational guide for AI agents and developers working on the **`v2-clone`** branch (**Konbaung 2D App**).

---

## 1. App Identity & Branch Context

| Property | Value | Source of Truth |
|---|---|---|
| **Branch** | `v2-clone` (branched from `dev` @ `2.0.2+26`) | Git |
| **App Display Name** | `Konbaung 2D App` | `lib/core/constants/data_const.dart`, `android/app/src/main/AndroidManifest.xml`, `web/index.html`, `web/manifest.json` |
| **Android Package / Namespace** | `com.konbaung.app2d` | `android/app/build.gradle.kts`, `MainActivity.kt` |
| **App Version** | `1.0.0+1` | `pubspec.yaml` |
| **Internal Dart Package Name** | `shwebo2d_v2` *(keep unchanged)* | `pubspec.yaml` (`import 'package:shwebo2d_v2/...'` used across codebase) |
| **Reference Legacy Project** | `../Shwebo-2D-New/` (`ethical_twod`) | Used as the functional reference for commission and admin proxy betting |

> **Important Rule:** Do **not** rename `name: shwebo2d_v2` in `pubspec.yaml` unless explicitly requested, as all internal Dart imports use `package:shwebo2d_v2/...`. Only platform-facing identifiers (`applicationId`, `namespace`, `AndroidManifest`, Play Store link, web metadata) use `com.konbaung.app2d` / `Konbaung 2D App`.

---

## 2. Project Architecture

- **Framework:** Flutter (`sdk: ^3.10.4`) with `flutter_bloc` (`Cubit`) + `dio` (`DioClient`).
- **Entry & Bootstrap:**
  - `lib/main.dart` → `lib/app/app_providers.dart` (`globalProviders`) → `lib/app/app.dart` (`MainApp`) → `lib/app/app_bootstrap.dart` (defers Firebase/FCM init until after native splash paints).
- **Feature Modules (`lib/features/`):**
  - `auth/` — Login, Register/OTP, Forgot Password, Profile (`AuthCubit` holds `loginData` & `profileData`, including `cor2D`, `cor3D`, `za2D`, `za3D`, `can0Bet`).
  - `gaming/` — 2D/3D betting screens, custom keyboards, quick-select (Lotaya), AI copy-paste parser, commission calculation (`CommissionUtils`), and bet logs (`GameLogScreen2D`, `GameLogScreen3D`).
  - `wallet/` — Top-up, withdrawal, payment methods, transaction history.
  - `ranking/` & `information/` — Winner podium/ranking, lucky results, announcements, contact links, notifications.
  - `main_layout/` — Bottom navigation shell (`Home`, `Wallet`, `Summary`, `Account`).

---

## 3. Commission (`cor`) Domain Rules

### Phase 1 (Current — User Betting Commission)
1. **Source of Commission Rate (`cor`):**
   - Login API (`bet_limit`) returns `two_d_commession` and `three_d_commession`.
   - Exposed on `AuthCubit` (`lib/features/auth/presentation/bloc/auth_cubit.dart`) as:
     - `int get cor2D => loginData?.betLimits?.commession2D ?? 0;`
     - `int get cor3D => loginData?.betLimits?.commession3D ?? 0;`
2. **Calculation Formula (`lib/features/gaming/utils/commission_utils.dart`):**
   - Active only when `cor > 0`. If `cor <= 0`, commission UI rows are hidden (`hasCommission == false`).
   - `commission = (totalAmount / 100 * cor).round()`
   - `netPayable = totalAmount - commission` (`ကျသင့်ငွေ`)
3. **Where Shown in UI (`lib/features/gaming/presentation/widgets/bet_total_item.dart`):**
   - `GameScreen2D` (`is2D: true`)
   - `GameScreen3D` (`is2D: false`)
   - `BetGameScreen` (`is2D: widget.is2D`)
   - Displays both **`ကော်မရှင် X %`** and **`ကျသင့်ငွေ`** below `စုစုပေါင်း ထိုးကြေး` when `cor > 0`.
4. **Balance Check & API Contract (Critical — Keep Original Behavior):**
   - Balance check in `BetGameScreen` (`balance >= totalAmt`) compares against the **raw `totalAmount`** (before commission), matching `Shwebo-2D-New`.
   - Bet submission (`GameRepository.place2DBet` / `place3DBet`) sends `'total_amount': totalAmount` as the **raw `totalAmount`**. The backend deducts commission server-side and records `commession` / `charge`.

### Proxy Betting and Historical Commission
- **Phase 2 — Admin proxy betting.** The Settings picker and submission are implemented. Authorized backend verification for both game types is pending. Per-client history is a separate follow-up.
- **Phase 3 — Summary history.** Use the archived `commession` and charged amount from the log response. Calculate profit or loss from the charge. See the [commission roadmap](docs/v2-clone/commission-and-roadmap.md).

---

## 4. Coding & Git Conventions for Agents

1. **Respect Git Safety:** Do not auto-commit or push to `origin` unless the user explicitly asks to commit or push.
2. **Commit Message Format:** A **single line, English only** (never Myanmar text in commits):
   ```
   <pubspec version> => <TAG>: <short English sentence>.
   ```
   - Allowed tags: `NEW:`, `UPDATE:`, `BUGFIX:`.
   - Example: `2.0.2+25 => UPDATE: RankingView invalid sorting issue is fixed.`
   - **Also update `changelog.txt`:** add entries at the top (below the Flutter/Dart header), grouped by date in the existing format:
     ```
     DD/MM/YYYY (<pubspec version>)
     1. NEW: ...
     2. UPDATE: ...
     ```
3. **Assets Rule:** Flutter does **not** recursively bundle subdirectories. Any new asset subfolder under `assets/` must be explicitly listed in `pubspec.yaml`.
4. **Myanmar typography.** Keep the legacy defaults in `normalText` and `headerText`. In migrated screens, use Pyidaungsu and pass `textScaler: null` with `maxLine: null` so text follows the system setting and can wrap.
5. **Companion Docs:**
   - Clone setup & external credentials checklist: `docs/v2-clone/setup-and-branding.md`
   - [Commission rules and roadmap](docs/v2-clone/commission-and-roadmap.md)
   - [Material 3 UI migration handoff](docs/v2-clone/ui-migration-handoff.md)
