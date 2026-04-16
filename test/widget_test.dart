import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:show_way/data/repositories/auth_repository_impl.dart';
import 'package:show_way/data/repositories/obstacle_navigation_repository_impl.dart';
import 'package:show_way/presentation/show_way_app.dart';

void main() {
  testWidgets(
      'Auth gateway shows Determ-sight title and sign-in mode', (tester) async {
    TestWidgetsFlutterBinding.ensureInitialized();
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();

    await tester.pumpWidget(
      DetermSightApp(
        authRepository: AuthRepositoryImpl(prefs),
        navigationRepository: ObstacleNavigationRepositoryImpl(),
      ),
    );
    await tester.pump();

    expect(find.text('Determ-sight'), findsOneWidget);
    expect(find.text('Welcome back'), findsOneWidget);
  });
}
