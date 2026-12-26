# Week 8 — RSS Feed Application

Week 8 continues the CampusEvent Finance application from Week 7. The
dashboard retains its login, events/database, layout lesson, notifications,
background-task, location, and simulated-message sections, and adds **RSS
Feed**.

## RSS reader

The reader fetches the Hacker News front-page RSS feed, parses story titles,
descriptions, publication dates, and links, and provides loading, refresh,
empty, and error states. Selecting **Open article** hands a validated HTTP(S)
link to the browser or a compatible Android application; the app does not
claim that an article was opened if the platform cannot launch it.

Chrome uses the public `cors.dev` proxy because the feed origin does not
provide browser CORS access. This adds an external service dependency: its
availability and request limits are outside this project’s control. Android
requests the HTTPS feed directly. Feed failures, including proxy/network
failures, are shown in the reader with a retry option.

## Run and test

From this directory:

```powershell
flutter pub get
flutter run -d chrome
```

Sign in with any username and a password of at least six characters, then
select **RSS Feed**. This inherited login is a classroom demo, not account
authentication.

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

See [REPORT.md](REPORT.md) for verified platform results, CORS limitations,
and Android device-testing status.
