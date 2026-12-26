# Experiment 04 — Notification Manager

## 1. Experiment Number
04

## 2. Experiment Title
Progressive CampusEvent Finance Update — Browser and Android Notifications

## 3. Aim
To extend the Week 3 CampusEvent Finance application with a form that creates
notifications using the browser notification API on Chrome and native local
notifications on Android.

## 4. Objective
- Continue the login, dashboard, layout lesson, and persistent event database
  from the earlier weekly snapshots.
- Accept and validate a notification title and message.
- Request browser notification permission only in response to the send action.
- Create an Android notification channel and request Android 13+ notification
  permission when the user sends an alert.
- Display permission and notification errors clearly.
- Distinguish browser notifications from Android notifications and from push
  messaging or SMS.

## 5. Software Requirements
- Flutter SDK and Dart SDK
- Visual Studio Code or Android Studio
- Google Chrome for initial web testing
- Android SDK and an emulator or device for Android runtime testing
- `flutter_local_notifications`
- Sembast local database packages carried forward from Week 3

## 6. Theory
Flutter can use a federated notification plugin to call platform notification
APIs from shared Dart code. On Chrome, the browser Notifications API requires
site permission and permission prompts must follow a user interaction. On
Android, notifications are associated with a channel; Android 13 and newer
also require runtime `POST_NOTIFICATIONS` permission.

This exercise shows local notifications created by an explicit app action. It
does not implement a push provider, background message receiver, or SMS
receiver. Browser permission and notification presentation are controlled by
Chrome, and Android presentation is controlled by the operating system and
channel settings.

## 7. Algorithm
1. Initialize the notification plugin when the Notification Manager section is
   opened, without displaying a permission prompt.
2. On Android, create the Campus Event Alerts notification channel.
3. Validate that the title and message are not blank.
4. On the user's send action, request browser or Android notification
   permission if necessary.
5. If permission is denied, show an actionable error and do not claim delivery.
6. If permission is granted, show a local notification using the selected
   platform implementation and report the attempted delivery target.

## 8. Procedure
1. Run `flutter pub get` in this Week 4 project.
2. Run `flutter run -d chrome` and sign in to the demo app.
3. Open **Notifications**, enter a title/message, and use the send button to
   trigger the browser permission flow and notification.
4. Run `flutter test` and `flutter analyze`.
5. Run `flutter doctor` and `flutter build apk --debug`.
6. Install the APK on an Android emulator or device, grant permission, and
   confirm channel behavior before recording Android runtime results.

## 9. Implementation
The Week 4 project is an independent snapshot copied forward from Week 3.
`lib/features/notifications/notification_service.dart` contains the platform
notification setup, permission handling, channel, and show call.
`lib/features/notifications/notification_manager_page.dart` provides the
validated form and visible success/error states. The dashboard adds the
Notifications destination and retains the earlier finance, layout, and
database sections.

## 10. Source Code Explanation
- `NotificationService.initialize` initializes the plugin and creates the
  Android notification channel without prompting for permission.
- `NotificationService.showNotification` requests permission after the
  send-button action, rejects denied permission with an explicit error, then
  calls the plugin with platform-specific notification details.
- `NotificationManagerPage` validates both fields, prevents duplicate sends,
  and renders initialization, permission, and delivery errors.
- Android declares `POST_NOTIFICATIONS`; the Gradle setup enables the
  notification plugin's required desugaring and compile SDK configuration.
- `lib/data/local_database.dart` keeps the event database behavior from Week 3
  while giving this separate snapshot its own database name.

## 11. Chrome Output
**Status:** Flutter Web debug build succeeded and the built app was opened in
Chrome for interactive verification. The login and dashboard rendered, and
the Notifications section and title/message form were reachable. Submitting
the form caused Chrome to deny notification permission in this test context;
the application displayed the permission-denied error and did not claim that a
notification was delivered.

`flutter build web --debug` completed successfully. The direct
`flutter run -d chrome` attempt remained waiting for Flutter's debug-service
connection, so the built Web output was served locally and tested in Chrome.
The Web build itself and the app's permission-denial flow were verified; a
successful browser notification display could not be verified without Chrome
granting site permission.

> Screenshot placeholder — add a genuine Chrome screenshot after granting
> site notification permission and displaying an alert. No screenshot has
> been fabricated.

## 12. Android Output
**Status:** Android debug APK built; no emulator or physical-device notification
run is claimed.

`flutter doctor` reported no issues, and `flutter build apk --debug`
successfully produced `build/app/outputs/flutter-apk/app-debug.apk`. The
connected-device list contained Windows, Chrome, and Edge, but no Android
emulator/device.

> Screenshot placeholder — add a genuine Android emulator/device screenshot
> only after running the app and viewing its notification on that platform.
> No screenshot has been fabricated.

## 13. Testing Results
- `flutter pub get`: Passed.
- `flutter test`: Passed (5 tests covering notification form validation and
  service invocation, login validation, event CRUD/reopen behavior, and Week 2
  layout continuity).
- `flutter analyze`: Passed with no issues.
- `flutter build web --debug`: Passed.
- Chrome: App loaded and form validation/navigation were exercised; permission
  denial was visible. Successful browser notification display was not
  verified because permission was denied.
- `flutter doctor`: Passed with no issues.
- `flutter build apk --debug`: Passed.
- Android notification display on an emulator/physical device: Not run; no
  Android device was available.

## 14. Conclusion
Week 4 adds a shared notification workflow while retaining the progressive
CampusEvent Finance application. The Chrome permission-denial path and Android
APK build were verified. Successful Chrome notification delivery and
Android device-level notification behavior remain unverified and are reported
as such.
