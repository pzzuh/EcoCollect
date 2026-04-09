import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:ecocollect/app/ecocollect_app.dart';

void main() {
  testWidgets('EcoCollect boots to Login screen', (WidgetTester tester) async {
    await tester.pumpWidget(const ProviderScope(child: EcoCollectApp()));
    await tester.pumpAndSettle();

    // App should start on the login screen since no user is authenticated.
    expect(find.textContaining('Login'), findsWidgets);
    expect(find.textContaining('Sign In'), findsOneWidget);
  });
}
