# Week 10 — Campus Event Pro

## 1. Experiment Number
10

## 2. Experiment Title
Campus Event Pro — Smart Campus Event & Finance Management System

## 3. Aim
To complete the existing CampusEvent Finance application as a professional,
integrated campus event and finance management platform.

## 4. Objectives
- Preserve the existing Spring/Flutter finance and student workflow.
- Provide premium responsive dashboard navigation.
- Integrate event, student, registration, finance, transaction, analytics,
  notification, message, RSS, email, GPS, and settings modules.
- Use the existing backend database and report APIs.
- Provide editable and persistent RSS feed sources.
- Clearly separate app-level notifications/messages and mail handoff from
  real external delivery.

## 5. Software Requirements
- Flutter 3.50.3 and Dart
- Spring Boot backend
- Java 17
- Gradle
- Google Chrome
- Android SDK
- MySQL for the production backend or a configured compatible database

## 6. Chrome and Android Status
The build, test, and browser checks below record actual outcomes. Android
runtime testing requires a connected emulator or device.

## 7. Algorithm
1. Authenticate through the existing Spring Security/JWT endpoint.
2. Load students, events, payments, expenses, and classes through the existing
   backend APIs.
3. Present the responsive Campus Event Pro navigation shell.
4. Use stored records to calculate dashboard metrics, finance totals, and
   analytics.
5. Create, edit, archive, or delete supported records through existing APIs.
6. Persist RSS source settings locally and fetch selected feeds through the
   backend proxy on Web or directly on Android.
7. Hand email drafts to a platform email handler and show that delivery is not
   verified.
8. Retrieve location only after platform service and permission checks.

## 8. Procedure
1. Run `flutter pub get`, `flutter test`, and `flutter analyze`.
2. Run backend tests with Java 17.
3. Build the regular Flutter Web output.
4. Serve the Web build locally in Chrome and verify login validation.
5. Run `flutter doctor` and check connected devices.
6. Build the Android debug APK.
7. Record device-runtime limitations honestly.

## 9. Implementation
The existing `my_first_app` remains the single application. The old
finance/student APIs and models are reused. `campus_pro_shell.dart` adds the
responsive navigation, dashboard, analytics, notifications, messages, RSS,
email, and settings pages. Existing event, student, payment, expense, report,
and export pages remain connected to the backend.

The backend adds `/api/rss/fetch`, which validates public HTTP(S) hosts,
blocks private/local addresses, applies timeout and response-size limits, and
returns RSS XML to the Web client.

## 10. Source Code Explanation
- `lib/main.dart` remains the application entry point and now opens
  `CampusProShell` after successful authentication.
- `lib/campus_pro_shell.dart` provides the responsive shell and integrated
  Week 10 modules.
- `lib/finance_store.dart` remains the shared in-memory view of backend
  records and now supports event/payment/expense deletion and expense edits.
- `backend/.../RssProxyController.java` provides secure Web RSS fetching.
- `backend/.../V2__financial_audit_and_student_contacts.sql` was adjusted
  to keep the MySQL migration compatible with the local H2 test runtime.

## 11. Chrome Output
**Status:** Web build passed. The built app was served locally and the login
screen, required-email validation, required-password validation, signup
mode, account creation, and dashboard navigation were verified in Chrome.

The local H2 backend was started and its two Flyway migrations succeeded.
The browser created `browser3.admin@example.edu`, received a JWT, initialized
the backend-backed data, and opened the Campus Event Pro dashboard. The
login validation and successful signup dashboard were captured as genuine
screenshots.

![Chrome login validation](screenshots/chrome-login-validation.png)

![Chrome signup dashboard](screenshots/chrome-signup-dashboard.png)

## 12. Android Output
**Status:** `flutter doctor` reported no issues. `flutter devices` found
Windows, Chrome, and Edge, but no Android emulator or physical device.
`flutter build apk --debug` succeeded after Kotlin incremental compilation
was disabled for this cross-drive Windows workspace.

No Android runtime behavior is claimed.

## 13. Testing Results
- `flutter test`: Passed (4 tests).
- `flutter analyze`: Passed with no issues.
- `flutter build web --debug`: Passed.
- Chrome login validation: Passed.
- Chrome signup and secure dashboard navigation: Passed.
- Browser signup account: `browser3.admin@example.edu`.
- Backend `gradlew test`: Passed.
- H2 local backend startup and Flyway migrations: Passed.
- `flutter doctor`: Passed with no issues.
- `flutter devices`: No Android emulator or device detected.
- `flutter build apk --debug`: Passed.
- Android device runtime test: Not run.

## 14. Conclusion
Week 10 upgrades the existing single Flutter application into Campus Event
Pro while retaining the existing backend-backed student, event, payment,
expense, report, and export workflow. The Flutter tests, analysis, Web build,
backend tests, Chrome validation, and Android APK build passed. Full secure
login/dashboard and Android runtime behavior remain environment-dependent
and are not claimed.
