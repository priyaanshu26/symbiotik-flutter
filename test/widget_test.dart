import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:jobsphere/main.dart';

void main() {
  testWidgets('JobSphere app smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(const JobSphereApp());
    expect(find.byType(MaterialApp), findsOneWidget);
  });
}
