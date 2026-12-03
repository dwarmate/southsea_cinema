import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:southsea_cinema/repositories/basket_repository.dart';
import 'package:southsea_cinema/repositories/movie_repository.dart';
import 'package:southsea_cinema/views/basket_view.dart';

void main() {
  testWidgets('shows tickets and updates after removing and clearing', (
    tester,
  ) async {
    final basket = BasketRepository();
    addTearDown(basket.dispose);

    final movie = MovieRepository().getMovies().firstWhere(
          (movie) => movie.id == 'red-notice',
        );
    basket.addTickets(movie, 2);

    await tester.pumpWidget(
      MaterialApp(home: BasketView(repository: basket)),
    );

    expect(find.text('Red Notice'), findsOneWidget);
    expect(find.text('2 × £8.50 = £17.00'), findsOneWidget);
    expect(find.text('Total: £17.00'), findsOneWidget);

    await tester.tap(find.byTooltip('Remove one ticket for Red Notice'));
    await tester.pump();

    expect(find.text('1 × £8.50 = £8.50'), findsOneWidget);
    expect(find.text('Total: £8.50'), findsOneWidget);

    await tester.tap(find.text('Clear basket'));
    await tester.pump();

    expect(find.text('Your basket is empty'), findsOneWidget);

    await tester.pumpWidget(const SizedBox.shrink());
  });
}
