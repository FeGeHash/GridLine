import 'package:intl/intl.dart';

class NewsArticle {
  final String title;
  final String description;
  final String url;
  final String source;
  final String? imageUrl;
  final DateTime? publishedAt;
  final String category;

  NewsArticle({
    required this.title,
    required this.description,
    required this.url,
    required this.source,
    this.imageUrl,
    this.publishedAt,
    this.category = 'General',
  });

  factory NewsArticle.fromXml(Map<String, String> item, String source) {
    return NewsArticle(
      title: item['title']?.trim() ?? 'No Title',
      description: _cleanHtml(item['description'] ?? ''),
      url: item['link'] ?? item['guid'] ?? '',
      source: source,
      imageUrl: item['image'] ?? _extractImageUrl(item['description'] ?? ''),
      publishedAt:
          item['pubDate'] != null ? _parseDate(item['pubDate']!) : null,
      category: _categorize(item['title'] ?? ''),
    );
  }

  static String _cleanHtml(String html) {
    return html
        .replaceAll(RegExp(r'<[^>]*>'), '')
        .replaceAll('&nbsp;', ' ')
        .replaceAll('&amp;', '&')
        .replaceAll('&lt;', '<')
        .replaceAll('&gt;', '>')
        .replaceAll('&quot;', '"')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
  }

  static String? _extractImageUrl(String html) {
    final match = RegExp(r'<img[^>]+src="([^"]+)"').firstMatch(html);
    return match?.group(1);
  }

  static DateTime? _parseDate(String dateStr) {
    final iso = DateTime.tryParse(dateStr);
    if (iso != null) return iso.toLocal();
    final parts = RegExp(r'^(?:[A-Za-z]+, )?(.+) (GMT|UTC|[+-]\d{4})$')
        .firstMatch(dateStr);
    if (parts == null) return null;
    final time = DateFormat('d MMM yyyy HH:mm:ss', 'en_US')
        .tryParseStrict(parts[1]!, true);
    if (time == null) return null;
    final zone = parts[2]!;
    if (zone.length == 3) return time.toLocal();
    final offset = Duration(
        hours: int.parse(zone.substring(1, 3)),
        minutes: int.parse(zone.substring(3)));
    return (zone.startsWith('-') ? time.add(offset) : time.subtract(offset))
        .toLocal();
  }

  static String _categorize(String title) {
    final lower = title.toLowerCase();
    if (lower.contains('race') ||
        lower.contains('grand prix') ||
        lower.contains('qualifying') ||
        lower.contains('sprint')) {
      return 'Race';
    }
    if (lower.contains('technical') ||
        lower.contains('upgrade') ||
        lower.contains('car') ||
        lower.contains('engine') ||
        lower.contains('aero')) {
      return 'Technical';
    }
    if (lower.contains('transfer') ||
        lower.contains('contract') ||
        lower.contains('deal') ||
        lower.contains('sign') ||
        lower.contains('driver market')) {
      return 'Driver Market';
    }
    if (lower.contains('business') ||
        lower.contains('money') ||
        lower.contains('sponsor') ||
        lower.contains('revenue')) {
      return 'Business';
    }
    if (lower.contains('driver') ||
        lower.contains('verstappen') ||
        lower.contains('hamilton') ||
        lower.contains('leclerc') ||
        lower.contains('norris')) {
      return 'Driver';
    }
    return 'General';
  }
}
