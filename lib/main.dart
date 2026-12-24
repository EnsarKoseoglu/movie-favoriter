import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'src/movie.dart';
import 'src/movie_service.dart';
import 'src/screens.dart';

void main() => runApp(const MovieFavoriterApp());

class MovieFavoriterApp extends StatefulWidget {
  const MovieFavoriterApp({super.key});

  @override
  State<MovieFavoriterApp> createState() => _MovieFavoriterAppState();
}

class _MovieFavoriterAppState extends State<MovieFavoriterApp> {
  final MovieService _service = MovieService();
  Set<String> _favorites = {};
  List<Movie> _savedMovies = [];

  @override
  void initState() {
    super.initState();
    _loadFavorites();
  }

  Future<void> _loadFavorites() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = (prefs.getStringList('favorites') ?? [])
        .map(
          (item) =>
              Movie.fromSavedJson(jsonDecode(item) as Map<String, dynamic>),
        )
        .toList();
    if (mounted) {
      setState(() {
        _savedMovies = saved;
        _favorites = saved.map((movie) => movie.favoriteKey).toSet();
      });
    }
  }

  Future<void> _toggleFavorite(Movie movie) async {
    setState(() {
      if (!_favorites.add(movie.favoriteKey)) {
        _favorites.remove(movie.favoriteKey);
        _savedMovies.removeWhere((saved) => saved.favoriteKey == movie.favoriteKey);
      } else {
        _savedMovies.add(movie);
      }
    });
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(
      'favorites',
      _savedMovies.map((movie) => jsonEncode(movie.toJson())).toList(),
    );
  }

  @override
  Widget build(BuildContext context) => MaterialApp(
    debugShowCheckedModeBanner: false,
    title: 'Perde',
    theme: ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      scaffoldBackgroundColor: const Color(0xFF0B0D11),
      colorScheme: ColorScheme.fromSeed(
        seedColor: const Color(0xFFE9A83A),
        brightness: Brightness.dark,
      ),
      fontFamily: 'Roboto',
    ),
    home: MovieHome(
      service: _service,
      favorites: _favorites,
      savedMovies: _savedMovies,
      onToggleFavorite: _toggleFavorite,
    ),
  );
}
