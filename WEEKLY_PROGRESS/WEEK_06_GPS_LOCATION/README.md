# Week 6 — GPS Location

Week 6 advances the Week 5 CampusEvent Finance snapshot with a one-time
foreground location request. Login, layout lessons, event records,
notifications, and asynchronous tasks remain available.

## Location feature

Open **GPS Location** from the dashboard and select **Get my location**. The
app checks location-service availability, requests permission when needed,
and shows latitude, longitude, reported accuracy, and capture time. Denial,
blocked permissions, disabled services, timeouts, and other request errors are
shown in the page.

- **Chrome:** Uses the browser Geolocation API. Run from `localhost` or HTTPS
  and allow the site to use location. The browser may report an approximate
  position; it is not a guarantee of GPS hardware coordinates.
- **Android:** Uses the platform location provider with foreground coarse and
  fine permissions. Android may provide approximate location even when
  precise access is requested. This project does not request background
  location access.

## Run and test

From this directory:

```powershell
flutter pub get
flutter run -d chrome
```

Sign in with any username and a password of at least six characters, then
select **GPS Location**. The login is a carried-forward classroom demo, not
account authentication.

```powershell
flutter test
flutter analyze
flutter build web --debug
```

After confirming the Web behavior:

```powershell
flutter doctor
flutter build apk --debug
```

See [REPORT.md](REPORT.md) for verified platform results, the Chrome debug
connection limitation, and Android device-testing status.
