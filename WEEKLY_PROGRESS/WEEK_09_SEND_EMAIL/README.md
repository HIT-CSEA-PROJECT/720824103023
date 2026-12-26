# Week 9 — Send Email Application

Week 9 continues the CampusEvent Finance application from Week 8. The
dashboard retains the previous login, database/events, layout, notifications,
background-task, location, simulated-message, and RSS sections, and adds
**Email**.

## Email composer

Open **Email**, enter a valid recipient, and optionally add a subject and
message. **Open email app** creates a `mailto:` draft and hands it to a
compatible browser or Android email application. The app does not send the
message itself, and it cannot verify that the user sent it or that it was
delivered. If no email handler accepts the draft, the app displays an error.

## Run and test

From this directory:

```powershell
flutter pub get
flutter run -d chrome
```

Sign in with any username and a password of at least six characters, then
select **Email**. This inherited login is a classroom demo, not account
authentication. Chrome requires a configured mail handler to hand the draft
off; Android similarly requires a compatible email app or intent handler.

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

See [REPORT.md](REPORT.md) for verified platform results and handoff
limitations.
