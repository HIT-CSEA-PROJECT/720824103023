# MAD Project — Weekly Flutter Practical Exercises

This folder contains ten runnable Flutter project snapshots based on the
requested MAD syllabus. Week 1 establishes CampusEvent Finance; each
subsequent week's project carries forward the previous snapshot and adds that
week's practical exercise. The folders can be run separately, but the
applications are progressive updates rather than unrelated projects.
Development and Chrome checks come first; Android preparation/build checks
follow after that week's Web flow is verified.

## Weekly projects

| Week | Exercise | Project folder | Status |
|---|---|---|---|
| 01 | Login and Landing Page | [WEEK_01_LOGIN_LANDING_PAGE](WEEK_01_LOGIN_LANDING_PAGE/README.md) | Chrome verified; Android APK built (device run pending) |
| 02 | Layout Managers and Event Listeners | [WEEK_02_LAYOUT_EVENT_LISTENERS](WEEK_02_LAYOUT_EVENT_LISTENERS/README.md) | Chrome verified; Android APK built (device run pending) |
| 03 | Database Application | [WEEK_03_DATABASE](WEEK_03_DATABASE/README.md) | Chrome CRUD/persistence verified; Android APK built (device run pending) |
| 04 | Notification Manager | [WEEK_04_NOTIFICATION_MANAGER](WEEK_04_NOTIFICATION_MANAGER/README.md) | Chrome web build and permission-denial flow verified; Android APK built (device notification test pending) |
| 05 | Multi-threading | [WEEK_05_MULTITHREADING](WEEK_05_MULTITHREADING/README.md) | Chrome progress/result verified; Android APK built (device run pending) |
| 06 | GPS Location Application | [WEEK_06_GPS_LOCATION](WEEK_06_GPS_LOCATION/README.md) | Chrome UI verified; Android APK built (device location test pending) |
| 07 | Message Receiving Alert | [WEEK_07_MESSAGE_ALERT](WEEK_07_MESSAGE_ALERT/README.md) | Chrome simulated-message alert verified; Android APK built (device notification test pending) |
| 08 | RSS Feed Application | [WEEK_08_RSS_FEED](WEEK_08_RSS_FEED/README.md) | Chrome feed/retry verified; Android APK built (device run pending) |
| 09 | Send Email Application | [WEEK_09_SEND_EMAIL](WEEK_09_SEND_EMAIL/README.md) | Chrome composer/handoff verified; Android APK built (device run pending) |
| 10 | Campus Event Pro mini project | [WEEK_10_MINI_PROJECT](WEEK_10_MINI_PROJECT/README.md) | Flutter/Web verified; Android APK built; device runtime pending |

## Run a week

Change to that week's project folder and run:

```powershell
flutter pub get
flutter run -d chrome
```

After confirming the web behavior, check Android tooling and build:

```powershell
flutter doctor
flutter build apk --debug
```

Each project README provides its own run and limitation notes. Each
`REPORT.md` records real validation outcomes and includes clearly labeled
screenshot placeholders until genuine platform screenshots are available.

## Week 10 project basis

The existing project in the workspace is CampusEvent Finance, a finance
department workflow for student/class management, campus events, participation
fees, payment recording, expenses, and summaries. Week 10 will build on this
domain and inspect the existing Flutter client and backend before deciding
which integration can be run and verified.
