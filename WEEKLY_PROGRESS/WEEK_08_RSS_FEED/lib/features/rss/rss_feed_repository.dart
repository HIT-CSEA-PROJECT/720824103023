import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import 'rss_feed.dart';

abstract interface class RssFeedSource {
  Future<RssFeed> fetchFeed();
}

class RssFeedRepository implements RssFeedSource {
  const RssFeedRepository({this.client, this.isWeb});

  static const feedUrl = 'https://hnrss.org/frontpage';
  static const browserProxyUrl = 'https://proxy.cors.dev/';

  final http.Client? client;
  final bool? isWeb;

  @override
  Future<RssFeed> fetchFeed() async {
    final useBrowserProxy = isWeb ?? kIsWeb;
    final requestUrl = useBrowserProxy ? '$browserProxyUrl$feedUrl' : feedUrl;
    final requestUri = Uri.parse(requestUrl);

    late final http.Response response;
    try {
      response = await (client?.get(requestUri) ?? http.get(requestUri))
          .timeout(const Duration(seconds: 20));
    } on TimeoutException {
      rethrow;
    } on http.ClientException catch (error) {
      final platformHint = useBrowserProxy
          ? ' Check the browser connection and CORS proxy availability.'
          : '';
      throw RssFeedException(
        'Could not reach the RSS feed: ${error.message}.$platformHint',
      );
    }

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw RssFeedException(
        'The RSS server returned HTTP ${response.statusCode}.',
      );
    }

    return RssFeedParser.parse(response.body);
  }
}

class RssFeedException implements Exception {
  const RssFeedException(this.message);

  final String message;

  @override
  String toString() => message;
}
