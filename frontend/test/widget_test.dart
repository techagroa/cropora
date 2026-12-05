import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:cropora/main.dart';

void main() {
  testWidgets('shows sign-in choices when signed out', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      CroporaApp(authStateChanges: Stream<User?>.value(null)),
    );
    await tester.pumpAndSettle();

    expect(find.text('Continue'), findsOneWidget);
    expect(find.text('Continue as Guest'), findsOneWidget);
    expect(find.text('Good morning, Guest'), findsNothing);
  });
}
