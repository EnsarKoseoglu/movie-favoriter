import 'dart:convert';

import 'package:http/http.dart' as http;

import 'movie.dart';

class MovieService {
  static const _apiKey = String.fromEnvironment('TMDB_API_KEY');
  static const _base = 'https://api.themoviedb.org/3';

  Future<List<Movie>> trending({String language = 'tr-TR'}) async {
    if (_apiKey.isEmpty) return demoMovies;
    try {
      final uri = Uri.parse('$_base/trending/all/week').replace(
        queryParameters: {'api_key': _apiKey, 'language': language},
      );
      final response = await http.get(uri);
      if (response.statusCode != 200) return demoMovies;
      return _moviesFrom(response.body);
    } catch (_) {
      return demoMovies;
    }
  }

  Future<List<Movie>> search(
    String query, {
    String language = 'tr-TR',
  }) async {
    final term = query.trim();
    if (term.isEmpty) return trending(language: language);
    if (_apiKey.isEmpty) {
      final q = _normalize(term);
      return demoMovies.where((movie) {
        final title = _normalize(movie.title);
        return title.contains(q) || title.split(' ').any((part) => part.startsWith(q));
      }).toList();
    }
    try {
      final uri = Uri.parse('$_base/search/multi').replace(
        queryParameters: {
          'api_key': _apiKey,
          'language': language,
          'query': term,
          'include_adult': 'false',
          'page': '1',
        },
      );
      final response = await http.get(uri);
      if (response.statusCode != 200) return [];
      return _moviesFrom(response.body);
    } catch (_) {
      return [];
    }
  }

  List<Movie> _moviesFrom(String body) {
    final results = (jsonDecode(body)['results'] as List)
        .cast<Map<String, dynamic>>();
    return results
        .where((item) => item['media_type'] == 'movie' || item['media_type'] == 'tv')
        .map(Movie.fromJson)
        .toList();
  }

  String _normalize(String value) => value
      .toLowerCase()
      .replaceAll('ı', 'i')
      .replaceAll('İ', 'i')
      .replaceAll('ş', 's')
      .replaceAll('ğ', 'g')
      .replaceAll('ü', 'u')
      .replaceAll('ö', 'o')
      .replaceAll('ç', 'c');
}
