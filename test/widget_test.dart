// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:save_up/main.dart';
import 'package:save_up/features/auth/presentation/auth_provider.dart';
import 'package:firebase_auth/firebase_auth.dart';

void main() {
  testWidgets('Login screen renders for a signed-out user',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          authStateProvider.overrideWith(
            (ref) => Stream<User?>.value(null),
          ),
        ],
        child: const SaveUpApp(),
      ),
    );
    await tester.pump();

    expect(find.text('SaveUp'), findsOneWidget);
    expect(find.text('Welcome back'), findsOneWidget);
    expect(find.text('Sign in'), findsOneWidget);
  });
}
