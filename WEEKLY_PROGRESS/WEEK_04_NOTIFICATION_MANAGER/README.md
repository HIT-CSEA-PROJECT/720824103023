# Week 4 — CampusEvent Finance Notification Manager

Week 4 advances the Week 3 CampusEvent Finance snapshot. It retains the demo
login, dashboard, Week 2 layout lesson, and Week 3 event database, then adds a
Notification Manager section for user-created title/message alerts.

## Platform behavior

- **Chrome:** Uses the browser Notifications API through
  `flutter_local_notifications`. The app requests permission only after the
  user presses **Request permission and send**. Chrome site settings may block
  notifications; the app reports that denial instead of claiming an alert was
  delivered.
- **Android:** Creates the **Campus Event Alerts** notification channel and
  requests `POST_NOTIFICATIONS` on Android 13 and newer when the user presses
  the send button.
- These are local notifications initiated by this app. They are not push
  messages, remote alerts, or incoming SMS.

The Week 3 local database remains available and uses a Week 4-specific local
database name. Web records are stored in IndexedDB and Android records in the
app's private support directory. The carried-forward login is a demonstration,
not account authentication.

## Run and test

From this directory:

```powershell
flutter pub get
flutter run -d chrome
```

Sign in with any non-empty username and a password of at least six characters,
open **Notifications**, enter a title and message, and press **Request
permission and send**. Allow notifications in Chrome to test delivery. The
browser-run permission-denial state is also handled explicitly.

```powershell
flutter test
flutter analyze
```

After the Chrome flow:

```powershell
flutter doctor
flutter build apk --debug
```

See [REPORT.md](REPORT.md) for the actual Chrome, Android build, and device-test
results. A successful APK build does not verify Android notification display
on a device.
