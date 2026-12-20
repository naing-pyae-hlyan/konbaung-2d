# Konbaung 2D App (`v2-clone`) — Setup & Branding Checklist

This document tracks what has already been rebranded on the `v2-clone` branch and what external services/assets must be configured before building a production release for **Konbaung 2D App**.

---

## 1. Completed Code & Config Updates

- **App Version:** Reset to `1.0.0+1` in `pubspec.yaml`.
- **Android Identifiers:**
  - `namespace = "com.konbaung.app2d"` and `applicationId = "com.konbaung.app2d"` in `android/app/build.gradle.kts`.
  - `MainActivity.kt` moved to `android/app/src/main/kotlin/com/konbaung/app2d/MainActivity.kt` (legacy `site.ibetmm.shwebo2d` and `com.example.shwebo2d_v2` directories removed).
  - `android:label="Konbaung 2D App"` updated in `android/app/src/main/AndroidManifest.xml`.
- **In-App & Web Branding:**
  - `appName = 'Konbaung 2D App'` in `lib/core/constants/data_const.dart`.
  - Play Store update URL updated to `id=com.konbaung.app2d` in `lib/core/utils/ui_ux_utils.dart`.
  - Hardcoded brand prompt removed from withdrawal password dialog in `lib/features/wallet/presentation/screens/withdraw_request_screen.dart`.
  - Web `<title>`, meta tags (`web/index.html`), and PWA manifest (`web/manifest.json`) updated to `Konbaung 2D App` / `Konbaung 2D`.
  - Konbaung 2D artwork in `assets/icons/icon.png` supplies the in-app logo, Android launcher icons, and web icons. Regenerate launcher icons with `dart run flutter_launcher_icons` after changing the artwork.

---

## 2. Pending External Configuration Before Production Release

### A. Firebase / FCM Reconfiguration (Required for Push Notifications)
`android/app/google-services.json` currently has `"package_name": "com.konbaung.app2d"` updated so local Gradle builds succeed, **but its `mobilesdk_app_id`, `api_key`, `firebase.json`, and `lib/firebase_options.dart` still point to the original `shwebo-2d-flutter` Firebase project.**

When the Konbaung Firebase project is ready:
1. Register Android package `com.konbaung.app2d` (and Web app if needed) in Firebase Console.
2. Run:
   ```bash
   flutterfire configure
   ```
3. Verify updated files:
   - `android/app/google-services.json`
   - `lib/firebase_options.dart`
   - `firebase.json`
   - `web/firebase-cloud-messaging-push-scope/firebase-messaging-sw.js` (if deploying Flutter Web with FCM)

### B. Backend API Endpoint & Asset Domain
- `lib/core/network/api_constants.dart` currently points to:
  ```dart
  static const baseUrl = "https://demo.amazon-asia.cc/api";
  ```
  Update `baseUrl` when the dedicated Konbaung backend domain is ready.
- If the new backend serves bank logos from a new domain on Flutter Web, check `lib/features/widgets/images.dart` for bundled bank logo fallback rules.

### C. Native Splash & Release Keystore
1. **Native Splash:**
   - Regenerate the native splash after updating `flutter_native_splash.yaml`:
     ```bash
     dart run flutter_native_splash:create
     ```
2. **Android Signing Key (`android/key.properties`):**
   - Generate a dedicated upload keystore for `com.konbaung.app2d` (do **not** reuse an unrelated app's upload key if publishing as a new Play Console listing, though Play Signing accepts any fresh upload key per app).
   - Configure `android/key.properties` (gitignored) before running `flutter build appbundle --release`.
