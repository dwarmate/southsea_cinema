import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:southsea_cinema/views/settings_view.dart';

void main() {
  testWidgets('validates the form and saves profile edits', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: SettingsView()));

    final saveButton = find.text('Save profile');

    await tester.tap(saveButton);
    await tester.pump();

    expect(find.text('Enter your name'), findsOneWidget);
    expect(find.text('Enter a valid email address'), findsOneWidget);

    final nameField = find.widgetWithText(TextFormField, 'Full name');
    final emailField = find.widgetWithText(TextFormField, 'Email address');

    await tester.enterText(nameField, 'Alex Smith');
    await tester.enterText(emailField, 'alex@example.com');
    await tester.tap(saveButton);
    await tester.pump();

    expect(
      find.text('Saved profile: Alex Smith (alex@example.com)'),
      findsOneWidget,
    );

    await tester.enterText(emailField, 'alex.new@example.com');
    await tester.tap(saveButton);
    await tester.pump();

    expect(
      find.text('Saved profile: Alex Smith (alex.new@example.com)'),
      findsOneWidget,
    );
  });
}
