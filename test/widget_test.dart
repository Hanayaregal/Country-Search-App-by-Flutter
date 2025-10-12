import 'package:flutter_test/flutter_test.dart';
import 'package:country_explorer_app/main.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'dart:convert';
import 'package:flutter/material.dart';

void main() {
  testWidgets('Country Explorer basic UI test', (WidgetTester tester) async {
    final mockClient = MockClient((request) async {
      return http.Response(json.encode([
        {
          "name": {"common": "Testland"},
          "capital": ["Test City"],
          "population": 12345,
          "languages": {"en": "English"},
          "flags": {"png": "https://via.placeholder.com/150"}
        }
      ]), 200);
    });

    await tester.pumpWidget(MaterialApp(
      home: CountryContinentNetworkPage(client: mockClient),
    ));

    await tester.pumpAndSettle();

    expect(find.byType(TextField), findsOneWidget);

    await tester.enterText(find.byType(TextField), "Testland");
    await tester.tap(find.text("Search"));
    await tester.pumpAndSettle();

    expect(find.text("Testland"), findsOneWidget);
    expect(find.text("Capital: Test City"), findsOneWidget);
  });
}
