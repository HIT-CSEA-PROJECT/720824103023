# Week 3 — CampusEvent Finance Database

Week 3 builds on the Week 2 CampusEvent Finance snapshot. It retains the login,
dashboard, navigation, and layout lesson, then adds persistent event-record
CRUD: create, read, update, and delete campus events.

## Database and storage

This project uses Sembast with one shared record model and repository API:

- Flutter Web stores the database in browser IndexedDB.
- Android stores the database file in the app's private application-support
  directory.

Web and Android use separate local databases; records are not synchronized
between devices or sent to a server. On Web, IndexedDB is scoped to the site
origin, including its port. The login remains a demonstration and is not
authentication. Avoid storing sensitive or real financial information.

## Run in Chrome

From this directory:

```powershell
flutter pub get
flutter run -d chrome
```

Sign in using any non-empty username and a password of at least six characters,
then select **Events** to add and manage event records.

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

The Android database file is private to the application; no additional
permission is required. See [REPORT.md](REPORT.md) for actual platform and
testing status.
