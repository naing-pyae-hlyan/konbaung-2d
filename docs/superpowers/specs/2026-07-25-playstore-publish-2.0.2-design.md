# Play Store Publish — 2.0.2 (+26) with Native Debug Symbols

**Date:** 2026-07-25  
**App:** ShweBo2D (`site.ibetmm.shwebo2d`)  
**Status:** Design approved — awaiting implementation plan  
**Type:** Existing listing update (not first publish)

## Goal

Ship a release App Bundle for Google Play at **versionName `2.0.2` / versionCode `26`**, with **native debug symbols** embedded (or manually uploadable), meeting **Android 16 (API 36)** target requirements. Product testing is already done. The developer uploads the AAB in Play Console themselves.

## Context (current project)

| Item | Value |
|------|--------|
| Declared version today | `2.0.2+25` in `pubspec.yaml` |
| Flutter | 3.38.9 stable — defaults `compileSdk`/`targetSdk` = **36**, `minSdk` = 24 |
| Android config | Uses `flutter.compileSdkVersion` / `flutter.targetSdkVersion` |
| Symbols config | `ndk { debugSymbolLevel = "SYMBOL_TABLE" }` already in release build type |
| Signing | `android/key.properties` present |
| Money model | **Points / play-money only** (not real-money gambling) |
| Prior upload | AAB for `+25` already uploaded; Play warned about missing native debug symbols |

## Play Store — target API policy (as of design date)

Starting **31 August 2026**:

- **New apps and app updates** must target **Android 16 (API 36)** or higher to be submitted.
- **Existing apps** not updated must target at least **API 35** to remain available to new users on newer OS versions.
- Extension to **1 November 2026** may be requested later in Play Console.

This app’s Flutter toolchain already targets API 36 via defaults. No Gradle pin unless verification shows a lower targetSdk in the built AAB.

Sources: [Play target API requirements](https://support.google.com/googleplay/android-developer/answer/11926878), [developer.android.com target-sdk](https://developer.android.com/google/play/requirements/target-sdk).

## Approach (chosen)

**Verify + checklist, with rebuild for symbols (option B):**

1. Bump to `2.0.2+26` (required because versionCode **25** was already consumed by Play upload).
2. Keep existing `SYMBOL_TABLE` native debug symbol setting (avoid `FULL` — known Flutter build issues).
3. Clean release build of AAB; verify symbols metadata when possible.
4. Developer uploads AAB (+ `mapping.txt` / manual symbols zip if Play still warns).
5. Complete Play Console policy checklist for a points-only update; submit release.

**Not chosen:** Pinning SDK in Gradle unless verify fails; Flutter/tooling upgrade before this ship; ignoring the symbols warning for this release.

## Scope

### In scope

- Version bump `2.0.2+25` → `2.0.2+26`
- Confirm native debug symbols generation remains enabled
- Clean `flutter build appbundle --release`
- Verify AAB targetSdk 36 and symbols presence (or document manual upload path)
- Document Play Console checklist and artifact paths for the developer

### Out of scope

- Feature / product code changes
- Re-running full product QA
- Real-money gambling declarations or licensing
- Privacy policy rewrite (unless Data safety answers change)
- Force-update / remote config work
- Moving the repo to fix path-with-spaces issues (prefer manual symbol upload if NDK packaging fails)

## Build & version plan

1. Set `version: 2.0.2+26` in `pubspec.yaml`.
2. Leave `compileSdk` / `targetSdk` on Flutter defaults (36).
3. Keep:

   ```kotlin
   ndk {
       debugSymbolLevel = "SYMBOL_TABLE"
   }
   ```

   in `android/app/build.gradle.kts` release build type.
4. Run:

   ```bash
   flutter clean
   flutter build appbundle --release
   ```

5. Primary artifact: `build/app/outputs/bundle/release/app-release.aab`
6. Also keep for Console if needed:

   - R8 mapping: typically under `build/app/outputs/mapping/release/mapping.txt`
   - Native symbols (if not in AAB): under `build/app/intermediates/native_debug_symbols/` (or zip merged native libs per Play docs)

7. In Play Console: supersede/discard draft that used `+25` if still open; upload **26**.

## Native debug symbols note

Play message *“This App Bundle contains native code, and you've not uploaded debug symbols”* is a **recommendation**, not a hard reject. Flutter ships `.so` libraries; without symbols, native crash/ANR stacks in Play Vitals are harder to read.

`SYMBOL_TABLE` gives function names in symbolicated stacks and stays within size limits. Prefer rebuilding so symbols are included in the AAB. If the warning persists after rebuild (e.g. AGP/path issues), manually upload the symbols zip for that version in App bundle explorer.

## Play Console checklist (points-only update)

| Area | Confirm |
|------|---------|
| Target API | Bundle reports **target SDK 36** |
| Native symbols | Warning cleared or symbols attached for this version |
| Deobfuscation | `mapping.txt` uploaded if not auto-extracted from AAB |
| Data safety | Matches login, FCM, prefs, network, image picker usage |
| Photos / media | Purpose declared if `image_picker` / media access used |
| Notifications | `POST_NOTIFICATIONS` purpose clear if Console asks |
| Advertising ID | Declare no AD_ID if no ads SDK |
| Content rating | Current; **not** real-money gambling — points only |
| Store listing | Release notes optional for 2.0.2 |
| Countries | Unchanged unless intentionally changing |

## Verification & failure handling

| Check | Pass criteria |
|-------|----------------|
| Build | Signed release AAB succeeds |
| Version | Play accepts versionCode **26** |
| Target SDK | **36** in Play / bundle metadata |
| Symbols | No missing-symbols warning, or manual zip uploaded |

| Failure | Response |
|---------|----------|
| Symbols warning remains | Manual upload of native-debug-symbols for this version |
| `FULL` symbols break build | Stay on `SYMBOL_TABLE` |
| NDK/path issues | Manual symbol upload; do not relocate repo mid-release |
| Version rejected | Ensure versionCode > last accepted upload |

**Rollout:** Developer chooses production vs staged percentage in Console. Design assumes they submit for review after artifacts are correct.

## Success criteria

- Play accepts `2.0.2` / versionCode **26**
- Target API **36** satisfied for update submission
- Native debug symbols warning resolved (embedded or manual upload)
- Release submitted without policy blockers for a points-only app
- No unrelated code changes

## Implementation handoff

After this spec is approved by the user, create an implementation plan (`writing-plans`) covering version bump, build, verify, and a short Console handoff note. Do not change product behavior.
