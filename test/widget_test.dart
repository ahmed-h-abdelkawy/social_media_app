import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:social_media_app/app.dart';
import 'package:social_media_app/features/auth/views/pages/auth_page.dart';

void main() {
  testWidgets('App starts on the auth page', skip: true, (tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();

    await tester.pumpWidget(SocialMediaApp(prefs: prefs));
    await tester.pumpAndSettle();

    expect(find.byType(AuthPage), findsOneWidget);
  });
}
