# Experiment 06 — GPS Location

## 1. Experiment Number
06

## 2. Experiment Title
Progressive CampusEvent Finance Update — GPS Location Application

## 3. Aim
To extend the Week 5 CampusEvent Finance snapshot with a foreground location
feature that retrieves and displays coordinates on Chrome and Android.

## 4. Objective
- Preserve the login, layout lesson, event database, notifications, and
  asynchronous task section from earlier weekly snapshots.
- Request location permission only when the user asks for a reading.
- Display latitude, longitude, reported accuracy, and capture time.
- Handle denied or blocked permission, disabled services, timeouts, and other
  location errors visibly.
- Explain the differences between browser geolocation and Android location.
- Avoid requesting background location access.

## 5. Software Requirements
- Flutter SDK and Dart SDK
- Visual Studio Code or Android Studio
- Google Chrome for Web testing
- Android SDK and an emulator or device for Android runtime testing
- `geolocator: ^14.2.0`

## 6. Theory
Geolocation is permission-gated. In Chrome, Flutter uses the browser
Geolocation API, which requires a secure context such as HTTPS or localhost.
The browser and its available location sources determine the returned
position; a browser reading is not necessarily a device GPS fix.

On Android, the geolocator plugin calls platform location services. The app
declares coarse and fine foreground permissions and requests access while the
user is using the app. Android 12 and later can grant approximate location
instead of precise location, so the interface displays the provider-reported
accuracy rather than claiming a guaranteed precision.

## 7. Algorithm
1. The user opens **GPS Location** and taps **Get my location**.
2. Check whether location services are enabled.
3. Check current permission and request it if it is denied or undetermined.
4. If permission remains denied or is blocked, show a clear explanation and
   stop the request.
5. Ask the platform for a high-accuracy current position, with a 20-second
   time limit.
6. On success, display latitude, longitude, accuracy, and local capture time.
7. On service, timeout, permission, or other errors, show the error in the
   location page.

## 8. Procedure
1. Run `flutter pub get` in this Week 6 project.
2. Run `flutter run -d chrome` or serve the Web build from localhost.
3. Sign in to the classroom demo and open **GPS Location**.
4. Allow or deny browser location access and observe the resulting state.
5. Run `flutter test`, `flutter analyze`, and `flutter build web --debug`.
6. Run `flutter doctor` and `flutter build apk --debug`.
7. Install the APK on an Android emulator or device and test permission,
   approximate/precise access, and a current location reading.

## 9. Implementation
Week 6 is an independent project snapshot based on Week 5. The dashboard adds
a **Location** destination. `lib/features/location/location_service.dart`
checks service state and permission through an injectable gateway, and
`GeolocatorLocationGateway` adapts the geolocator plugin's position to the
app's `LocationFix` model. `lib/features/location/location_manager_page.dart`
provides the request button, progress state, result display, and visible error
messages.

The Android manifest declares `ACCESS_COARSE_LOCATION`,
`ACCESS_FINE_LOCATION`, and the inherited notification permission. No
background location permission is declared. The Week 6 local database uses a
separate filename from earlier snapshots.

## 10. Source Code Explanation
- `LocationService.getCurrentLocation` stops when services are unavailable,
  requests permission where appropriate, and refuses to query after denial.
- `GeolocatorLocationGateway` uses `Geolocator.getCurrentPosition` with high
  requested accuracy and a bounded timeout.
- `LocationManagerPage` prevents duplicate requests while loading and shows
  errors rather than substituting a success-shaped value.
- Tests inject a fake `LocationGateway` to check permission, disabled-service,
  and display paths without depending on real device coordinates.
- The dashboard uses bottom navigation on short viewports so the seven
  destinations do not overflow a short NavigationRail.

## 11. Chrome Output
**Status:** Web build and interactive Chrome UI flow verified. The built Web
output was served locally in Chrome; the dashboard login and GPS Location
destination rendered, and a controlled browser geolocation fixture returned
latitude **12.345678**, longitude **76.543210**, and reported accuracy
**±8.5 m**. This was a simulated test response, not a reading from the user's
physical location or GPS hardware.

`flutter build web --debug` succeeded. The direct `flutter run -d chrome`
attempt did not establish its DevTools WebSocket connection and exited with
`AppConnectionException`; the built Web output was therefore used for the
interactive browser verification.

> Screenshot placeholder — add a genuine Chrome screenshot from a permissioned
> browser run. The test coordinates above were controlled fixture data; no
> screenshot has been fabricated or committed.

## 12. Android Output
**Status:** Android debug APK built; no Android runtime or GPS behavior on an
emulator/device is claimed.

`flutter doctor` reported no issues. `flutter build apk --debug` succeeded
after disabling Kotlin incremental compilation in this project to avoid the
observed cross-drive incremental-cache failure between the project on `D:`
and Pub plugin sources on `C:`. `flutter devices` found no Android emulator
or physical device.

> Screenshot placeholder — add a genuine Android emulator/device screenshot
> after installing the APK and testing a location request. No Android
> screenshot has been fabricated.

## 13. Testing Results
- `flutter pub get`: Passed.
- `flutter test`: Passed (16 tests, including permission grant/denial,
  disabled services, location display, inherited features, and short-screen
  navigation).
- `flutter analyze`: Passed with no issues.
- `flutter build web --debug`: Passed.
- Chrome: Dashboard and GPS Location screen verified with controlled browser
  geolocation fixture data.
- `flutter run -d chrome`: Debug WebSocket connection failed; see Chrome
  output notes above.
- `flutter doctor`: Passed with no issues.
- `flutter build apk --debug`: Passed.
- Android emulator/physical-device runtime test: Not run; no Android device
  was available.

## 14. Conclusion
Week 6 extends the CampusEvent Finance app with a permission-aware,
foreground location workflow. The Web build, controlled Chrome UI flow,
automated location tests, static analysis, and Android debug APK build passed.
Chrome debug-service attachment and Android device-level location behavior
remain unverified in this environment.
