# Experiment 02 — CampusEvent Finance: Layout Managers and Event Listeners

## 1. Experiment Number
02

## 2. Experiment Title
Progressive CampusEvent Finance Update — Layout Managers and Event Listeners

## 3. Aim
To extend the Week 1 CampusEvent Finance login and landing-page application
with responsive layout examples and interactive event-driven controls.

## 4. Objective
- Preserve the Week 1 sign-in validation, dashboard, navigation, and logout
  flow in a separate Week 2 runnable snapshot.
- Demonstrate `Row`, `Column`, `Stack`, `Container`, `Expanded`, `GridView`,
  and `ListView`.
- Demonstrate `onPressed`, `onChanged`, `GestureDetector`, and `InkWell`
  interactions.
- Adapt the widget examples for wide and narrow layouts.

## 5. Software Requirements
- Flutter SDK and Dart SDK
- Visual Studio Code or Android Studio
- Google Chrome for web execution
- Android SDK/emulator for optional Android build and device validation

## 6. Theory
Flutter composes user interfaces from widgets. `Row` and `Column` arrange
children on horizontal and vertical axes. `Stack` layers its children,
`Container` decorates or constrains content, and `Expanded` uses remaining
flex space. `GridView` and `ListView` arrange collections of content.

Flutter event callbacks respond to user actions. `TextField.onChanged` can
filter a list as a user types, `onPressed` handles buttons, and `InkWell` and
`GestureDetector` handle taps. State updates rebuild the relevant widgets.
These layout and interaction APIs work on Chrome and Android without
platform-specific permissions.

Week 2 continues the CampusEvent Finance demo from Week 1. Login is still
simulated, and the sample event list remains in memory; no user is
authenticated and no finance records are saved.

## 7. Algorithm
1. Start the app and display the Week 1 login form.
2. Validate the username and password using the existing form rules.
3. On valid demo input, show the finance dashboard and its responsive
   navigation.
4. Open the Layout & Event Listeners section.
5. Display responsive GridView layout examples and sample events in a
   ListView.
6. Filter the sample events when the text field changes.
7. Update the selected event and interaction counts when rows, buttons, and
   the gesture area are tapped.

## 8. Procedure
1. Open this Week 2 project directory.
2. Run `flutter pub get`.
3. Run `flutter run -d chrome`.
4. Sign in with any username and a password of at least six characters.
5. Open **Widgets**, resize the browser, filter the sample events, select an
   event row, and try the button and gesture area.
6. After Chrome validation, check Android tooling with `flutter doctor` and
   build with `flutter build apk --debug`.

## 9. Implementation
The Week 2 project is an independent runnable snapshot derived from the Week 1
CampusEvent Finance application. Its app entry point is `lib/main.dart`. The
dashboard adds a **Widgets** destination; this section contains responsive
layout cards, sample event filtering/selection, and callback examples.
`test/widget_test.dart` checks retained login behavior and the new interactions.

## 10. Source Code Explanation
- `CampusEventApp`, `LoginPage`, and the dashboard navigation carry forward
  Week 1's demo login and landing flow.
- `_LayoutEventLab` owns the temporary sample-event filter, current selection,
  button count, and gesture count.
- `_WeekTwoLayoutCard` and the example widgets demonstrate Row/Column,
  Stack/Container, Expanded, and GridView.
- `_WeekTwoEventList` uses ListView and InkWell to show and select sample
  events.
- `_WeekTwoEventControls` uses TextField.onChanged, a button callback, and
  GestureDetector.onTap to update visible state.

## 11. Chrome Output
**Status:** Chrome browser interaction check passed.

The Week 2 project ran in Google Chrome using Flutter Web Server mode. The
check exercised the inherited demo login, opened the Widgets section, filtered
events with `TextField.onChanged`, tapped an event row, and exercised the
button and gesture counter. A direct `flutter run -d chrome` attempt reached
the Flutter run prompt; the browser-based interaction check was completed
against the web-server run.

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
- `flutter test`: Passed (3 widget tests, including carried-forward login and
  navigation plus Week 2 filtering, event selection, button, and gesture
  callbacks).
- `flutter analyze`: Passed with no issues.
- Chrome: Browser interaction check passed as described above.
- `flutter doctor`: Passed with no issues.
- `flutter build apk --debug`: Passed.
- Android emulator/physical-device interaction: Not run; no Android device was
  available.

## 14. Conclusion
Week 2 carries the Week 1 CampusEvent Finance login and landing-page flow
forward and adds practical responsive layout and event-listener examples in
the same app context. Its sample data and login remain demonstrations only.
