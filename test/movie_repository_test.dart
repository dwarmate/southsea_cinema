import 'package:flutter_test/flutter_test.dart';
import 'package:southsea_cinema/repositories/movie_repository.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  group('MovieRepository', () {
    final repository = MovieRepository();
    setUp(() async {
      await repository.loadMoviesFromAsset();
    });

    test('returns the two expected films', () {
      final movies = repository.getMovies();

      expect(movies, hasLength(2));

      final redNotice = movies.singleWhere((movie) => movie.id == 'red-notice');
      expect(redNotice.title, 'Red Notice');
      expect(redNotice.ticketPrice, 8.50);
      expect(redNotice.posterImagePath, isNotEmpty);

      final seventyTwoHours =
          movies.singleWhere((movie) => movie.id == '72-hours');
      expect(seventyTwoHours.title, '72 Hours');
      expect(seventyTwoHours.ticketPrice, 9.00);
      expect(seventyTwoHours.posterImagePath, isNotEmpty);
    });

    test('returns the matching movie for an existing ID', () {
      final movie = repository.getMovieById('red-notice');

      expect(movie, isNotNull);
      expect(movie?.title, 'Red Notice');
    });

    test('returns null for a missing ID', () {
      expect(repository.getMovieById('missing-movie'), isNull);
    });

    test('the JSON asset contains both cinema films', () async {
      final movies = await MovieRepository().loadMoviesFromAsset();

      expect(movies.map((movie) => movie.id), ['red-notice', '72-hours']);
      expect(movies.map((movie) => movie.title), ['Red Notice', '72 Hours']);
      expect(movies.map((movie) => movie.ticketPrice), [8.50, 9.00]);
    });
  });
}
