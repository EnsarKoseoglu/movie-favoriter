import 'dart:convert';

import 'package:http/http.dart' as http;

import 'movie.dart';

class MovieService {
  static const _apiKey = String.fromEnvironment('TMDB_API_KEY');
  static const _base = 'https://api.themoviedb.org/3';

  Future<List<Movie>> trending() async {
    if (_apiKey.isEmpty) return demoMovies;
    try {
      final response = await http.get(
        Uri.parse('$_base/trending/movie/week?api_key=$_apiKey&language=tr-TR'),
      );
      if (response.statusCode != 200) return demoMovies;
      final results = (jsonDecode(response.body)['results'] as List)
          .cast<Map<String, dynamic>>();
      return results.map(Movie.fromJson).toList();
    } catch (_) {
      return demoMovies;
    }
  }

  Future<List<Movie>> search(String query) async {
    if (query.trim().isEmpty) return trending();
    if (_apiKey.isEmpty) {
      final q = query.toLowerCase();
      return demoMovies
          .where(
            (movie) =>
                movie.title.toLowerCase().contains(q) ||
                movie.genre.toLowerCase().contains(q),
          )
          .toList();
    }
    try {
      final uri = Uri.parse('$_base/search/movie').replace(
        queryParameters: {
          'api_key': _apiKey,
          'language': 'tr-TR',
          'query': query,
        },
      );
      final response = await http.get(uri);
      if (response.statusCode != 200) return [];
      return (jsonDecode(response.body)['results'] as List)
          .cast<Map<String, dynamic>>()
          .map(Movie.fromJson)
          .toList();
    } catch (_) {
      return [];
    }
  }
}
