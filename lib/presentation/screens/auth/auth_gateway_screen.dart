import 'package:flutter/material.dart';

import '../../../domain/repositories/auth_repository.dart';
import 'sign_in_panel.dart';
import 'sign_up_wizard.dart';

enum _AuthMode { signIn, signUp }

class AuthGatewayScreen extends StatefulWidget {
  const AuthGatewayScreen({
    super.key,
    required this.authRepository,
    required this.onSignedIn,
  });

  final AuthRepository authRepository;
  final VoidCallback onSignedIn;

  @override
  State<AuthGatewayScreen> createState() => _AuthGatewayScreenState();
}

class _AuthGatewayScreenState extends State<AuthGatewayScreen> {
  _AuthMode _mode = _AuthMode.signIn;

  @override
  Widget build(BuildContext context) {
    final top = MediaQuery.paddingOf(context).top;
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      resizeToAvoidBottomInset: true,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _AuthHeroHeader(topInset: top),
          Expanded(
            child: Transform.translate(
              offset: const Offset(0, -20),
              child: Material(
                color: scheme.surface,
                elevation: 2,
                shadowColor: Colors.black26,
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(28),
                ),
                clipBehavior: Clip.antiAlias,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 28, 20, 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Semantics(
                        label: 'Choose sign in or create account',
                        child: SegmentedButton<_AuthMode>(
                          segments: const [
                            ButtonSegment(
                              value: _AuthMode.signIn,
                              label: Text('Sign in'),
                              icon: Icon(Icons.login_rounded),
                            ),
                            ButtonSegment(
                              value: _AuthMode.signUp,
                              label: Text('Sign up'),
                              icon: Icon(Icons.person_add_rounded),
                            ),
                          ],
                          selected: {_mode},
                          onSelectionChanged: (s) =>
                              setState(() => _mode = s.first),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Expanded(
                        child: AnimatedSwitcher(
                          duration: const Duration(milliseconds: 280),
                          switchInCurve: Curves.easeOutCubic,
                          switchOutCurve: Curves.easeInCubic,
                          child: _mode == _AuthMode.signIn
                              ? KeyedSubtree(
                                  key: const ValueKey('in'),
                                  child: SignInPanel(
                                    authRepository: widget.authRepository,
                                    onSignedIn: widget.onSignedIn,
                                  ),
                                )
                              : KeyedSubtree(
                                  key: const ValueKey('up'),
                                  child: SignUpWizard(
                                    authRepository: widget.authRepository,
                                    onSignedUp: widget.onSignedIn,
                                  ),
                                ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _AuthHeroHeader extends StatelessWidget {
  const _AuthHeroHeader({required this.topInset});

  final double topInset;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return DecoratedBox(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF0D47A1), Color(0xFF283593), Color(0xFF4527A0)],
        ),
      ),
      child: Padding(
        padding: EdgeInsets.fromLTRB(24, topInset + 20, 24, 40),
        child: Semantics(
          header: true,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(
                Icons.explore_rounded,
                size: 40,
                color: Colors.white.withValues(alpha: 0.92),
              ),
              const SizedBox(height: 14),
              Text(
                'Determ-sight',
                style: theme.textTheme.headlineMedium?.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.5,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Navigation built for blind and low-vision travelers — '
                'clear audio, camera preview, and maps in one place.',
                style: theme.textTheme.bodyLarge?.copyWith(
                  color: Colors.white.withValues(alpha: 0.88),
                  height: 1.35,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
