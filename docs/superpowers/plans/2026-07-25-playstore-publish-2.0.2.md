# Play Store Publish 2.0.2+26 Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Produce a signed release AAB at `2.0.2` / versionCode `26` with native debug symbols (`SYMBOL_TABLE`) and targetSdk 36, ready for the developer to upload to Google Play.

**Architecture:** Minimal change — bump `pubspec.yaml` version only; keep Flutter SDK defaults for API 36 and existing `ndk.debugSymbolLevel = "SYMBOL_TABLE"`; clean-build the App Bundle; verify symbols metadata and target SDK before handoff. No product code changes.

**Tech Stack:** Flutter 3.38.9, Dart 3.10, Android Gradle (Flutter plugin), Play App Bundle (`.aab`), R8 mapping

**Spec:** [docs/superpowers/specs/2026-07-25-playstore-publish-2.0.2-design.md](../specs/2026-07-25-playstore-publish-2.0.2-design.md)

## Global Constraints

- Version must become exactly `2.0.2+26` (versionName `2.0.2`, versionCode `26`)
- Do not change package id `site.ibetmm.shwebo2d` or signing keys
- Keep `debugSymbolLevel = "SYMBOL_TABLE"` — do not switch to `FULL`
- Do not pin `compileSdk`/`targetSdk` in Gradle unless verification shows targetSdk ≠ 36
- No feature / product code changes; no full product retest
- Developer uploads AAB to Play Console themselves
- Money model for Console: points / play-money only (not real-money gambling)

## File map

| File | Role |
|------|------|
| `pubspec.yaml` | Bump `version:` to `2.0.2+26` (only intentional edit) |
| `android/app/build.gradle.kts` | Confirm release `ndk.debugSymbolLevel`; edit only if symbols block missing |
| `build/app/outputs/bundle/release/app-release.aab` | Generated artifact for Play upload |
| `build/app/outputs/mapping/release/mapping.txt` | R8 mapping for Play deobfuscation (generated) |
| `docs/superpowers/plans/2026-07-25-playstore-publish-2.0.2.md` | This plan |

---

### Task 1: Bump version to 2.0.2+26

**Files:**
- Modify: `pubspec.yaml` (line with `version:`)

**Interfaces:**
- Consumes: current `version: 2.0.2+25`
- Produces: `version: 2.0.2+26` so Flutter embeds versionName `2.0.2` and versionCode `26` into the AAB

- [ ] **Step 1: Confirm current version**

Run:

```bash
grep '^version:' pubspec.yaml
```

Expected:

```text
version: 2.0.2+25
```

- [ ] **Step 2: Bump version**

In `pubspec.yaml`, change:

```yaml
version: 2.0.2+25
```

to:

```yaml
version: 2.0.2+26
```

Do not change any other fields in `pubspec.yaml`.

- [ ] **Step 3: Verify bump**

Run:

```bash
grep '^version:' pubspec.yaml
```

Expected:

```text
version: 2.0.2+26
```

- [ ] **Step 4: Commit**

```bash
git add pubspec.yaml
git commit -m "$(cat <<'EOF'
chore: bump version to 2.0.2+26 for Play upload

EOF
)"
```

---

### Task 2: Confirm native debug symbols Gradle config

**Files:**
- Modify only if missing: `android/app/build.gradle.kts` (release `buildTypes` block)

**Interfaces:**
- Consumes: existing release buildType with minify/shrink/signing
- Produces: release buildType that still sets `ndk.debugSymbolLevel = "SYMBOL_TABLE"`

- [ ] **Step 1: Inspect release NDK symbols setting**

Run:

```bash
grep -n -A3 'debugSymbolLevel' android/app/build.gradle.kts
```

Expected (already present — do not change if this matches):

```text
debugSymbolLevel = "SYMBOL_TABLE"
```

- [ ] **Step 2: If missing only — add SYMBOL_TABLE under release**

If Step 1 finds nothing, inside `buildTypes { getByName("release") { ... } }` ensure this block exists (do not set `FULL`):

```kotlin
            // Generate native debug symbols for Play Console
            ndk {
                debugSymbolLevel = "SYMBOL_TABLE"
            }
```

Place it with the other release settings (alongside `isMinifyEnabled`, `proguardFiles`, `signingConfig`).

If Step 1 already shows `SYMBOL_TABLE`, **skip Step 2** — no file edit.

- [ ] **Step 3: Commit only if Gradle was edited**

If `android/app/build.gradle.kts` changed:

```bash
git add android/app/build.gradle.kts
git commit -m "$(cat <<'EOF'
chore(android): ensure SYMBOL_TABLE native debug symbols

EOF
)"
```

