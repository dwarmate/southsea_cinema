import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';
import 'package:southsea_cinema/views/settings_view.dart';

void main() {
  setUp(() {
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.empty();
  });

  testWidgets('validates the form and saves profile edits', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: SettingsView()));
    await tester.pumpAndSettle();

    final saveButton = find.text('Save profile');
    final nameField = find.widgetWithText(TextFormField, 'Full name');
    final emailField = find.widgetWithText(TextFormField, 'Email address');

    await tester.tap(saveButton);
    await tester.pumpAndSettle();

    expect(find.text('Enter your name'), findsOneWidget);
    expect(find.text('Enter a valid email address'), findsOneWidget);

    await tester.enterText(nameField, 'Alex Smith');
    await tester.enterText(emailField, 'alex@example.com');
    await tester.tap(saveButton);
    await tester.pumpAndSettle();

    expect(
      find.text('Saved profile: Alex Smith (alex@example.com)'),
      findsOneWidget,
    );

    await tester.enterText(emailField, 'alex.new@example.com');
    await tester.tap(saveButton);
    await tester.pumpAndSettle();

    expect(
      find.text('Saved profile: Alex Smith (alex.new@example.com)'),
      findsOneWidget,
    );
  });

  testWidgets('loads, saves and reopens the customer profile', (tester) async {
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.withData(<String, Object>{
      prefName: 'Alex Smith',
      prefEmail: 'alex@example.com',
      prefNewsletter: true,
    });

    await tester.pumpWidget(const MaterialApp(home: SettingsView()));
    await tester.pumpAndSettle();

    final newsletterSwitch = find.byType(SwitchListTile);

    expect(find.text('Alex Smith'), findsOneWidget);
    expect(find.text('alex@example.com'), findsOneWidget);
    expect(tester.widget<SwitchListTile>(newsletterSwitch).value, isTrue);

    final emailField = find.widgetWithText(TextFormField, 'Email address');
    await tester.enterText(emailField, 'alex.new@example.com');
    await tester.tap(find.text('Receive email news'));
    await tester.pumpAndSettle();

    final saveButton = find.text('Save profile');
    await tester.ensureVisible(saveButton);
    await tester.tap(saveButton);
    await tester.pumpAndSettle();

    final preferences = SharedPreferencesAsync();
    expect(await preferences.getString(prefName), 'Alex Smith');
    expect(await preferences.getString(prefEmail), 'alex.new@example.com');
    expect(await preferences.getBool(prefNewsletter), isFalse);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpWidget(const MaterialApp(home: SettingsView()));
    await tester.pumpAndSettle();

    expect(find.text('Alex Smith'), findsOneWidget);
    expect(find.text('alex.new@example.com'), findsOneWidget);
    expect(tester.widget<SwitchListTile>(newsletterSwitch).value, isFalse);
  });
}
