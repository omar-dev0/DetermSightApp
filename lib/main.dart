import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'data/repositories/auth_repository_impl.dart';
import 'data/repositories/obstacle_navigation_repository_impl.dart';
import 'presentation/show_way_app.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();
  runApp(
    DetermSightApp(
      authRepository: AuthRepositoryImpl(prefs),
      navigationRepository: ObstacleNavigationRepositoryImpl(),
    ),
  );
}
