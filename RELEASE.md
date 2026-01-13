Release checklist and commands for Play Store ✅

1) Prepare `android/key.properties` (local, NOT committed)
   - Copy `android/key.properties.example` → `android/key.properties`
   - Fill in:
     - `storePassword` (keystore password)
     - `keyPassword` (key password)
     - `keyAlias` (your key alias inside the keystore)
     - `storeFile` is already set to the keystore you provided
   - Alternatively, you can set these in `~/.gradle/gradle.properties` as secure properties in your CI.

2) Verify `android/app/build.gradle.kts` has signing set up (done).
   - The release build now reads properties from `android/key.properties`.

3) Build a Play Store app bundle (AAB)
   - Locally: run
     `flutter build appbundle --release`
   - Or from android/ with Gradle:
     `cd android && ./gradlew bundleRelease`
   - Output AAB: `build/app/outputs/bundle/release/app-release.aab`

4) (Optional) Verify the keystore / certificate fingerprint
   - To get SHA-1/SHA-256 fingerprint (you will be prompted for the keystore password):
     `keytool -list -v -keystore /path/to/keystore.jks -alias <alias>`

5) Upload to Play Console
   - Sign in to Play Console → Create a release in your app → Upload the generated AAB.
   - If you use Play App Signing, ensure you provide the upload key certificate if required.

6) Notes & best practices
   - Do not commit `android/key.properties` to git.
   - Use CI secrets for automated builds (store keystore and passwords as secure variables, write `key.properties` at build time).
   - Ensure `version` in `pubspec.yaml` is correct (current: 2.0.0+20).

If you'd like, I can:
 - create `android/key.properties` for you (you must provide `storePassword`, `keyPassword`, and `keyAlias`), or
 - run the release build locally and upload the AAB to a location you choose.
