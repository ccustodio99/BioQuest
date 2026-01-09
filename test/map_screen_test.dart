import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:bioquest/features/map/map_screen.dart';

void main() {
  testWidgets('MapScreen shows placeholder message', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: MapScreen()));

    expect(find.text('Map screen placeholder'), findsOneWidget);
  });
}
