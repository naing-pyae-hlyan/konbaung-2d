# Play upload handoff — 2.0.2+26

## Artifacts (local)

| Artifact | Path |
|----------|------|
| App Bundle | `build/app/outputs/bundle/release/app-release.aab` |
| R8 mapping | `build/app/outputs/mapping/release/mapping.txt` |
| Native symbols | embedded in AAB (BUNDLE-METADATA/com.android.tools.build.debugsymbols/… — 6 .sym files) |

## Play Console steps

1. Open the existing app `site.ibetmm.shwebo2d`.
2. Discard or supersede any draft that still uses versionCode **25**.
3. Create/continue a release; upload **`app-release.aab`** (versionCode **26** / versionName **2.0.2**).
4. Confirm Play shows **target SDK 36**.
5. Native symbols are already embedded in this AAB — usually no separate upload. If Play still shows the missing-symbols warning, use App bundle explorer → this version → upload debug symbols, and generate a zip from `build/app/intermediates/native_debug_symbols/` (or ask for a rebuild) rather than treating the table path as a zip file.
6. If Console asks for deobfuscation file: upload `mapping.txt`.
7. Checklist before Send for review:
   - Data safety matches login / FCM / prefs / network / image picker
   - Photos purpose declared if media used
   - Notifications purpose clear if asked
   - No advertising ID if no ads SDK
   - Content rating: points / play-money only (not real-money gambling)
   - Countries unchanged unless intentional
8. Submit release (production or staged % — your choice).

## Policy reminder

From 31 Aug 2026, updates must target API 36+. This build is intended to meet that.
