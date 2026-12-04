import 'package:flutter_test/flutter_test.dart';
import 'package:southsea_cinema/models/movie.dart';
import 'package:southsea_cinema/repositories/basket_repository.dart';
import 'package:southsea_cinema/repositories/movie_repository.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Movie redNotice;
  late Movie seventyTwoHours;
  late BasketRepository basket;

  setUpAll(() async {
    final movies = await MovieRepository().loadMoviesFromAsset();

    redNotice = movies.firstWhere((movie) => movie.id == 'red-notice');
    seventyTwoHours = movies.firstWhere((movie) => movie.id == '72-hours');
  });

  setUp(() {
    basket = BasketRepository();
  });

  tearDown(() {
    basket.dispose();
  });

  test('adds tickets and combines quantities for the same film', () {
    basket.addTickets(redNotice, 2);
    basket.addTickets(redNotice, 1);
    basket.addTickets(seventyTwoHours, 1);

    expect(basket.items, hasLength(2));
    expect(basket.items.first.quantity, 3);
    expect(basket.total, 34.50);
  });

  test('removes tickets and drops a line when its quantity reaches zero', () {
    basket.addTickets(redNotice, 2);

    basket.removeTickets(redNotice.id, 1);
    expect(basket.items.single.quantity, 1);
    expect(basket.total, 8.50);

    basket.removeTickets(redNotice.id, 1);
    expect(basket.items, isEmpty);
    expect(basket.total, 0);
  });

  test('clears all tickets', () {
    basket.addTickets(redNotice, 2);
    basket.addTickets(seventyTwoHours, 1);

    basket.clear();

    expect(basket.items, isEmpty);
    expect(basket.total, 0);
  });
}
