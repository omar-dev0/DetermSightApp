import 'package:flutter/material.dart';

import '../domain/repositories/auth_repository.dart';
import '../domain/repositories/obstacle_navigation_repository.dart';
import 'screens/auth/auth_gateway_screen.dart';
import 'screens/navigation_home_screen.dart';

class DetermSightApp extends StatelessWidget {
  const DetermSightApp({
    super.key,
    required this.authRepository,
    required this.navigationRepository,
  });

  final AuthRepository authRepository;
  final ObstacleNavigationRepository navigationRepository;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Determ-sight',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF1A237E),
          brightness: Brightness.light,
          dynamicSchemeVariant: DynamicSchemeVariant.fidelity,
        ),
        useMaterial3: true,
        visualDensity: VisualDensity.standard,
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: BorderSide(
              color: Colors.grey.shade400.withValues(alpha: 0.5),
            ),
          ),
        ),
        filledButtonTheme: FilledButtonThemeData(
          style: FilledButton.styleFrom(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
          ),
        ),
        outlinedButtonTheme: OutlinedButtonThemeData(
          style: OutlinedButton.styleFrom(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
          ),
        ),
      ),
      home: ShowWayRoot(
        authRepository: authRepository,
        navigationRepository: navigationRepository,
      ),
    );
  }
}

class ShowWayRoot extends StatefulWidget {
  const ShowWayRoot({
    super.key,
    required this.authRepository,
    required this.navigationRepository,
  });

  final AuthRepository authRepository;
  final ObstacleNavigationRepository navigationRepository;

  @override
  State<ShowWayRoot> createState() => _ShowWayRootState();
}

class _ShowWayRootState extends State<ShowWayRoot> {
  late bool _signedIn;

  @override
  void initState() {
    super.initState();
    _signedIn = widget.authRepository.isSignedIn;
  }

  @override
  Widget build(BuildContext context) {
    if (_signedIn) {
      return NavigationHomeScreen(
        authRepository: widget.authRepository,
        navigationRepository: widget.navigationRepository,
        onSignedOut: () => setState(() => _signedIn = false),
      );
    }
    return AuthGatewayScreen(
      authRepository: widget.authRepository,
      onSignedIn: () => setState(() => _signedIn = true),
    );
  }
}
