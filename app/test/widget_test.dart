import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:devly_app/main.dart';

void main() {
  testWidgets('onboarding track picker renders and Continue advances',
      (WidgetTester tester) async {
    await tester.pumpWidget(const ProviderScope(child: DevlyApp()));
    await tester.pumpAndSettle();

    expect(find.text('What do you want to build?'), findsOneWidget);
    expect(find.text('Python'), findsOneWidget);
    expect(find.text('JavaScript'), findsOneWidget);

    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();

    expect(find.text('How much time a day?'), findsOneWidget);
  });
}
