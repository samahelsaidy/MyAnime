/// One anime. Every field is read defensively: a real API can send null,
/// a missing key, or a different type, and one bad anime must never break
/// the whole page.
class Anime {
  final String id;
  final String title;
  final String description;
  final String? image; // null -> the UI shows a placeholder
  final String? rating; // averageRating is a STRING in Kitsu ("82.28")
  final int? episodeCount; // a number in Kitsu

  const Anime({
    required this.id,
    required this.title,
    required this.description,
    this.image,
    this.rating,
    this.episodeCount,
  });

  String get ratingText => rating ?? 'N/A';
  String get episodesText =>
      episodeCount == null ? '? eps' : '$episodeCount eps';

  factory Anime.fromJson(Map<String, dynamic> json) {
    final attributes = _asMap(json['attributes']);
    final poster = _asMap(attributes['posterImage']);

    return Anime(
      id: _asString(json['id']) ?? '',
      title: _asString(attributes['canonicalTitle']) ??
          _asString(attributes['slug']) ??
          'Untitled',
      description: _asString(attributes['description']) ?? 'No description',
      image: _asString(poster['medium']) ??
          _asString(poster['small']) ??
          _asString(poster['original']),
      rating: _asString(attributes['averageRating']),
      episodeCount: _asInt(attributes['episodeCount']),
    );
  }
}

Map<String, dynamic> _asMap(Object? value) =>
    value is Map ? Map<String, dynamic>.from(value) : const {};

/// null, or empty/blank text -> null.
String? _asString(Object? value) {
  if (value == null) return null;
  final text = value.toString().trim();
  return text.isEmpty ? null : text;
}

int? _asInt(Object? value) {
  if (value is num) return value.toInt();
  return int.tryParse('${value ?? ''}');
}