If unchanged, skip commit.

---

### Task 3: Clean release App Bundle build

**Files:**
- Generate: `build/app/outputs/bundle/release/app-release.aab`
- Generate: `build/app/outputs/mapping/release/mapping.txt` (expected when minify is on)

**Interfaces:**
- Consumes: `pubspec.yaml` version `2.0.2+26`, signing via `android/key.properties`, Task 2 symbols config
- Produces: signed `app-release.aab` ready for Play upload

- [ ] **Step 1: Confirm keystore config file exists (do not print secrets)**

Run:

```bash
test -f android/key.properties && echo "key.properties: OK" || echo "key.properties: MISSING"
```

Expected:

```text
key.properties: OK
```

If `MISSING`, stop and ask the developer to restore signing config before continuing.

- [ ] **Step 2: Clean**

Run from repo root:

```bash
flutter clean
```

Expected: Flutter reports cleaning / deleting build directories without error.

- [ ] **Step 3: Build release App Bundle**

Run from repo root:

```bash
flutter build appbundle --release
```

Expected: ends with success and a path containing `app-release.aab` (typically `build/app/outputs/bundle/release/app-release.aab`). Build may take several minutes.

- [ ] **Step 4: Confirm AAB and mapping exist**

Run:

```bash
ls -lh build/app/outputs/bundle/release/app-release.aab
ls -lh build/app/outputs/mapping/release/mapping.txt
```

Expected: both files exist with non-zero size. If `mapping.txt` is missing, note it in the handoff (Task 5) but do not fail the whole plan if AAB exists — Play may still accept the bundle; developer can skip mapping upload only if Console already extracted it.

---

### Task 4: Verify targetSdk 36 and native debug symbols in AAB

**Files:**
- Read-only: `build/app/outputs/bundle/release/app-release.aab`

**Interfaces:**
- Consumes: AAB from Task 3
- Produces: pass/fail verification notes for handoff (and optional manual symbols path if AAB lacks embedded symbols)

- [ ] **Step 1: Check for embedded native debug symbols in the AAB**

Run from repo root:

```bash
unzip -l build/app/outputs/bundle/release/app-release.aab | grep -i debugsymbol || true
```

Expected (pass): at least one path under `BUNDLE-METADATA/` mentioning `debugsymbol` / `debugsymbols` (e.g. `BUNDLE-METADATA/com.android.tools.build.debugsymbols/...`).

If **no lines** printed: treat as verification failure for auto-embed; proceed to Step 2 fallback location check (do not rebuild with `FULL`).

- [ ] **Step 2: If Step 1 empty — locate generated symbols for manual Play upload**

Run:

```bash
find build/app/intermediates -type d -name '*native*debug*symbol*' 2>/dev/null | head -20
find build/app/intermediates -type d -name 'native_debug_symbols' 2>/dev/null | head -20
```

If a directory with per-ABI `.so` / symbol files exists, record its full path for Task 5 handoff (developer zips and uploads in App bundle explorer). If nothing is found, record: “manual symbols not found — developer may still publish; Play warning may remain.”

- [ ] **Step 3: Verify versionCode / versionName baked into the bundle**

Prefer `bundletool` if installed:

```bash
command -v bundletool >/dev/null && bundletool dump manifest --bundle=build/app/outputs/bundle/release/app-release.aab --xpath=/manifest/@android:versionCode
command -v bundletool >/dev/null && bundletool dump manifest --bundle=build/app/outputs/bundle/release/app-release.aab --xpath=/manifest/@android:versionName
```

Expected if bundletool exists: versionCode `26`, versionName `2.0.2`.

Fallback without bundletool (AAB is a zip; extract base manifest):

```bash
mkdir -p /tmp/shwebo-aab-check
unzip -p build/app/outputs/bundle/release/app-release.aab base/manifest/AndroidManifest.xml > /tmp/shwebo-aab-check/AndroidManifest.xml
# Binary XML — also check Flutter-generated plain values via:
grep -R "versionCode\|versionName\|2.0.2" build/app/outputs/mapping/release/ 2>/dev/null | head -5 || true
aapt2 dump badging build/app/outputs/bundle/release/app-release.aab 2>/dev/null | head -5 || \
  "$ANDROID_HOME/build-tools"/*/aapt dump badging build/app/outputs/flutter-apk/app-release.apk 2>/dev/null | head -5 || true
```

Also confirm pubspec still drives the build:

```bash
grep '^version:' pubspec.yaml
```

Must still show `version: 2.0.2+26`.

- [ ] **Step 4: Verify targetSdk is 36**

With bundletool:

