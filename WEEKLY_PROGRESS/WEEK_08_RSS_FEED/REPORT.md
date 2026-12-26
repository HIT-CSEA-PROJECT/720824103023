# Experiment 08 — RSS Feed Application

## 1. Experiment Number
08

## 2. Experiment Title
Progressive CampusEvent Finance Update — RSS Feed Reader

## 3. Aim
To extend the Week 7 CampusEvent Finance app with an RSS reader that fetches
and displays news-feed metadata and opens article links on supported
platforms.

## 4. Objective
- Preserve all prior CampusEvent Finance dashboard features.
- Fetch and parse an RSS 2.0 feed.
- Display story titles, descriptions, publication dates, and links.
- Provide loading, refresh, empty, and visible error states.
- Open only validated HTTP(S) article links in the browser or an Android app.
- Handle Chrome CORS restrictions without claiming the proxy is guaranteed.

## 5. Software Requirements
- Flutter SDK and Dart SDK
- Visual Studio Code or Android Studio
- Google Chrome for Web testing
- Android SDK and an emulator or device for Android runtime testing
- `http`, `xml`, and `url_launcher` Flutter packages

## 6. Theory
RSS (Really Simple Syndication) distributes structured update metadata as
XML. The app retrieves the feed over HTTPS, parses the channel and item
elements, and displays the available title, description, publication date,
and link. Opening a link is a platform handoff; it is not evidence that the
article was read or that any external action succeeded.

Browser fetches are restricted by the same-origin policy unless the feed
server returns suitable CORS headers. The Hacker News RSS origin does not
provide the browser access required by this app, so the Chrome path uses the
public `cors.dev` proxy. The Android path requests the original HTTPS URL.
The proxy is a third-party dependency and may be unavailable or rate-limited.

## 7. Algorithm
1. Select **RSS Feed** from the inherited dashboard.
2. Select the platform-specific request URL: CORS proxy for Chrome or the
   original HTTPS feed for Android.
3. Fetch the feed with a request timeout and check the HTTP status.
4. Parse RSS XML and extract channel and story metadata.
5. Render loading, error, empty, or story states.
6. On refresh, repeat the request and retain any previously loaded stories
   if the refresh fails.
7. Before opening an article, validate that its URI uses HTTP or HTTPS.
8. Hand the validated URI to the platform launcher and show a failure if it
   cannot be opened.

## 8. Procedure
1. Run `flutter pub get` in this Week 8 project.
2. Run `flutter run -d chrome` or serve the Web build from localhost.
3. Sign in to the classroom demo and select **RSS Feed**.
4. Verify story titles, descriptions, dates, and article-link handoff.
5. Refresh the feed and observe the loading and error/retry behavior.
6. Run `flutter test`, `flutter analyze`, and `flutter build web --debug`.
7. After Chrome verification, run `flutter doctor` and
   `flutter build apk --debug`.
8. If an Android device is available, verify direct feed loading and article
   handoff there; do not report an APK build as a device runtime test.

## 9. Implementation
Week 8 is a runnable snapshot of Week 7’s CampusEvent Finance application,
extended rather than replaced. The dashboard adds **RSS Feed** while keeping
the earlier sections. The Week 8 local database uses a separate database
name.

- `lib/features/rss/rss_feed.dart` defines the feed models and XML parser.
- `lib/features/rss/rss_feed_repository.dart` selects the Web proxy or direct
  Android URL, performs the timed HTTP request, and surfaces fetch failures.
- `lib/features/rss/rss_feed_page.dart` renders feed states, story metadata,
  refresh, and safe article-link handoff.
- Android declares Internet permission for network requests.
- `test/rss_feed_test.dart` checks parsing, date/link validation, request URL
  selection, page rendering, article handoff, and fetch errors.

The Chrome proxy is a public third-party service; the app does not operate or
guarantee that service. Article links are handed to the operating system or
browser and are not represented as successfully opened unless the launcher
reports success.

## 10. Source Code Explanation
- The parser reads RSS XML elements, strips simple HTML markup from
  descriptions, and tolerates missing or unparseable publication dates.
- Relative, malformed, and non-HTTP(S) article links are not offered to the
  launcher.
- The repository uses a 20-second timeout and reports HTTP, network, CORS,
  and parsing failures instead of substituting sample content.
- The feed page exposes loading, retry, and empty states and shows refresh
  errors while retaining the last successful data.
- The previous login, database, layout, notification, task, location, and
  simulated-message implementations remain available.

## 11. Chrome Output
**Status:** Web build and interactive Chrome feed flow verified by serving
the built Web output locally. The inherited dashboard login completed; the
RSS section loaded live Hacker News stories with titles, descriptions, and
publication dates. The first request timed out, but retrying loaded the feed,
demonstrating the visible retry state and the public proxy's intermittent
availability. The `Open article` control was selected, but no external tab
was observable in the integrated browser, so successful external launch is
not claimed. Automated coverage verifies that a validated URI is passed to
the launcher callback.

`flutter build web --debug` passed. Flutter reported that its WebAssembly
dry run succeeded; this project was built and tested using the regular Web
build.

> Screenshot placeholder — add a genuine Chrome screenshot showing the
> loaded RSS feed after interactive testing. No screenshot is fabricated.

## 12. Android Output
**Status:** `flutter doctor` passed with no issues. `flutter devices` found
Windows, Chrome, and Edge, but no Android emulator or physical device. The
Android debug APK build succeeded. No Android runtime result is claimed.

> Screenshot placeholder — add a genuine Android emulator/device screenshot
> after runtime testing. An APK build alone is not an Android runtime test.
> No screenshot is fabricated.

## 13. Testing Results
- `flutter pub get`: Passed.
- `flutter test`: Passed (23 tests).
- `flutter analyze`: Passed with no issues.
- `flutter build web --debug`: Passed.
- Chrome live-feed loading and retry: Verified in the local browser.
- Chrome external article launch: Not confirmed by the integrated browser.
- `flutter doctor`: Passed with no issues.
- `flutter devices`: No Android emulator or physical device detected.
- `flutter build apk --debug`: Passed.
- Android emulator/physical-device runtime test: Not run.

## 14. Conclusion
Week 8 extends the existing CampusEvent Finance app with a platform-aware
RSS reader. Its feed parsing, safe link handling, visible failure behavior,
and carried-forward features are covered by automated tests. The Web build,
live feed retry flow, and Android debug APK build passed. Android device
runtime behavior remains unverified because no device was detected.
