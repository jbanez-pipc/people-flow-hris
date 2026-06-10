import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:people_flow_hris/main.dart';

void main() {
  testWidgets('App launches to the splash screen', (WidgetTester tester) async {
    await tester.pumpWidget(const PeopleFlowMaterialApp());
    await tester.pump();

    expect(find.text('Get Started'), findsOneWidget);

    final richTexts = tester.widgetList<RichText>(find.byType(RichText));
    expect(richTexts.any((rt) => rt.text.toPlainText().contains('PeopleFlow')), isTrue);
  });
}
