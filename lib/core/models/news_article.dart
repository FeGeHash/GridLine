import 'package:intl/intl.dart';

class NewsArticle {
  final String title;
  final String description;
  final String url;
  final String source;
  final String? imageUrl;
  final DateTime? publishedAt;
  final String? _category;
  late final Set<String> topics = {
    if (_category != null) _category!,
    for (final entry in _patterns.entries)
      if (entry.value.hasMatch(title.toLowerCase())) entry.key,
  };
  String get category => topics.firstOrNull ?? 'General';
  static List<String> get categories => _patterns.keys.toList(growable: false);

  NewsArticle({
    required this.title,
    required this.description,
    required this.url,
    required this.source,
    this.imageUrl,
    this.publishedAt,
    String? category,
  }) : _category = category;

  factory NewsArticle.fromXml(Map<String, String> item, String source) {
    return NewsArticle(
      title: item['title']?.trim() ?? 'No Title',
      description: _cleanHtml(item['description'] ?? ''),
      url: item['link'] ?? item['guid'] ?? '',
      source: source,
      imageUrl: item['image'] ?? _extractImageUrl(item['description'] ?? ''),
      publishedAt:
          item['pubDate'] != null ? _parseDate(item['pubDate']!) : null,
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

  // Match whole words so names like Carlos do not trigger the car filter.
  static final _patterns = <String, RegExp>{
    'Driver': RegExp(
        r'\b(drivers?|rookies?|antonelli|verstappen|russell|norris|hamilton|leclerc|piastri|hadjar|lawson|gasly|lindblad|colapinto|bearman|bortoleto|h[uü]lkenberg|sainz|ocon|alonso|albon|tsunoda|hirakawa|stroll|bottas|p[eé]rez|c[aâ]mara)\b'),
    'Team': RegExp(
        r'\b(teams?|constructors?|mercedes|red bull|mclaren|ferrari|racing bulls|alpine|haas|audi|williams|aston martin|cadillac)\b'),
    'Race': RegExp(
        r'\b(races?|grand prix|gp|qualifying|sprints?|practice|podiums?|pole position|pit stops?|race weekend)\b'),
    'Technical': RegExp(
        r'\b(technical|upgrades?|cars?|engines?|aero|aerodynamics?|power units?|chassis|tyres?|tires?|wings?|gearbox|v[68])\b'),
    'Driver Market': RegExp(
        r'\b(transfers?|contracts?|signs?|signing|signed|driver market|seats?|line-up|lineup|silly season|replaces?|replacement)\b'),
  };
}
