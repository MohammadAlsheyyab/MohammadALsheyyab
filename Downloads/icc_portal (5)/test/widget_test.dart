import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:icc_portal/main.dart';

void main() {
  testWidgets('renders the ICC Portal app', (WidgetTester tester) async {
    await tester.pumpWidget(const ICCPortalApp());
    await tester.pump();
    await tester.pump(const Duration(seconds: 2));
    await tester.pump(const Duration(seconds: 1));
    await tester.pump(const Duration(seconds: 1));

    expect(find.byType(MaterialApp), findsOneWidget);
  });
}
