# Experiment 03 — Database Application

## 1. Experiment Number
03

## 2. Experiment Title
Progressive CampusEvent Finance Update — Local Event Database CRUD

## 3. Aim
To extend the Week 2 CampusEvent Finance application with a persistent local
database and forms to create, read, update, and delete campus event records.

## 4. Objective
- Continue the Week 2 login, dashboard, navigation, and layout lesson in a
  separate Week 3 project snapshot.
- Provide validated forms for event name, description, participation fee, and
  event date.
- Insert, list, update, and delete event records.
- Persist data on Chrome and Android using each platform's local storage.
- Surface database startup, read, and write errors rather than silently
  replacing them with temporary data.

## 5. Software Requirements
- Flutter SDK and Dart SDK
- Visual Studio Code or Android Studio
- Google Chrome for initial web testing
- Android SDK/emulator for Android build and device validation
- `sembast` and `sembast_web` packages
- `path_provider` and `path` packages for the Android database file path

## 6. Theory
Sembast is an embedded document database. Its stores hold keyed records and
support asynchronous insert, query, update, and delete operations. The
repository uses the same Sembast record API on every target while selecting a
platform-specific database factory.

On Flutter Web, `sembast_web` stores data in IndexedDB. On Android,
`sembast_io` writes a database file in the app's private application-support
directory. These are local platform stores; no cloud synchronization is
provided. The login is still a demo and does not protect or authenticate
database access.

## 7. Algorithm
1. Open the platform-specific local database at app startup.
2. Show a loading state while opening, or an explicit error if it fails.
3. Keep the connected database for the app session and pass it to the event
   repository.
4. Read saved events when the Events section opens.
5. Validate the add/edit form and insert a new record or update the selected
   record.
6. Confirm deletion before removing the selected database record.
7. Reload records after successful mutations and show read/write errors
   explicitly.

## 8. Procedure
1. Open this Week 3 project directory.
2. Run `flutter pub get`.
3. Run `flutter run -d chrome`.
4. Sign in, open **Events**, add a valid event, edit it, delete it, and reload
   the page to verify IndexedDB persistence on the same origin.
5. Run `flutter doctor` and `flutter build apk --debug`.
6. If an Android emulator or device is available, install/run the app and
   verify that its local event records remain after restarting the app.

## 9. Implementation
The Week 3 app starts from the Week 2 CampusEvent Finance snapshot and adds a
database-backed Events section. `lib/data/local_database.dart` selects the Web
IndexedDB factory or Android file factory. `lib/data/event_repository.dart`
implements the event record model and CRUD access. The add/edit/delete UI is
in `lib/features/events/event_manager_page.dart`.

## 10. Source Code Explanation
- `_DatabaseBootstrap` waits for database initialization and renders loading,
  failure, or app states explicitly.
- `_CampusEventShell` keeps the Week 2 demo login flow and provides the
  database connection to the dashboard.
- `openCampusEventDatabase` uses `databaseFactoryWeb` on Web and
  `databaseFactoryIo` with the app support directory on Android.
- `CampusEventRepository` serializes event fields and supports insert, sorted
  read, update, and delete operations.
- `EventManagerPage` reloads database records after successful writes and
  displays errors in the interface.
- `_EventFormDialog` validates event name and fee and provides date selection.

## 11. Chrome Output
**Status:** Chrome CRUD and IndexedDB reload persistence verified using Flutter
Web Server mode.

The app opened in Chrome, a campus event record was created, the page was
reloaded, and the same record appeared after signing in again. The temporary
verification record was then deleted. The direct `flutter run -d chrome`
attempt failed to attach Flutter's debug service with an
`AppConnectionException`/WebSocket error, so the interactive test was run
against `flutter run -d web-server`.

> Screenshot placeholder — add a genuine Chrome screenshot after running the
> database app. No screenshot has been fabricated.

## 12. Android Output
**Status:** Android debug APK built; no emulator or physical-device run is
claimed.

`flutter doctor` reported no issues, and `flutter build apk --debug`
successfully produced `build/app/outputs/flutter-apk/app-debug.apk`. The
available device list contained Windows, Chrome, and Edge, but no Android
emulator/device.

> Screenshot placeholder — add a genuine Android emulator/device screenshot
> only after running the database app on that platform. No screenshot has been
> fabricated.

## 13. Testing Results
- `flutter pub get`: Passed.
- Widget and repository tests: Passed (4 tests covering login validation,
  Week 2 continuity, event form validation, CRUD, record reload, and database
  reopen).
- `flutter analyze`: Passed with no issues.
- Chrome: CRUD and reload persistence verified as described above.
- `flutter doctor`: Passed with no issues.
- `flutter build apk --debug`: Passed.
- Android emulator/physical-device persistence check: Not run; no Android
  device was available.

## 14. Conclusion
Week 3 adds persistent event CRUD to the progressive CampusEvent Finance
application. Sembast provides a shared data model/API while using IndexedDB
for Web and a private app file for Android. Platform behavior will be reported
only after each target has actually been checked.
