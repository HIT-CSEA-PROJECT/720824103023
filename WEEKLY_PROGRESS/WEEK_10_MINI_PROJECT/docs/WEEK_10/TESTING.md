# Week 10 Testing

Run the Flutter checks from `my_first_app`:

```powershell
flutter pub get
flutter test
flutter analyze
flutter build web --debug
flutter doctor
flutter build apk --debug
```

Run backend tests:

```powershell
cd backend
.\gradlew.bat test
```

The backend test toolchain now uses Java 17, matching the available JDK.

## Actual limitations

- Chrome login validation was checked interactively and captured in
  `screenshots/chrome-login-validation.png`.
- Chrome signup was checked interactively with a fresh local H2 backend.
  A new account was created, a JWT was returned, and the dashboard opened.
- The signup dashboard screenshot is
  `screenshots/chrome-signup-dashboard.png`.
- Android runtime behavior requires an emulator or physical device.
- Browser RSS requests depend on the Spring backend being reachable and
  CORS/origin configuration being correct.
- SMS reception is not implemented; message alerts are app-level simulations.
- Email is handed to a platform email app and delivery is not verified.
- Android GPS requires a device/emulator and permission.
