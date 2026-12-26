import 'package:xml/xml.dart';

class RssFeed {
  const RssFeed({required this.title, required this.items});

  final String title;
  final List<RssFeedItem> items;
}

class RssFeedItem {
  const RssFeedItem({
    required this.title,
    required this.description,
    required this.link,
    required this.publishedAt,
  });

  final String title;
  final String description;
  final Uri? link;
  final DateTime? publishedAt;
}

class RssFeedParser {
  const RssFeedParser._();

  static RssFeed parse(String document) {
    late final XmlDocument xml;
    try {
      xml = XmlDocument.parse(document);
    } on XmlParserException catch (error) {
      throw FormatException('Feed XML is malformed: $error');
    }

    final root = xml.rootElement;
    final channel = root.getElement('channel');
    if (root.name.local != 'rss' || channel == null) {
      throw const FormatException('The document is not an RSS channel feed.');
    }

    final title = _childText(channel, 'title');
    final items = channel.childElements
        .where((element) => element.name.local == 'item')
        .map(_parseItem)
        .where((item) => item.title.isNotEmpty)
        .toList(growable: false);

    return RssFeed(title: title.isEmpty ? 'RSS Feed' : title, items: items);
  }

  static RssFeedItem _parseItem(XmlElement element) {
    final rawDescription = _childText(element, 'description');
    final rawLink = _childText(element, 'link');
    final uri = Uri.tryParse(rawLink);

    return RssFeedItem(
      title: _childText(element, 'title'),
      description: rawDescription
          .replaceAll(RegExp(r'<[^>]*>'), ' ')
          .replaceAll(RegExp(r'\s+'), ' ')
          .trim(),
      link: uri != null && (uri.scheme == 'http' || uri.scheme == 'https')
          ? uri
          : null,
      publishedAt: _parseDate(_childText(element, 'pubDate')),
    );
  }

  static String _childText(XmlElement element, String name) {
    for (final child in element.childElements) {
      if (child.name.local == name) {
        return child.innerText.trim();
      }
    }
    return '';
  }

  static DateTime? _parseDate(String value) {
    if (value.isEmpty) return null;

    final parsed = DateTime.tryParse(value);
    if (parsed != null) return parsed;

    final match = RegExp(
      r'^(?:[A-Za-z]{3},\s*)?(\d{1,2})\s+([A-Za-z]{3})\s+(\d{4})\s+(\d{2}):(\d{2})(?::(\d{2}))?\s+([+-]\d{4}|GMT|UTC)$',
    ).firstMatch(value);
    if (match == null) return null;

    const months = {
      'jan': '01',
      'feb': '02',
      'mar': '03',
      'apr': '04',
      'may': '05',
      'jun': '06',
      'jul': '07',
      'aug': '08',
      'sep': '09',
      'oct': '10',
      'nov': '11',
      'dec': '12',
    };
    final month = months[match.group(2)!.toLowerCase()];
    if (month == null) return null;

    final timezone = match.group(7)!;
    final offset = RegExp(r'^[+-]\d{4}$').hasMatch(timezone)
        ? '${timezone.substring(0, 3)}:${timezone.substring(3)}'
        : 'Z';
    final day = match.group(1)!.padLeft(2, '0');
    final year = match.group(3)!;
    final hour = match.group(4)!;
    final minute = match.group(5)!;
    final second = (match.group(6) ?? '00').padLeft(2, '0');
    return DateTime.tryParse(
      '$year-$month-${day}T$hour:$minute:$second$offset',
    );
  }
}
