import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:hirehub/main.dart';

void main() {
  testWidgets('HireHub app smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(const HireHubApp());
    expect(find.byType(MaterialApp), findsOneWidget);
  });
}
