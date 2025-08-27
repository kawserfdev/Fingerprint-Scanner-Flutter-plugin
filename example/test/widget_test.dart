import 'package:flutter/material.dart';
import 'package:flutter_fingerprint_scanner_example/main.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('Renders the demo page', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const MyApp());

    // Verify that the title is rendered.
    expect(find.text('Fingerprint Scanner Demo'), findsOneWidget);

    // Verify that the initial status text is present.
    expect(find.text('Not initialized'), findsOneWidget);

    // Verify that the "Scan Fingerprint" button is present.
    expect(find.widgetWithText(ElevatedButton, 'Scan Fingerprint'), findsOneWidget);
  });
}
