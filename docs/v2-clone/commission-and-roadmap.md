# Commission (`cor`) Specification & Multi-Phase Roadmap

This document details how commission (`cor`) works in `Shwebo-2D-New` vs `Konbaung 2D App` (`v2-clone`), what is implemented in **Phase 1**, and what is planned for **Phase 2** and **Phase 3**.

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

## Phase 2: Admin / Agent On-Behalf Betting (Planned Next)

Reference implementation in `../Shwebo-2D-New/`:
- `lib/data/model/2d_agent_list_resp.dart` (`AgentData`: `agentId`, `agentName`, `gem`, `commession2D`, `commession3D`)
- `lib/ui/pages/nav_me/bet_log_list_for_admin_page.dart`
- `lib/ui/pages/nav_home/2d/2d_home_bet_page.dart`, `3d_home_bet_page.dart`, `bet_confirm_page.dart`
- `lib/data/network/bet_service.dart`

### Implementation Checklist for Phase 2
1. **Role Check:** Add user role helper on `AuthCubit` (e.g., admin role check from `loginData`).
2. **Agent List API (`/agent-list`):**
   - Endpoint constant `ApiConstants.agentList` already exists in `lib/core/network/api_constants.dart`.
   - Create `AgentData` model and repository/cubit method to fetch agents.
3. **Agent Context in Betting Screens:**
   - Pass optional `AgentData? agentData` through `GameScreen2D`, `GameScreen3D`, `CopyPasteScreen2D`, and `BetGameScreen`.
   - Display agent name & `agentBalance: agentData?.gem` in `MyBalanceAppBar` (already partially supported in `lib/features/widgets/my_app_bar.dart`).
   - Pass `agentCor: is2D ? agentData?.commession2D : agentData?.commession3D` to `BetTotalItem` (`BetTotalItem.agentCor` is already implemented and tested).
4. **Bet Submission & Balance Check for Agent:**
   - Validate `parseInt(agentData.gem) >= totalAmount` on `BetGameScreen` (disable confirm button rather than redirecting to user Top-up when insufficient).
   - Include `'agent': agentData.agentId` in `GameRepository.place2DBet` and `place3DBet` request body when `agentData != null`.
5. **Admin Agent Bet Logs:**
   - Pass optional `agentId` query parameter (`?agent=<id>`) in `GameRepository.placeGameLog`.

---

## Phase 3: Bet Log / Summary Details Audit (Optional Follow-up)

During inspection, two differences were noted between `Shwebo-2D-New` (`bet_details_page.dart`) and current `v2`:
1. `lib/features/gaming/presentation/screens/game_log_2d_details_screen.dart` computes `သင့်ငွေ` as `yawkyay - data.totalBetAmount!` (pre-commission bet amount) rather than `data.totalAmount` (post-commission charged amount).
2. `lib/features/gaming/presentation/screens/game_log_2d_3d_weekly_details_screen.dart` does not currently display `log.commession` and also uses `log.totalBetAmount`.

Confirm desired formula with backend/product owner before changing Summary/Details screens.
