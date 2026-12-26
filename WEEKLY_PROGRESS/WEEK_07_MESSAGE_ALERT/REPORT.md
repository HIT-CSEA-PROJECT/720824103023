# Experiment 07 — Message Receiving Alert

## 1. Experiment Number
07

## 2. Experiment Title
Progressive CampusEvent Finance Update — Message Receiving Alert

## 3. Aim
To continue the Week 6 CampusEvent Finance application with a message event
receiver that displays an incoming message and triggers in-app and
permission-gated platform alerts.

## 4. Objective
- Preserve the login, layout lesson, local event database, notifications,
  asynchronous task, and GPS location features from the prior snapshot.
- Demonstrate a message-receiving event with a simulated app-level stream.
- Validate the sender and message body.
- Display the received message and an in-app alert.
- Attempt a Chrome browser or Android notification through the existing
  notification service and report permission failures clearly.
- Make no claim of real SMS reception and request no SMS permissions.

## 5. Software Requirements
- Flutter SDK and Dart SDK
- Visual Studio Code or Android Studio
- Google Chrome for Web testing
- Android SDK and an emulator or device for Android runtime testing
- `flutter_local_notifications: ^23.2.0`

## 6. Theory
Dart streams deliver asynchronous events from a producer to a listener. The
Week 7 receiver emits a simulated incoming-message event; the page subscribes
to that stream, updates its visible message state, and opens an in-app alert.
The existing notification service can additionally request permission and
show a local/browser notification.

This project does not access SMS. Real Android SMS reception is subject to
platform permission and distribution restrictions and is not implemented.
Chrome has no SMS receiver. The app therefore labels its message action as a
simulation on both platforms.

## 7. Algorithm
1. Open **Messages** and validate the sender and message body.
2. Emit a simulated `IncomingMessage` event on the app-level stream.
3. The page receives the event and stores it in the current screen state.
4. Open an in-app alert containing the sender and message.
5. Attempt a browser or Android notification through the inherited service.
6. If notification permission or service initialization fails, display that
   failure without suppressing the in-app alert.

## 8. Procedure
1. Run `flutter pub get` in this Week 7 project.
2. Run `flutter run -d chrome` or serve the Web build from localhost.
3. Sign in to the classroom demo and open **Messages**.
4. Enter a sender and message; submit empty fields once to observe validation.
5. Simulate an incoming message and inspect the in-app alert and retained
   message.
6. Allow or deny browser notification permission and observe the platform
   notification result.
7. Run `flutter test`, `flutter analyze`, and `flutter build web --debug`.
8. Run `flutter doctor` and `flutter build apk --debug`.
9. Install on an Android device and verify the simulated message event and
   notification-permission behavior. Do not treat this as an SMS test.

## 9. Implementation
Week 7 is the next runnable CampusEvent Finance snapshot, copied forward from
Week 6 and extended rather than replaced by an unrelated application. The
dashboard retains its earlier destinations and adds **Messages**.
`lib/features/messages/message_receiver.dart` emits typed, simulated
`IncomingMessage` events on a Dart stream.
`lib/features/messages/message_alert_page.dart` validates input, listens for
events, displays the message and in-app dialog, and calls the inherited
notification service. The Week 7 database filename is separate from previous
snapshots.

Android retains the existing location and notification permissions, including
`POST_NOTIFICATIONS`. It does not declare `READ_SMS` or `RECEIVE_SMS`.

## 10. Source Code Explanation
- `SimulatedMessageReceiver` publishes incoming events on a broadcast stream;
  it does not connect to SMS, a server, or a push provider.
- `MessageAlertPage` subscribes while visible and cancels its subscription
  when disposed.
- The form rejects empty sender or message values before it emits an event.
- The received message remains visible after the alert is dismissed.
- Platform notification errors are surfaced in the page while preserving the
  in-app message alert.
- The existing navigation and Week 1–6 feature implementations remain in the
  Week 7 project.

## 11. Chrome Output
**Status:** Web build and interactive Chrome message flow verified. The built
Web output was served locally in Chrome. A controlled message event displayed
the sender and body, opened the in-app alert, and retained the received
message. Browser notification permission was denied in the controlled test;
the app displayed the notification failure and kept the in-app alert/message
available. No SMS or real external message was received.

`flutter build web --debug` succeeded.

> Screenshot placeholder — add a genuine Chrome screenshot of a simulated
> message alert. No screenshot has been fabricated or committed.

## 12. Android Output
**Status:** Android debug APK built; no Android runtime or SMS behavior on an
emulator/device is claimed.

`flutter doctor` reported no issues and `flutter build apk --debug` succeeded.
No Android emulator or physical device was available. The project reuses the
Week 4 notification channel and requests notification permission only through
the notification service. Kotlin incremental compilation is disabled for this
Windows workspace because plugin sources and the project reside on different
drive roots. The app does not request SMS permissions.

> Screenshot placeholder — add a genuine Android emulator/device screenshot
> of the simulated message and notification result after runtime testing. No
> Android screenshot has been fabricated.

## 13. Testing Results
- `flutter pub get`: Passed.
- `flutter test`: Passed (17 tests, covering carried-forward functionality,
  message form validation, simulated event delivery, in-app alert, and
  notification-service integration).
- `flutter analyze`: Passed with no issues.
- `flutter build web --debug`: Passed.
- Chrome: Simulated event, alert, retained message, and browser-notification
  denial handling verified.
- `flutter doctor`: Passed with no issues.
- `flutter build apk --debug`: Passed.
- Android emulator/physical-device runtime test: Not run; no Android device
  was available.
- Real SMS reception: Not implemented or claimed.

## 14. Conclusion
Week 7 extends the existing CampusEvent Finance workflow with a simulated
message receiver, in-app alert, and permission-gated browser/Android
notification attempt. The Chrome flow, automated tests, static analysis, and
Android APK build passed. Android device notification behavior remains
unverified, and the exercise does not implement SMS reception.
