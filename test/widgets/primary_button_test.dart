import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:southsea_cinema/widgets/primary_button.dart';

void main() {
  testWidgets('shows the label and runs the callback when tapped', (
    tester,
  ) async {
    var taps = 0;

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: PrimaryButton(
            label: 'Book Now',
            onPressed: () {
              taps++;
            },
          ),
        ),
      ),
    );

    expect(find.text('Book Now'), findsOneWidget);

    await tester.tap(find.text('Book Now'));
    await tester.pump();

    expect(taps, 1);
  });
}
