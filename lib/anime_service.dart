import 'dart:convert';
import 'dart:math';

import 'package:dio/dio.dart';

import 'anime.dart';
import 'api_client.dart';
import 'api_exception.dart';

/// One page of results.
class AnimePage {
  final List<Anime> items;
  final bool hasNext; // false when the response has no links.next
  final int? total; // meta.count

  const AnimePage({required this.items, required this.hasNext, this.total});
}

class AnimeService {
  AnimeService._();

  static const int pageSize = 20; // the maximum Kitsu allows

  // A4: only the fields our screens show.
  static const String _fields =
      'canonicalTitle,description,averageRating,posterImage,episodeCount';

  /// Home: a page of anime, optionally filtered by text and/or status.
  static Future<AnimePage> getAnimePage({
    int offset = 0,
    String? search,
    String? status,
  }) {
    final query = <String, dynamic>{
      'page[limit]': pageSize,
      'page[offset]': offset,
      'fields[anime]': _fields,
    };
    if (search != null && search.isNotEmpty) query['filter[text]'] = search;
    if (status != null) query['filter[status]'] = status;
    return _fetch(query);
  }

  /// Favourites: GET /anime?filter[id]=1,5,11 -> ONE request for all ids.
  /// (Kitsu returns at most 20 per request, so more than 20 favourites are
  /// split in groups of 20. Up to 20 favourites = exactly one request.)
  static Future<List<Anime>> getAnimeByIds(List<String> ids) async {
    final result = <Anime>[];
    for (var i = 0; i < ids.length; i += pageSize) {
      final chunk = ids.sublist(i, min(i + pageSize, ids.length));
      final page = await _fetch({
        'page[limit]': pageSize,
        'fields[anime]': _fields,
        'filter[id]': chunk.join(','),
      });
      result.addAll(page.items);
    }
    return result;
  }

  static Future<AnimePage> _fetch(Map<String, dynamic> query) async {
    try {
      final response =
          await ApiClient.dio.get('/anime', queryParameters: query);

      dynamic body = response.data;
      if (body is String) body = jsonDecode(body);
      if (body is! Map) throw const FormatException('Body is not an object');

      final list = body['data'];
      if (list is! List) throw const FormatException('data is not a list');

      final items = <Anime>[];
      for (final item in list) {
        // One broken anime is skipped; it never breaks the page.
        try {
          if (item is! Map) continue;
          final anime = Anime.fromJson(Map<String, dynamic>.from(item));
          if (anime.id.isNotEmpty) items.add(anime);
        } catch (_) {
          continue;
        }
      }

      final links = body['links'];
      final hasNext = links is Map && links['next'] != null;

      final meta = body['meta'];
      final total = (meta is Map && meta['count'] is num)
          ? (meta['count'] as num).toInt()
          : null;

      return AnimePage(items: items, hasNext: hasNext, total: total);
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    } catch (_) {
      throw const ApiException('Failed to read data from the server.');
    }
  }
}
