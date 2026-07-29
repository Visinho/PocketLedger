# PocketLedger

PocketLedger is a polished, offline-first Flutter expense tracker built for web and Android. It uses responsive Material 3 layouts and stores information locally on each device, so it does not need a login, Firebase, or a backend.

## Included features

- Branded responsive interface for mobile, tablet, and desktop web
- Dashboard with balance, monthly income, expenses, and remaining budget
- Add, edit, and delete income and expense transactions
- Search and filter transaction history
- Expense category breakdown
- Six-month spending report and quick insights
- Editable monthly budget
- Light and dark modes
- Optional sample data for demonstrations
- Persistent local storage through `shared_preferences`
- App logo, PNG icons, SVG source logo, and favicon
- Flutter test, analysis configuration, setup scripts, and build script

## Important storage behavior

PocketLedger is offline-first. Transactions are stored in the browser or installed Android app. Records do not synchronize between devices. This keeps the project simple and reliable for coursework and demonstrations.

## First-time setup on Windows without Android Studio

You still need Flutter. For Android builds, you also need a Java JDK and the Android SDK command-line tools, but you do not need to open or use Android Studio.

### Git Bash

```bash
./scripts/setup_git_bash.sh
```

### Command Prompt

```bat
scripts\setup_windows.bat
```

The setup script runs `flutter create .` to generate web and Android platform folders compatible with the Flutter version installed on your laptop. It preserves the completed application code in `lib`, assets, tests, and configuration.

## Run and test

```bash
flutter pub get
flutter analyze
flutter test
flutter run -d chrome
```

## Build web

```bash
flutter build web --release
```

Output:

```text
build/web
```

Upload the contents of `build/web` to Netlify Drop, GitHub Pages, Firebase Hosting, or another static host. Create a QR code from the resulting public URL for cross-device testing.

## Build Android APK without Android Studio

Connect a physical Android phone with USB debugging enabled, then run:

```bash
flutter devices
flutter run -d YOUR_DEVICE_ID
flutter build apk --release
```

APK output:

```text
build/app/outputs/flutter-apk/app-release.apk
```

## Android App Bundle

```bash
flutter build appbundle --release
```

Output:

```text
build/app/outputs/bundle/release/app-release.aab
```

## Branding assets

- `assets/branding/pocketledger_logo.svg`
- `assets/branding/app_icon_512.png`
- `assets/branding/app_icon_192.png`
- `assets/branding/favicon.png`

After `flutter create .`, copy the supplied PNGs into the generated web icon locations or use an icon generator package for native launcher icons.

## Recommended demonstration sequence

1. Open the dashboard and explain the financial summary.
2. Add an expense and an income entry.
3. Edit one transaction and delete another.
4. Search and filter the transaction list.
5. Open Reports to show the spending trend and categories.
6. Change the monthly budget and toggle dark mode.
7. Refresh the browser to demonstrate persistent local storage.
8. Scan the deployed web QR code from a phone.

## Project scope

Version 1.0 intentionally excludes authentication, cloud synchronization, bank integration, and online payments. These would require backend infrastructure and are not necessary for the core coursework demonstration.


## Version 1.1 highlights

- Rich six-month sample dataset for a stronger live demo
- Month-over-month spending insight
- Automatic top-category insight
- Improved empty states
- CSV export through the system clipboard for Excel and Google Sheets
