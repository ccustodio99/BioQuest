import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:bioquest/app/app.dart';

void main() {
  testWidgets('BioQuestApp shows the splash title', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const ProviderScope(child: BioQuestApp()));

    expect(find.text('BioQuest / Quiz Path'), findsOneWidget);
  });
}
