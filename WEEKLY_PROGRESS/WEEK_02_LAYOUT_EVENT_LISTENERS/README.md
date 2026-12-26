# Week 2 — CampusEvent Finance: Layouts and Event Listeners

Week 2 is the next runnable CampusEvent Finance snapshot after Week 1. It
retains the validated demo login, landing page, navigation, and logout, then
adds a responsive Layout & Event Listeners section using the same finance-app
context.

The new section demonstrates `Row`, `Column`, `Stack`, `Container`, `Expanded`,
`GridView`, `ListView`, `InkWell`, `GestureDetector`, `onPressed`, and
`TextField.onChanged`. Its event records are sample, in-memory examples; they
are not connected to the existing backend and are not persisted. Week 3 is
planned to build on this project with database persistence.

## Run in Chrome

From this directory:

```powershell
flutter pub get
flutter run -d chrome
```

Sign in with any non-empty username and a password of at least six characters.
Open **Widgets** from the navigation to explore the layout and interaction
examples. The sign-in is still a local demo, not account authentication.

## Test

```powershell
flutter test
flutter analyze
```

## Android

After confirming the Chrome behavior:

```powershell
flutter doctor
flutter build apk --debug
```

No platform permissions or native code are required for Week 2. See
[REPORT.md](REPORT.md) for actual run status, test results, and limitations.
