# Commission (`cor`) Specification & Multi-Phase Roadmap

This document records the commission and proxy-betting behavior for Konbaung 2D App on `v2-clone` and the remaining verification.

---

## Phase 1: User Betting Commission UI (Implemented)

### 1. Data Source
Upon login (`/login`), the backend returns `bet_limit`:
```json
{
  "two_d_commession": 10,
  "three_d_commession": 15,
  "two_d_compensation": 85,
  "three_d_compensation": 600
}
```
Parsed in `lib/features/auth/data/models/login_resp.dart` (`BetLimit`) and exposed on `AuthCubit` (`lib/features/auth/presentation/bloc/auth_cubit.dart`):
- `authCubit.cor2D` (`int`)
- `authCubit.cor3D` (`int`)

### 2. Calculation Logic
Implemented in `lib/features/gaming/utils/commission_utils.dart` (`CommissionUtils`):
- **Active Condition:** `cor > 0`
- **Commission Amount:**
  $$\text{commission} = \text{round}\left(\frac{\text{totalAmount}}{100} \times \text{cor}\right)$$
- **Net Payable (`ကျသင့်ငွေ`):**
  $$\text{netPayable} = \text{totalAmount} - \text{commission}$$

### 3. UI Presentation (`BetTotalItem`)
Updated in `lib/features/gaming/presentation/widgets/bet_total_item.dart` and wired into:
- `lib/features/gaming/presentation/screens/2d_game_screen.dart` (`is2D: true`)
- `lib/features/gaming/presentation/screens/3d_game_screen.dart` (`is2D: false`)
- `lib/features/gaming/presentation/screens/bet_game_screen.dart` (`is2D: widget.is2D`)

Behavior:
- When `cor <= 0`: Shows only `စုစုပေါင်း ဂဏန်း` and `စုစုပေါင်း ထိုးကြေး` (no extra rows).
- When `cor > 0`: Shows two additional rows underneath:
  1. **`ကော်မရှင် X %`** → formatted `commission`
  2. **`ကျသင့်ငွေ`** → formatted `totalAmount - commission`

### 4. Balance Validation & API Payload
Matches `Shwebo-2D-New` (`bet_confirm_page.dart` & `bet_service.dart`):
- **Balance Check:** `balance >= totalAmount` (uses raw `totalAmount`, unless `can0Bet` is enabled).
- **API Payload (`/2` and `/3`):** Sends `'total_amount': totalAmount` (raw `totalAmount`). Server computes and stores `commession` and net `charge`.

---

## Phase 2 — Admin proxy betting

- Settings limits the client picker to admins with `AuthCubit.isAdmin`. `ProxyBettingScreen` loads clients from `/agent-list` through `GameRepository.fetchAgents()`.
- The selected `BetAgent` provides the balance and commission for the 2D or 3D bet. The confirmation validates the client’s balance against the gross stake and includes the client ID in the `agent` field of the submission.
- Mock tests cover client selection, role gating, and request payloads. Verify 2D and 3D on an authorized test backend, including attribution and the active admin session.
- Per-client history remains a follow-up. The legacy reference is `../Shwebo-2D-New/lib/ui/pages/nav_me/bet_log_list_for_admin_page.dart`. Confirm the backend query contract before changing `GameRepository.placeGameLog`.

---

## Phase 3: Bet Log and Summary Details (Implemented)

Summary lists and details use commission amounts recorded by the log endpoints. Individual records use `total_bet_amount`, `commession`, and `total_amount`. Group totals use the corresponding morning and evening fields when provided.

- Show the recorded commission when it is greater than zero. Display the charged amount as `ကျသင့်ငွေ`.
- Calculate `အမြတ် / အရှုံး` as payout minus charged amount. Preserve the existing 2D, 3D, and reverse payout rules.
- For an older receipt without `total_amount`, use gross stake minus recorded commission. Historical records use their own commission values.
- Weekly 2D shows morning and evening sections, sorted newest to oldest within each. The combined totals follow both sections.
- Runtime requests use `/api/log-2` and `/api/log-3`. Weekly 2D supplies `status=weekly`. Fixtures are under `test/gaming/fixtures/`.
