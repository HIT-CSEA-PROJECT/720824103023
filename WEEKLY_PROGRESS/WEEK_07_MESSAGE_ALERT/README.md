# Week 7 — Message Receiving Alert

Week 7 continues the Week 6 CampusEvent Finance application. The existing
login, events/database, layout lesson, notifications, asynchronous task, and
GPS location sections remain available; **Messages** adds an app-level
incoming-message event and alert.

## Message alert

Open **Messages**, enter a sender and message, and select
**Simulate incoming message**. The app receives the event through a Dart
stream, displays the received message, opens an in-app alert, and attempts a
browser or Android notification using the inherited notification service.

This is explicitly a **simulation**, not SMS reception. Chrome does not
monitor SMS, and this Android project does not request SMS permissions or
read incoming SMS. The system notification is subject to the browser or
Android notification permission; the in-app alert still appears if that
permission is unavailable or denied.

## Run and test

From this directory:

```powershell
flutter pub get
flutter run -d chrome
```

Sign in with any username and a password of at least six characters, then
select **Messages**. The login is a carried-forward classroom demo, not
account authentication.

```powershell
flutter test
flutter analyze
flutter build web --debug
```

After confirming the Web behavior:

```powershell
flutter doctor
flutter build apk --debug
```

See [REPORT.md](REPORT.md) for verified platform results and the Android
device-testing limitation.
