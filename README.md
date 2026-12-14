# BMIHealthy

**A clean Flutter BMI calculator with category-based health guidance, saved history and light/dark themes - published on Google Play.**

[![Google Play](https://img.shields.io/badge/Google%20Play-available-3DDC84?logo=googleplay&logoColor=white)](https://play.google.com/store/apps/details?id=com.mjd.bmihealthy.bmihealthy)
[![Flutter](https://img.shields.io/badge/Flutter-02569B?logo=flutter&logoColor=white)](https://flutter.dev)
[![Dart](https://img.shields.io/badge/Dart-3.x-0175C2?logo=dart&logoColor=white)](https://dart.dev)
[![State](https://img.shields.io/badge/state-BLoC%20%2F%20Cubit-blueviolet)](https://bloclibrary.dev)
[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](LICENSE)
[![Last commit](https://img.shields.io/github/last-commit/Syf-Almjd/BMIHealthy)](https://github.com/Syf-Almjd/BMIHealthy/commits)
[![Stars](https://img.shields.io/github/stars/Syf-Almjd/BMIHealthy?style=flat)](https://github.com/Syf-Almjd/BMIHealthy/stargazers)

## What it does

Enter gender, height, weight and age and BMIHealthy returns your BMI, which category it falls into, and practical guidance on whether to maintain, lose or gain weight. Every result can be revisited later from a local history. Nothing leaves the device: history is stored with `shared_preferences` and there is no account or backend.

## Features

- **BMI calculation** from height (cm) and weight (kg): `BMI = weight / height^2 * 10000`.
- **Category guidance** with an illustration and advice text for each band (underweight, normal, at risk, overweight, obese).
- **History** of previous results, swipe to remove, persisted locally.
- **Light and dark themes** (`adaptive_theme` + a `ThemeBloc`), toggled from the header.
- **Portrait-locked, bottom-navigation UI** with Home and History tabs.
- **Banner ads** via Google Mobile Ads (Android and iOS).
- **Automated checks**: an integration test of the History screens, plus GitHub Actions workflows that build a debug APK and a release bundle, verify 16 KB native-library page alignment for Play's requirements, and run the test on an Android emulator.

## Screenshots

| Calculator (light) | Result and suggestions | Calculator (dark) |
|---|---|---|
| <img src="assets/screenshots/image1.jpeg" width="200"> | <img src="assets/screenshots/image2.jpeg" width="200"> | <img src="assets/screenshots/image4.jpeg" width="200"> |

| Result (dark) | History (swipe to remove) |
|---|---|
| <img src="assets/screenshots/image3.jpeg" width="200"> | <img src="assets/screenshots/image5.jpeg" width="200"> |

## Tech stack

| Area | Technology |
|---|---|
| Framework | Flutter, Dart `>=3.1.2 <4.0.0` |
| State management | `flutter_bloc` (Cubit / Bloc) |
| Persistence | `shared_preferences` |
| Theming | `adaptive_theme`, custom `ThemeBloc` |
| Monetisation | `google_mobile_ads` |
| UI utilities | `toastification`, `url_launcher`, `device_preview` (debug builds only), Montserrat font |
| Testing / CI | `integration_test`, GitHub Actions (Android build + emulator run) |
| Platforms | Android, iOS (plus generated web / desktop runners) |

## Architecture

The app follows a light layered layout (`config` / `data` / `domain` / `presentation`) with Cubits for local data and theme state.

```mermaid
flowchart TD
    UI["Presentation<br/>BMICalculator, HistoryPage, ThemeHeader"] -->|"events / calls"| BLOC["Cubits<br/>ThemeBloc, LocalDataCubit"]
    BLOC -->|"read / write"| DATA[("shared_preferences<br/>previousBmiList")]
    NAV["NavigationController<br/>bottom navigation"] --> UI
    APP["MyApp<br/>MultiBlocProvider + AdaptiveTheme"] --> NAV
    UI --> ADS["AdHelper<br/>Google Mobile Ads banner"]
```

```mermaid
sequenceDiagram
    actor U as User
    participant C as BMICalculator
    participant L as LocalDataCubit
    participant P as SharedPreferences
    U->>C: height, weight, age
    C->>C: BMI = weight / height^2 * 10000
    C->>C: pick category, advice, illustration
    C->>L: saveDataToList(previousBmiList, result)
    L->>P: setStringList
    C-->>U: BMI value + guidance
```

## Project structure

```text
BMIHealthy/
├── lib/
│   ├── main.dart                         # entry point, orientation lock, bloc observer
│   └── src/
│       ├── app.dart                      # providers, theme, MaterialApp
│       ├── config/                       # themes, colours, constants, bloc observer
│       ├── data/local/                   # LocalDataCubit (shared_preferences)
│       ├── domain/                       # NavigationController, models
│       └── presentation/
│           ├── Modules/Home/BMICalculator/
│           ├── Modules/History/
│           ├── Modules/Theme/
│           └── Ads/
├── integration_test/history_test.dart    # emulator test of the History screens
├── scripts/run_it.sh                     # CI helper: runs the test and captures screenshots
├── .github/workflows/                    # Android build check, signed release bundle
├── assets/                               # BMI illustrations, fonts, screenshots
└── pubspec.yaml
```

## Getting started

**Prerequisites:** Flutter SDK with Dart 3.1.2 or newer, and an Android or iOS device/emulator.

```bash
git clone https://github.com/Syf-Almjd/BMIHealthy.git
cd BMIHealthy
flutter pub get
flutter run
```

Run the integration test on a connected Android emulator (uses Google's sample ad unit):

```bash
flutter test integration_test/history_test.dart -d <device-id> --dart-define=USE_TEST_ADS=true
```

Build a release bundle (requires your own signing configuration):

```bash
flutter build appbundle --release
```

## Privacy

BMI history stays on the device. See the [privacy policy](https://www.freeprivacypolicy.com/live/0b614708-40cf-4cb9-845e-91053a26ec78). The app displays Google AdMob banner ads.

## Possible improvements

- Move the ad, theming and tooling packages from `dev_dependencies` to `dependencies` where they belong.
- Add unit tests for the BMI calculation and category selection (only the History integration test exists today).

## Author

**Saif Almajd** - full-stack / Flutter engineer. GitHub: [@Syf-Almjd](https://github.com/Syf-Almjd) - questions or feedback: syfalmjd11@gmail.com

Released under the [MIT License](LICENSE).
