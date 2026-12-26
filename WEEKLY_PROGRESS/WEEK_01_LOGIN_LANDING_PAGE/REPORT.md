# Experiment 01 — Login and Landing Page

## 1. Experiment Number
01

## 2. Experiment Title
Login and Landing Page using Flutter

## 3. Aim
To create a responsive sign-in screen and a navigable landing page using
Flutter widgets.

## 4. Objective
- Collect a username and password using form fields.
- Validate required input and a minimum password length.
- Navigate to a home page after demo sign-in.
- Navigate between landing-page sections and log out.
- Keep the same Flutter implementation usable on Chrome and Android.

## 5. Software Requirements
- Flutter SDK and Dart SDK
- Visual Studio Code or Android Studio
- Google Chrome for the first platform run
- Android SDK/emulator for optional Android build and device validation

## 6. Theory
Flutter builds interfaces from composable widgets. `Form` and
`TextFormField.validator` provide input validation, while application state
selects the login or dashboard screen. `NavigationBar` is used on narrow
layouts and `NavigationRail` on wider layouts. The UI adapts to available
width rather than maintaining separate web and mobile applications.

This exercise uses a local demonstration sign-in only. It does not authenticate
users, store credentials, or connect to a backend.

## 7. Algorithm
1. Start the Flutter application and show the login form.
2. Read username and password input.
3. Validate that the username is not blank and password contains at least six
   characters.
4. If validation fails, show the relevant field error and remain on the form.
5. If validation passes, show the landing page and greet the entered username.
6. Let the user switch between Overview, Events, and Payments.
7. On logout, clear the in-memory username and return to the login form.

## 8. Procedure
1. Open this independent Flutter project.
2. Run `flutter pub get`.
3. Run `flutter run -d chrome` and test blank/short inputs, a valid demo sign-in,
   section navigation, and logout.
4. Only after Chrome validation, run `flutter doctor` and
   `flutter build apk --debug`.
5. Capture real screenshots from each platform that is actually run.

## 9. Implementation
The application is implemented in `lib/main.dart`. It contains a responsive
login view, a stateful top-level sign-in/logout flow, and a dashboard with
adaptive navigation. The validation and navigation flow is covered in
`test/widget_test.dart`.

## 10. Source Code Explanation
- `CampusEventApp` owns the temporary signed-in username and selects the login
  or dashboard screen.
- `LoginPage` owns the form controllers, checks input, and reports a valid
  demo sign-in to its parent.
- `_LoginCard` presents labeled username/password fields, inline validation,
  password visibility control, and the demo-only notice.
- `DashboardPage` changes between Overview, Events, and Payments and exposes
  logout.
- `_SectionPlaceholder` clearly states that later exercise features and live
  finance records are not implemented in Week 1.

## 11. Chrome Output
**Status:** Chrome browser smoke test passed using Flutter Web Server mode.

The app was served with `flutter run -d web-server` and opened in Google
Chrome. The browser check confirmed empty-username validation, demo sign-in,
Payments navigation, and logout. A direct `flutter run -d chrome` attempt
failed to attach the Dart debug connection (`AppConnectionException` /
WebSocket connection error), so that command is not reported as successful.

> Screenshot placeholder — add a genuine Chrome screenshot after running the
> app. No screenshot has been fabricated.

## 12. Android Output
**Status:** Android debug APK built; no emulator or physical-device run is
claimed.

`flutter doctor` reported no issues, and `flutter build apk --debug`
successfully produced `build/app/outputs/flutter-apk/app-debug.apk`. The
available device list contained Windows, Chrome, and Edge, but no Android
emulator/device.

> Screenshot placeholder — add a genuine Android emulator/device screenshot
> only after running the app on that platform. No screenshot has been
> fabricated.

## 13. Testing Results
- `flutter pub get`: Passed.
- `flutter test`: Passed (2 widget tests, including validation, navigation,
  and logout flows).
- `flutter analyze`: Passed with no issues.
- Chrome: Browser smoke test passed using Flutter Web Server mode; direct
  Chrome debug attachment failed as described above.
- `flutter doctor`: Passed with no issues.
- `flutter build apk --debug`: Passed.
- Android emulator/physical-device interaction: Not run; no Android device was
  available.

## 14. Conclusion
The Week 1 implementation demonstrates a responsive validated sign-in flow,
landing page navigation, and logout. The sign-in is deliberately labeled as a
local demo and must not be treated as secure authentication.
