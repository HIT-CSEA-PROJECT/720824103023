import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import 'rss_feed.dart';
import 'rss_feed_repository.dart';

class RssFeedPage extends StatefulWidget {
  const RssFeedPage({
    this.source = const RssFeedRepository(),
    this.openArticle,
    super.key,
  });

  final RssFeedSource source;
  final Future<bool> Function(Uri uri)? openArticle;

  @override
  State<RssFeedPage> createState() => _RssFeedPageState();
}

class _RssFeedPageState extends State<RssFeedPage> {
  RssFeed? _feed;
  String? _error;
  String? _articleError;
  bool _isLoading = false;
  DateTime? _loadedAt;

  @override
  void initState() {
    super.initState();
    unawaited(_loadFeed());
  }

  Future<void> _loadFeed() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final feed = await widget.source.fetchFeed();
      if (!mounted) return;
      setState(() {
        _feed = feed;
        _loadedAt = DateTime.now();
        _isLoading = false;
      });
    } on TimeoutException {
      if (!mounted) return;
      setState(() {
        _error = 'The feed request timed out. Check your connection and retry.';
        _isLoading = false;
      });
    } on Exception catch (error) {
      if (!mounted) return;
      setState(() {
        _error = error.toString();
        _isLoading = false;
      });
    }
  }

  Future<void> _openArticle(RssFeedItem item) async {
    final uri = item.link;
    if (uri == null || (uri.scheme != 'http' && uri.scheme != 'https')) {
      setState(() => _articleError = 'This article has no valid web link.');
      return;
    }

    try {
      final opened = await (widget.openArticle ?? _launchArticle)(uri);
      if (!mounted) return;
      setState(() {
        _articleError = opened ? null : 'Could not open the article link.';
      });
    } on Exception catch (error) {
      if (!mounted) return;
      setState(() => _articleError = 'Could not open the article: $error');
    }
  }

  Future<bool> _launchArticle(Uri uri) =>
      launchUrl(uri, mode: LaunchMode.externalApplication);

  @override
  Widget build(BuildContext context) {
    final feed = _feed;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(
                      Icons.rss_feed,
                      color: Color(0xFF245B52),
                      size: 28,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        feed?.title ?? 'Hacker News front page',
                        style: const TextStyle(
                          color: Color(0xFF183D37),
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    IconButton(
                      key: const Key('refresh-rss-feed'),
                      tooltip: 'Refresh feed',
                      onPressed: _isLoading ? null : _loadFeed,
                      icon: const Icon(Icons.refresh),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                const Text(
                  'Source: https://hnrss.org/frontpage',
                  style: TextStyle(color: Color(0xFF65766F), fontSize: 12),
                ),
                if (_loadedAt != null) ...[
                  const SizedBox(height: 6),
                  Text(
                    'Last updated ${MaterialLocalizations.of(context).formatTimeOfDay(TimeOfDay.fromDateTime(_loadedAt!.toLocal()))}',
                    style: const TextStyle(
                      color: Color(0xFF65766F),
                      fontSize: 12,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
        if (_isLoading) ...[
          const SizedBox(height: 8),
          const LinearProgressIndicator(),
          if (feed == null) ...[
            const SizedBox(height: 18),
            const Center(child: Text('Loading RSS stories...')),
          ],
        ],
        if (_error != null) ...[
          const SizedBox(height: 12),
          _FeedMessage(
            key: const Key('rss-feed-error'),
            icon: Icons.cloud_off_outlined,
            message: _error!,
            isError: true,
          ),
        ],
        if (_articleError != null) ...[
          const SizedBox(height: 12),
          _FeedMessage(
            key: const Key('rss-article-error'),
            icon: Icons.open_in_new,
            message: _articleError!,
            isError: true,
          ),
        ],
        if (feed != null && feed.items.isEmpty) ...[
          const SizedBox(height: 12),
          const _FeedMessage(
            icon: Icons.article_outlined,
            message: 'The feed loaded, but it contains no stories.',
          ),
        ],
        if (feed != null)
          for (var index = 0; index < feed.items.length; index++)
            _StoryCard(
              item: feed.items[index],
              onOpen: () => _openArticle(feed.items[index]),
            ),
        if (feed == null && _error != null) ...[
          const SizedBox(height: 10),
          Align(
            alignment: Alignment.centerLeft,
            child: OutlinedButton.icon(
              onPressed: _isLoading ? null : _loadFeed,
              icon: const Icon(Icons.refresh),
              label: const Text('Try again'),
            ),
          ),
        ],
      ],
    );
  }
}

class _StoryCard extends StatelessWidget {
  const _StoryCard({required this.item, required this.onOpen});

  final RssFeedItem item;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final publishedAt = item.publishedAt;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              item.title,
              style: const TextStyle(
                color: Color(0xFF183D37),
                fontSize: 16,
                fontWeight: FontWeight.w700,
              ),
            ),
            if (item.description.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(
                item.description,
                style: const TextStyle(color: Color(0xFF526B61), height: 1.45),
              ),
            ],
            const SizedBox(height: 12),
            Row(
              children: [
                const Icon(Icons.schedule, size: 16, color: Color(0xFF65766F)),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    publishedAt == null
                        ? 'Publication date not available'
                        : MaterialLocalizations.of(context)
                              .formatMediumDate(publishedAt.toLocal()),
                    style: const TextStyle(
                      color: Color(0xFF65766F),
                      fontSize: 12,
                    ),
                  ),
                ),
                TextButton.icon(
                  key: Key('open-rss-article-${item.title}'),
                  onPressed: onOpen,
                  icon: const Icon(Icons.open_in_new, size: 18),
                  label: const Text('Open article'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _FeedMessage extends StatelessWidget {
  const _FeedMessage({
    required this.icon,
    required this.message,
    this.isError = false,
    super.key,
  });

  final IconData icon;
  final String message;
  final bool isError;

  @override
  Widget build(BuildContext context) {
    final color = isError
        ? Theme.of(context).colorScheme.error
        : const Color(0xFF65766F);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: color),
            const SizedBox(width: 12),
            Expanded(
              child: Text(message, style: TextStyle(color: color)),
            ),
          ],
        ),
      ),
    );
  }
}
