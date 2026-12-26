# Experiment 05 — Multi-threading

## 1. Experiment Number
05

## 2. Experiment Title
Progressive CampusEvent Finance Update — Asynchronous and Background Processing

## 3. Aim
To extend the Week 4 CampusEvent Finance application with a long-running CPU
task that reports progress while keeping the interface responsive on Chrome
and Android.

## 4. Objective
- Preserve the login, layout lesson, event database, and notification manager
  from earlier weekly snapshots.
- Use Dart `Future`, `async`, and `await` to coordinate background work.
- Use `compute` worker isolates for CPU-intensive batches on Android.
- Use small event-loop batches with yields on Web, where `compute` does not
  move work to a worker thread.
- Display progress, elapsed time, and a deterministic task result.
- Explain the platform difference accurately.

## 5. Software Requirements
- Flutter SDK and Dart SDK
- Visual Studio Code or Android Studio
- Google Chrome for Web testing
- Android SDK and an emulator or device for Android runtime testing
- `compute` from Flutter foundation; no additional package is required

## 6. Theory
`Future` represents work that completes asynchronously, and `async`/`await`
lets the UI start and observe that work without synchronously waiting on it.
On Android, `compute` runs the top-level CPU callback in a background isolate.
Each completed batch can send its progress back to the UI isolate.

Flutter Web does not run `compute` on a worker thread. This app instead
processes bounded batches on the browser event loop and yields between them so
the browser can render frames and respond to input. This avoids claiming that
the Web version is multithreaded.

## 7. Algorithm
1. Select the execution strategy for the current platform.
2. Divide the requested checksum workload into batches.
3. On Android, await each batch through `compute` in a background isolate.
4. On Web, calculate each batch on the event loop, then yield before the next
   batch.
5. Add each batch checksum and update the completed-iteration count.
6. When all batches finish, show the checksum and elapsed time; if a task
   operation fails, display the error.

## 8. Procedure
1. Run `flutter pub get` in this Week 5 project.
2. Run `flutter run -d chrome` and sign in to the demo app.
3. Open **Tasks**, start the workload, and observe progress updates and the
   final checksum.
4. Run `flutter test` and `flutter analyze`.
5. Run `flutter doctor` and `flutter build apk --debug`.
6. Install the APK on an Android emulator or device and confirm that the task
   progresses while the rest of the interface remains responsive.

## 9. Implementation
Week 5 is an independent project snapshot based on Week 4. The dashboard adds
a **Tasks** destination. `lib/features/background_tasks/background_task_runner.dart`
implements the Android `compute` and Web batch/yield strategies.
`lib/features/background_tasks/multithreading_page.dart` starts the workload
and renders progress, errors, elapsed time, and the checksum.

## 10. Source Code Explanation
- `BackgroundTaskRunner.run` validates the iteration count, chooses
  platform-appropriate batch sizes, and reports completed work.
- `_checksumRange` is a top-level deterministic CPU callback, suitable for
  `compute` on Android.
- On Web, each bounded range is processed before `Future.delayed(Duration.zero)`
  yields to the browser event loop.
- `MultiThreadingPage` awaits the runner, updates progress as batches finish,
  and displays the result or a visible error.
- The inherited notifications still use Week 4's Android notification
  configuration; the database uses the Week 5-specific local store name.

## 11. Chrome Output
**Status:** Chrome execution and the workload were interactively verified.
The Web build was opened in Chrome, signed in, and navigated to **Tasks**. The
page identified **Web event-loop batches**, displayed intermediate progress,
and completed the 20,000,000-iteration workload in **4,537 ms** with checksum
**9,959,996,278** during the observed run.

`flutter build web --debug` succeeded. The direct `flutter run -d chrome`
command connected to the debug service, but the shared browser preview did not
render reliably. Interactive verification was therefore performed using the
built Web output served locally in Chrome.

> Screenshot placeholder — add a genuine Chrome screenshot of the completed
> task in the running app. No screenshot has been fabricated.

## 12. Android Output
**Status:** Android debug APK built; no Android runtime or isolate behavior on
an emulator/device is claimed.

`flutter doctor` reported no issues and `flutter build apk --debug` succeeded.
The connected-device list contained Windows, Chrome, and Edge, but no Android
emulator/device.

> Screenshot placeholder — add a genuine Android emulator/device screenshot
> after running the workload on that platform. No screenshot has been
> fabricated.

## 13. Testing Results
- `flutter pub get`: Passed.
- `flutter test`: Passed (11 tests covering Web progress batches, Android
  `compute` results, empty-workload validation, progress UI, carried-forward
  login/database/notification behavior, dashboard navigation, and mobile
  navigation).
- `flutter analyze`: Passed with no issues.
- `flutter build web --debug`: Passed.
- Chrome: Progress and final result verified as described above.
- `flutter doctor`: Passed with no issues.
- `flutter build apk --debug`: Passed.
- Android emulator/physical-device runtime test: Not run; no Android device was
  available.

## 14. Conclusion
Week 5 extends the prior CampusEvent Finance snapshot with a responsive,
progress-reporting CPU workload. Chrome uses yielding event-loop batches;
Android uses `compute` isolates. The Chrome workload, automated Android
compute-path tests, and Android APK build passed. Android device-level
responsiveness remains unverified.
