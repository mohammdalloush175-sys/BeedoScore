# AGENTS.md — Beedo Score (`C:\Projects\beedo_score`)

## Project Overview
- **App Name:** `Beedo Score` (Arabic 100% RTL UI — «بيدو»)
- **Android Application ID:** `com.beedo.beedo_score` (`android/` → `Beedo-Score.apk`)
- **iOS Bundle Identifier:** `com.beedo.beedoScore` (`ios/` → `Beedo-Score-iOS.ipa`, unsigned via `.github/workflows/build-ios-ipa.yml` on `macos-latest`)
- **Architecture:** Pure Dart `GameEngine` (`lib/domain/engine/game_engine.dart`) + `MatchRepository` + `MatchViewModel` (`ChangeNotifier`) + Dark/Light `BeedoPalette`.
- **Release Signing (Android):** Configured via `android/key.properties` + `android/app/beedo-release-key.jks` (local backup in `signing_backup/`). Both are strictly gitignored — never commit them.

## GitHub & Mohammd-Apps Publishing Rules
- **GitHub Account:** `mohammdalloush175-sys`
- **Repository:** `mohammdalloush175-sys/BeedoScore` (Default Branch: `main`).
- **Release Distribution:** Each GitHub Release carries clearly separated platform assets:
  - Android (signed): `Beedo-Score.apk`
  - iOS (unsigned for Sideloadly / AltStore / SideStore): `Beedo-Score-iOS.ipa` (built automatically via `.github/workflows/build-ios-ipa.yml`)
- **Portal Listing & Updates:** Register and maintain the single app page/card (with both Android & iOS download buttons) and `update.json` exclusively inside `C:\Projects\Mohammd-Apps` (`hosting/apps/beedo-score/`), which auto-deploys to `https://mohammd-apps.web.app/apps/` via `.github/workflows/hosting.yml` on push to `main`.
- **Never** publish `mohammd-apps` from `C:\Projects\Kanasta`, and do not add Firebase SDK to `Beedo Score` unless explicitly requested.

## Verification Commands
```powershell
flutter analyze
flutter test
flutter build apk --release
```
