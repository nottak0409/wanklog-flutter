import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:wankolog/main.dart';

void main() {
  testWidgets('App launches successfully', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const ProviderScope(child: WankologApp()));

    // Verify that the app launches with the home screen
    expect(find.text('わんこログ'), findsOneWidget);
    expect(find.text('ホーム'), findsOneWidget);
  });
}