```bash
command -v bundletool >/dev/null && bundletool dump manifest --bundle=build/app/outputs/bundle/release/app-release.aab --xpath=/manifest/uses-sdk/@android:targetSdkVersion
```

Expected: `36`.

Without bundletool, confirm Flutter defaults still claim 36:

```bash
grep -n 'targetSdkVersion' "$(dirname "$(which flutter)")/../packages/flutter_tools/gradle/src/main/kotlin/FlutterExtension.kt" | head -5
```

Expected: `val targetSdkVersion: Int = 36` (or equivalent). If the built AAB can be inspected and shows a value other than 36, **stop** and pin in `android/app/build.gradle.kts`:

```kotlin
        targetSdk = 36
        // and ensure compileSdk = 36 if needed
```

Then rebuild Task 3. Only do this pin if verification proves targetSdk ≠ 36.

- [ ] **Step 5: No commit**

Verification-only task — no git commit (build artifacts stay untracked).

---

### Task 5: Write developer Play Console handoff note

**Files:**
- Create: `docs/superpowers/handoffs/2026-07-25-playstore-upload-2.0.2+26.md`

**Interfaces:**
- Consumes: verification results from Task 4 (symbols embedded yes/no; paths)
- Produces: one short markdown the developer follows in Play Console

- [ ] **Step 1: Create handoff directory if needed**

```bash
mkdir -p docs/superpowers/handoffs
```

- [ ] **Step 2: Write the handoff file**

Create `docs/superpowers/handoffs/2026-07-25-playstore-upload-2.0.2+26.md` with this content (adjust the Symbols line to match Task 4 results — either “embedded in AAB” or the concrete intermediates path / “not found”):

```markdown
# Play upload handoff — 2.0.2+26

## Artifacts (local)

| Artifact | Path |
|----------|------|
| App Bundle | `build/app/outputs/bundle/release/app-release.aab` |
| R8 mapping | `build/app/outputs/mapping/release/mapping.txt` |
| Native symbols | EMBEDDED_OR_PATH_OR_NOT_FOUND |

## Play Console steps

1. Open the existing app `site.ibetmm.shwebo2d`.
2. Discard or supersede any draft that still uses versionCode **25**.
3. Create/continue a release; upload **`app-release.aab`** (versionCode **26** / versionName **2.0.2**).
4. Confirm Play shows **target SDK 36**.
5. If native debug symbols warning appears: upload symbols zip from the Native symbols path above (App bundle explorer → that version → upload debug symbols).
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
```

Replace `EMBEDDED_OR_PATH_OR_NOT_FOUND` with the real Task 4 outcome before committing.

- [ ] **Step 3: Commit handoff**

```bash
git add docs/superpowers/handoffs/2026-07-25-playstore-upload-2.0.2+26.md
git commit -m "$(cat <<'EOF'
docs: add Play Console upload handoff for 2.0.2+26

EOF
)"
```

If `docs/superpowers/handoffs/` is ignored by git, use `git add -f` for this file only.

---

### Task 6: Final agent summary for developer

**Files:** none

**Interfaces:**
- Consumes: Tasks 1–5 outcomes
- Produces: chat summary with absolute paths and next human actions

- [ ] **Step 1: Print absolute artifact paths**

Run:

```bash
realpath build/app/outputs/bundle/release/app-release.aab
realpath build/app/outputs/mapping/release/mapping.txt 2>/dev/null || echo "mapping.txt missing"
grep '^version:' pubspec.yaml
```

- [ ] **Step 2: Tell the developer**

In the agent reply, state clearly:

1. Version is `2.0.2+26`
2. Full path to `app-release.aab`
3. Full path to `mapping.txt` (or missing)
4. Symbols status (embedded / manual path / not found)
5. Open `docs/superpowers/handoffs/2026-07-25-playstore-upload-2.0.2+26.md` and upload in Play Console
6. Do **not** push to git remote unless the developer asks

- [ ] **Step 3: No further code changes**

Stop after handoff. Do not start unrelated features.

---

## Spec coverage (self-review)

| Spec requirement | Task |
|------------------|------|
| Bump to `2.0.2+26` | Task 1 |
| Keep `SYMBOL_TABLE` | Task 2 |
| Clean release `flutter build appbundle` | Task 3 |
| Verify targetSdk 36 + symbols | Task 4 |
| Play Console checklist / handoff | Task 5 |
| Developer self-upload; no product changes | Tasks 5–6 + Global Constraints |
| Failure: manual symbols / no `FULL` / pin SDK only if needed | Task 4 Steps 2 & 4 |

No placeholders remaining. TDD unit tests are not applicable (publish/build verification used instead).
