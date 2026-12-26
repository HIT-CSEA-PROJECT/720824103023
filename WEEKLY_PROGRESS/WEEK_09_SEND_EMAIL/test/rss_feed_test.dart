import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';
import 'package:week_09_send_email/features/rss/rss_feed.dart';
import 'package:week_09_send_email/features/rss/rss_feed_page.dart';
import 'package:week_09_send_email/features/rss/rss_feed_repository.dart';

const _sampleFeed = '''
<rss version="2.0">
  <channel>
    <title>Campus Tech Updates</title>
    <item>
      <title>Story One</title>
      <description><![CDATA[<p>A <b>useful</b> update.</p>]]></description>
      <link>https://example.com/one?x=1&amp;y=2</link>
      <pubDate>Tue, 03 Feb 2026 10:15:00 +0000</pubDate>
    </item>
    <item>
      <title>Story Two</title>
      <description>Second item</description>
      <link>javascript:alert(1)</link>
      <pubDate>not a date</pubDate>
    </item>
  </channel>
</rss>
''';

void main() {
  test('parses RSS text, publication dates, and only web article links', () {
    final feed = RssFeedParser.parse(_sampleFeed);

    expect(feed.title, 'Campus Tech Updates');
    expect(feed.items, hasLength(2));
    expect(feed.items.first.title, 'Story One');
    expect(feed.items.first.description, 'A useful update.');
    expect(feed.items.first.link, Uri.parse('https://example.com/one?x=1&y=2'));
    expect(feed.items.first.publishedAt, DateTime.utc(2026, 2, 3, 10, 15));
    expect(feed.items.last.link, isNull);
    expect(feed.items.last.publishedAt, isNull);
  });

  test('rejects a document without an RSS channel', () {
    expect(
      () => RssFeedParser.parse('<html><body>not RSS</body></html>'),
      throwsFormatException,
    );
  });

  test(
    'uses the browser CORS proxy on Web and direct RSS on Android',
    () async {
      final requests = <Uri>[];
      final client = MockClient((request) async {
        requests.add(request.url);
        return http.Response(_sampleFeed, 200);
      });
      addTearDown(client.close);

      await RssFeedRepository(client: client, isWeb: true).fetchFeed();
      await RssFeedRepository(client: client, isWeb: false).fetchFeed();

      expect(requests, [
        Uri.parse('https://proxy.cors.dev/https://hnrss.org/frontpage'),
        Uri.parse('https://hnrss.org/frontpage'),
      ]);
    },
  );

  testWidgets('shows feed data and opens a valid article link', (tester) async {
    final source = _FakeRssFeedSource(feed: RssFeedParser.parse(_sampleFeed));
    Uri? openedUri;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: RssFeedPage(
            source: source,
            openArticle: (uri) async {
              openedUri = uri;
              return true;
            },
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Story One'), findsOneWidget);
    expect(find.text('A useful update.'), findsOneWidget);
    expect(find.text('Story Two'), findsOneWidget);

    await tester.tap(find.byKey(const Key('open-rss-article-Story One')));
    await tester.pumpAndSettle();

    expect(openedUri, Uri.parse('https://example.com/one?x=1&y=2'));
    expect(find.byKey(const Key('rss-article-error')), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('displays a visible fetch error with a retry option', (
    tester,
  ) async {
    final source = _FakeRssFeedSource(error: const RssFeedException('Offline'));
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(body: RssFeedPage(source: source)),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Offline'), findsOneWidget);
    expect(find.text('Try again'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}

class _FakeRssFeedSource implements RssFeedSource {
  _FakeRssFeedSource({this.feed, this.error});

  final RssFeed? feed;
  final Exception? error;

  @override
  Future<RssFeed> fetchFeed() async {
    if (error case final error?) throw error;
    return feed!;
  }
}
