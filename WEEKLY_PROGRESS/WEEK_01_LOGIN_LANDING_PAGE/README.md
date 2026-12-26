# Week 1 — Login and Landing Page

Responsive Flutter demo for the CampusEvent Finance workflow. It demonstrates
username/password validation, a login-to-home transition, section navigation,
and logout on both Flutter Web and Android.

## Important demo limitation

This exercise has no authentication service. Any non-empty username and
password with at least six characters opens the sample landing page. The form
does not verify an identity, and no credentials are saved. Do not enter real
credentials or sensitive information.

## Run in Chrome

From this directory:

```powershell
flutter pub get
flutter run -d chrome
```

## Test

```powershell
flutter test
flutter analyze
```

## Android

After confirming the Chrome flow:

```powershell
flutter doctor
flutter build apk --debug
```

An Android SDK is required for the APK build. No platform-specific permissions
are needed for this week.

See [REPORT.md](REPORT.md) for the experiment write-up and actual test status.
