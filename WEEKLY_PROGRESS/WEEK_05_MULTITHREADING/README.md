# Week 5 — CampusEvent Finance Multi-threading

Week 5 advances the Week 4 CampusEvent Finance snapshot. The existing login,
layout lesson, local event database, and notification manager remain available.
The new **Tasks** section runs a checksum workload and reports its progress,
result, and elapsed time.

## Web and Android execution

- **Chrome:** The task is divided into small synchronous batches and yields
  between batches with `Future`/`async`/`await`. Flutter's `compute` on Web
  does not move the work to a background worker thread, so the app does not
  describe this mode as an isolate.
- **Android:** Each batch is run with `compute`, which executes the
  CPU-intensive callback in a background isolate. Progress is reported between
  completed batches.

The checksum is demonstration work only; it is not a financial calculation.
The prior week's browser/Android notification behavior and database remain
separate features.

## Run and test

From this directory:

```powershell
flutter pub get
flutter run -d chrome
```

Sign in using any non-empty username and a password of at least six characters,
open **Tasks**, and start the background task. The UI shows progress while the
work runs.

```powershell
flutter test
flutter analyze
```

After confirming the Web behavior:

```powershell
flutter doctor
flutter build apk --debug
```

See [REPORT.md](REPORT.md) for verified platform/build status and the Android
device limitation.
