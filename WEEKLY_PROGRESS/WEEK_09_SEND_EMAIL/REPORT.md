# Experiment 09 — Send Email Application

## 1. Experiment Number
09

## 2. Experiment Title
Progressive CampusEvent Finance Update — Email Composer

## 3. Aim
To continue the CampusEvent Finance application with a validated email
composition form and platform-compatible `mailto:` handoff.

## 4. Objective
- Preserve all previous CampusEvent Finance dashboard features.
- Collect a recipient, optional subject, and optional message body.
- Validate the recipient address.
- Build a correctly encoded `mailto:` URI.
- Hand the draft to a browser email handler or Android email application.
- Clearly distinguish handing off a draft from sending or delivering email.

## 5. Software Requirements
- Flutter SDK and Dart SDK
- Visual Studio Code or Android Studio
- Google Chrome for Web testing
- Android SDK and an emulator or device for Android runtime testing
- `url_launcher` Flutter package

## 6. Theory
The `mailto:` URI scheme asks the platform to open a configured email
handler with a draft. It does not transmit the message. The user may edit or
discard the draft, the platform may have no handler, and the app cannot
confirm that the user sent the message or that it was delivered.

The same Flutter interface is used on Web and Android. `url_launcher`
delegates the URI to the browser or Android platform, where a compatible
handler must be configured.

## 7. Algorithm
1. Select **Email** from the inherited dashboard.
2. Validate that the recipient is present and matches the app's email
   address format.
3. Build a `mailto:` URI with the recipient and any non-empty subject/body.
4. Ask the platform to open its email composer.
5. Show a handoff confirmation only when the platform reports success; state
   explicitly that the message has not been sent or delivered by the app.
6. If the platform rejects or throws during handoff, show the error and keep
   the draft available.

## 8. Procedure
1. Run `flutter pub get` in this Week 9 project.
2. Run `flutter run -d chrome` or serve the Web build from localhost.
3. Sign in to the classroom demo and select **Email**.
4. Submit an empty and malformed recipient to verify validation.
5. Enter a recipient, subject, and message, then open the email app.
6. Verify the draft handoff only if a compatible mail handler is configured.
7. Run `flutter test`, `flutter analyze`, and `flutter build web --debug`.
8. After Chrome verification, run `flutter doctor` and
   `flutter build apk --debug`.
9. If an Android device is available, check the handoff to an installed mail
   application; do not treat APK creation as a device runtime test.

## 9. Implementation
Week 9 is a runnable snapshot of Week 8's CampusEvent Finance application,
extended rather than replaced. The dashboard adds **Email** while retaining
the prior sections. The Week 9 local database uses a separate database
name.

- `lib/features/email/email_composer_page.dart` validates the recipient,
  builds a `mailto:` draft, invokes `url_launcher`, and reports the result.
- Android keeps the inherited app permissions; no email-sending permission
  or backend is added.
- `test/email_composer_test.dart` verifies validation, URI parameters,
  success messaging, and missing-handler errors.

The platform handoff is not an email transmission or delivery receipt.

## 10. Source Code Explanation
- The recipient field uses an email-address keyboard and a validator before
  any platform handoff.
- Subject and body are optional and encoded through `Uri.queryParameters`.
- `LaunchMode.platformDefault` delegates to the available platform handler.
- The result UI distinguishes a successful handoff from actual sending and
  delivery, which this application does not perform.
- All prior project features, including the Week 8 RSS reader, remain
  reachable in this dependent snapshot.

## 11. Chrome Output
**Status:** Web build and interactive Chrome composer flow verified by
serving the built Web output locally. The inherited login completed; an
empty recipient was rejected with a validation message. With a valid
recipient, subject, and body, the `mailto:` handoff returned success and the
app displayed its draft-handoff notice. The external mail application and
message delivery were not independently verified.

> Screenshot placeholder — add a genuine Chrome screenshot of the composer
> and validation/handoff result after interactive testing. No screenshot is
> fabricated.

## 12. Android Output
**Status:** `flutter doctor` passed with no issues. `flutter devices` found
Windows, Chrome, and Edge, but no Android emulator or physical device. The
Android debug APK built successfully. No Android runtime result is claimed.

> Screenshot placeholder — add a genuine Android emulator/device screenshot
> after runtime testing. An APK build alone is not an Android runtime test.
> No screenshot is fabricated.

## 13. Testing Results
- `flutter pub get`: Passed.
- `flutter test`: Passed (27 tests).
- `flutter analyze`: Passed with no issues.
- `flutter build web --debug`: Passed.
- Chrome recipient validation and `mailto:` handoff status: Verified in the
  local browser; external email app and delivery not verified.
- `flutter doctor`: Passed with no issues.
- `flutter devices`: No Android emulator or physical device detected.
- `flutter build apk --debug`: Passed.
- Android emulator/physical-device runtime test: Not run.

## 14. Conclusion
Week 9 extends the CampusEvent Finance app with a validated email draft
composer. It delegates to a configured platform handler instead of sending
email directly; no delivery is claimed. The automated tests, analysis, Web
build, Chrome validation/handoff flow, and Android debug APK build passed.
Android device runtime behavior is unverified because no device was detected.
