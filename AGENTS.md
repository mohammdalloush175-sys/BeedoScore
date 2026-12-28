# AGENTS.md — Beedo Score (`C:\Projects\beedo_score`)

## Project Overview
- **App Name:** `Beedo Score` (Arabic 100% RTL UI — «بيدو»)
- **Application ID:** `com.beedo.beedo_score`
- **Architecture:** Pure Dart `GameEngine` (`lib/domain/engine/game_engine.dart`) + `MatchRepository` + `MatchViewModel` (`ChangeNotifier`) + Dark/Light `BeedoPalette`.
- **Release Signing:** Configured via `android/key.properties` + `android/app/beedo-release-key.jks` (local backup in `signing_backup/`). Both are strictly gitignored — never commit them.

## GitHub & Mohammd-Apps Publishing Rules
- **GitHub Account:** `mohammdalloush175-sys`
- **Default Branch:** `main` (standalone repository when published to GitHub).
- **APK Distribution:** Upload signed Release APKs via **GitHub Releases** in this repository.
- **Portal Listing & Updates:** Register and maintain the app page/card and `update.json` exclusively inside `C:\Projects\Mohammd-Apps` (`hosting/apps/`), which auto-deploys to `https://mohammd-apps.web.app/apps/` via `.github/workflows/hosting.yml` on push to `main`.
- **Never** publish `mohammd-apps` from `C:\Projects\Kanasta`, and do not add Firebase SDK to `Beedo Score` unless explicitly requested.

## Verification Commands
```powershell
flutter analyze
flutter test
flutter build apk --release
```
