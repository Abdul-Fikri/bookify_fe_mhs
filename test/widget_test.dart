import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:bookify_fe_mhs/main.dart';

void main() {
  testWidgets('Redirects to login page when unauthenticated', (tester) async {
    SharedPreferences.setMockInitialValues({});

    await tester.pumpWidget(const MyApp());
    await tester.pumpAndSettle();

    expect(find.text('LOGIN PAGE'), findsOneWidget);
    expect(find.text('LOGIN'), findsOneWidget);
  });
}
