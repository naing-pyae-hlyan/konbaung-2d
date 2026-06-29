# Feature Specification: First Time Onboarding

**Feature Branch**: `001-first-time-onboarding`

**Created**: 2026-06-29

**Status**: Draft

**Input**: First-time onboarding overlay on `MainLayoutScreen` using `onboarding_overlay` package. Four steps targeting app bar actions and bottom navigation tabs.

## User Scenarios & Testing *(mandatory)*

### User Story 1 - First launch walkthrough (Priority: P1)

A user opens `MainLayoutScreen` for the first time after install or first login. A guided overlay highlights key UI controls in order so they know how to refresh balance, read notifications, review bet history, and access account/support settings.

**Why this priority**: Reduces support questions and failed top-up flows for new users.

**Independent Test**: Clear onboarding preference, open `MainLayoutScreen`, verify all four steps appear in order with Burmese copy and complete without crash.

**Acceptance Scenarios**:

1. **Given** onboarding has not been completed, **When** user lands on `MainLayoutScreen` (home tab), **Then** step 1 highlights `ProfileRefreshButton` with body text explaining top-up balance refresh.
2. **Given** step 1 is visible, **When** user taps to continue, **Then** step 2 highlights the bell `IconButton` with announcement/result guidance.
3. **Given** step 2 is complete, **When** user continues, **Then** step 3 highlights bottom tab **စာရင်းချုပ်** with bet history guidance.
4. **Given** step 3 is complete, **When** user continues, **Then** step 4 highlights bottom tab **ကျွန်ုပ်** with password change and Viber/Telegram contact guidance.
5. **Given** step 4 is complete, **When** onboarding finishes, **Then** overlay closes and completion is persisted so it is not shown again.

---

### User Story 2 - Returning user (Priority: P2)

A user who already completed onboarding opens the app again.

**Why this priority**: Onboarding must not annoy repeat users.

**Independent Test**: Set onboarding completed flag, open `MainLayoutScreen`, verify no overlay.

**Acceptance Scenarios**:

1. **Given** onboarding was completed previously, **When** user opens `MainLayoutScreen`, **Then** no onboarding overlay is shown.

---

### Edge Cases

- Notification permission dialog is showing on first launch → onboarding waits until permission flow completes.
- User is on summary tab (`_selectedIndex == 2`) → `ProfileRefreshButton` is hidden; step 1 must run while home tab is active (`_selectedIndex == 0`).
- User force-closes app mid-onboarding → on next launch, onboarding restarts from step 1 (completion only saved after step 4).
- Guest / not-logged-in user → onboarding still runs (educational); refresh button tap has no effect until login (existing behavior).

## Requirements *(mandatory)*

### Functional Requirements

- **FR-001**: System MUST show a four-step onboarding overlay on `MainLayoutScreen` only when the user has not completed it before.
- **FR-002**: Step 1 MUST focus `ProfileRefreshButton` with Burmese text: *ငွေသွင်းပြီး ငွေမရောက်ခဲ့ပါကနှိပ်ရန်*.
- **FR-003**: Step 2 MUST focus the app bar bell `IconButton` (`Bootstrap.bell`) with Burmese text covering announcements and result numbers (*ကြေငြာချက်၊ ထွက်ဂဏန်းများကြည့်ရန်*).
- **FR-004**: Step 3 MUST focus bottom nav tab **စာရင်းချုပ်** (index 2) with Burmese text: *2D၊ 3D ထိုးပြီးတိုင်း ထိုးစာရျားပြန်ကြည့်ရန်*.
- **FR-005**: Step 4 MUST focus bottom nav tab **ကျွန်ုပ်** (index 3) with Burmese text: *လျှို့ဝှက်နံပါတ်ပြောင်းရန်၊ Viber၊ Telegram များဆက်သွယ်ရန်*.
- **FR-006**: System MUST persist onboarding completion in local storage (`SharedPreferences` via `SpServices`).
- **FR-007**: System MUST use the `onboarding_overlay` package (^3.2.3) for overlay rendering and step navigation.
- **FR-008**: Onboarding MUST start after the existing notification permission / version check `doAfterBuild` flow on first layout paint (no overlap with permission modal).
- **FR-009**: Each step MUST allow advancing to the next step via default overlay tap (or explicit Next in `stepBuilder` if used).
- **FR-010**: Focus nodes MUST be disposed when `MainLayoutScreen` is disposed.

### Key Entities

- **OnboardingCompletion**: Boolean flag — whether the user finished all four steps.
- **OnboardingStepConfig**: Static definition of four steps (focus target, title, body, arrow position).
- **FocusNodeRegistry**: Four `FocusNode` instances bound to UI targets on `MainLayoutScreen`.

## Success Criteria *(mandatory)*

### Measurable Outcomes

- **SC-001**: 100% of first-time `MainLayoutScreen` visits show all four steps in the defined order.
- **SC-002**: 0% of returning users (flag set) see the onboarding overlay.
- **SC-003**: User can complete the full walkthrough in under 60 seconds.
- **SC-004**: No memory leaks from undisposed `FocusNode` instances after leaving `MainLayoutScreen`.

## Assumptions

- Onboarding is scoped to `MainLayoutScreen` only (not game sub-screens).
- Burmese copy is final as provided; no i18n keys required for v1.
- No "replay tutorial" menu item in settings for v1 (can be added later).
- `ConvexAppBar` remains the bottom navigation widget; focus targets for tabs are achieved via aligned `Focus` overlays (see `research.md`).
- Web max-width constraint (`defaultMaxWidth`) does not require `ResponsiveWrapper` scale props (not used in this app).
