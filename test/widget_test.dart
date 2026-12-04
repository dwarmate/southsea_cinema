import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:southsea_cinema/main.dart';
import 'package:southsea_cinema/views/movie_listing.dart';
import 'package:southsea_cinema/widgets/movie_card.dart';

const _moviesAsset = 'assets/data/movies.json';

Future<void> openMovieMenu(WidgetTester tester) async {
  final messenger = tester.binding.defaultBinaryMessenger;
  final moviesData = await tester.runAsync(
    () => rootBundle.load(_moviesAsset),
  );

  expect(moviesData, isNotNull, reason: 'Could not read $_moviesAsset');

  rootBundle.evict(_moviesAsset);
  addTearDown(() {
    messenger.setMockMessageHandler('flutter/assets', null);
    rootBundle.evict(_moviesAsset);
  });

  messenger.setMockMessageHandler('flutter/assets', (message) {
    if (const StringCodec().decodeMessage(message) == _moviesAsset) {
      return SynchronousFuture<ByteData?>(moviesData);
    }

    return messenger.delegate.send('flutter/assets', message);
  });

  await tester.pumpWidget(const SouthseaCinemaApp());
  await tester.pump();
  await tester.pump();

  expect(find.text('Red Notice'), findsOneWidget);
}

Finder bookingButtonFor(String title) {
  final card = find.ancestor(
    of: find.text(title),
    matching: find.byType(MovieCard),
  );

  return find.descendant(
    of: card,
    matching: find.text('Book Now'),
  );
}

void main() {
  testWidgets('Home page shows the movie menu and booking buttons', (
    tester,
  ) async {
    await openMovieMenu(tester);

    expect(find.text('Movie Menu'), findsOneWidget);
    expect(find.byType(MovieCard), findsNWidgets(2));
    expect(find.text('Red Notice'), findsOneWidget);
    expect(find.text('72 Hours'), findsOneWidget);
    expect(find.text('Book Now'), findsNWidgets(2));
  });

  testWidgets('Red Notice opens and shows booking feedback', (tester) async {
    await openMovieMenu(tester);

    final redNoticeButton = bookingButtonFor('Red Notice');
    await tester.ensureVisible(redNoticeButton);
    await tester.tap(redNoticeButton);
    await tester.pumpAndSettle();

    expect(find.byType(MovieListing), findsOneWidget);
    expect(find.text('Red Notice'), findsOneWidget);
    expect(find.text('Screening time: 6:00 PM'), findsOneWidget);
    expect(find.text('Ticket price: £8.50'), findsOneWidget);

    final addToOrder = find.text('Add to order');
    await tester.ensureVisible(addToOrder);
    await tester.tap(addToOrder);
    await tester.pumpAndSettle();

    const bookingMessage = 'Added 1 tickets to the order';
    expect(find.text(bookingMessage), findsOneWidget);

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();

    expect(find.text('Movie Menu'), findsOneWidget);

    final seventyTwoHoursButton = bookingButtonFor('72 Hours');
    await tester.ensureVisible(seventyTwoHoursButton);
    await tester.tap(seventyTwoHoursButton);
    await tester.pumpAndSettle();

    expect(find.byType(MovieListing), findsOneWidget);
    expect(find.text('72 Hours'), findsOneWidget);
    expect(find.text('Screening time: 8:30 PM'), findsOneWidget);
    expect(find.text('Ticket price: £9.00'), findsOneWidget);
    expect(find.text('Tickets selected: 1'), findsOneWidget);
    expect(find.text(bookingMessage), findsNothing);
  });
}
