import 'package:southsea_cinema/models/movie.dart';
import 'dart:convert';
import 'package:flutter/services.dart';

class MovieRepository {
  List<Movie> _movies = const [];

  List<Movie> getMovies() => _movies;

  Movie? getMovieById(String id) {
    for (final movie in getMovies()) {
      if (movie.id == id) {
        return movie;
      }
    }

    return null;
  }

  Future<List<Movie>> loadMoviesFromAsset() async {
    final source = await rootBundle.loadString('assets/data/movies.json');
    final entries = jsonDecode(source) as List<dynamic>;

    _movies = List<Movie>.unmodifiable(
      entries.map((entry) => Movie.fromJson(entry as Map<String, dynamic>)),
    );
    return _movies;
  }
}
