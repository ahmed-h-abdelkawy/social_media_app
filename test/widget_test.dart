// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter_test/flutter_test.dart';
import 'package:social_media_app/app.dart';
import 'package:social_media_app/features/auth/views/pages/auth_page.dart';

void main() {
  testWidgets('App starts on the auth page', (tester) async {
    await tester.pumpWidget(const SocialMediaApp());
    await tester.pumpAndSettle();

    expect(find.byType(AuthPage), findsOneWidget);
  });
}
