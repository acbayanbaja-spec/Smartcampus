import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('Smoke placeholder', (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(body: Text('Smart Campus test harness')),
      ),
    );
    expect(find.text('Smart Campus test harness'), findsOneWidget);
  });
}
