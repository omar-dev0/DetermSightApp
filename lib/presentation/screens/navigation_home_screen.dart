import 'package:flutter/material.dart';

import '../../domain/entities/navigation_instruction.dart';
import '../../domain/repositories/auth_repository.dart';
import '../../domain/repositories/obstacle_navigation_repository.dart';
import '../widgets/camera_preview_panel.dart';
import '../widgets/maps_with_directions_stack.dart';

class NavigationHomeScreen extends StatefulWidget {
  const NavigationHomeScreen({
    super.key,
    required this.authRepository,
    required this.navigationRepository,
    required this.onSignedOut,
  });

  final AuthRepository authRepository;
  final ObstacleNavigationRepository navigationRepository;
  final VoidCallback onSignedOut;

  @override
  State<NavigationHomeScreen> createState() => _NavigationHomeScreenState();
}

class _NavigationHomeScreenState extends State<NavigationHomeScreen> {
  List<NavigationInstruction> _instructions = const [];
  bool _loadingInstructions = true;

  @override
  void initState() {
    super.initState();
    _loadInstructions();
  }

  Future<void> _loadInstructions() async {
    setState(() => _loadingInstructions = true);
    try {
      final list = await widget.navigationRepository.getCurrentInstructions();
      if (!mounted) return;
      setState(() {
        _instructions = list;
        _loadingInstructions = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => _loadingInstructions = false);
    }
  }

  Future<void> _signOut() async {
    await widget.authRepository.signOut();
    if (!mounted) return;
    widget.onSignedOut();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final profile = widget.authRepository.currentProfile;
    final name = profile?.displayName ?? 'Traveler';

    return Scaffold(
      appBar: AppBar(
        title: Semantics(
          header: true,
          label: 'Walk view. Signed in as $name',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('Walk view'),
              Text(
                name,
                style: theme.textTheme.titleSmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
        actions: [
          Semantics(
            button: true,
            label: 'Sign out of Determ-sight',
            child: IconButton(
              icon: const Icon(Icons.logout_rounded),
              tooltip: 'Sign out',
              onPressed: _signOut,
            ),
          ),
        ],
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            flex: 3,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 8, 12, 6),
              child: DecoratedBox(
                decoration: BoxDecoration(
                  border: Border.all(color: theme.colorScheme.outlineVariant),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const CameraPreviewPanel(),
              ),
            ),
          ),
          Expanded(
            flex: 1,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 6, 12, 12),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: _loadingInstructions
                    ? Semantics(
                        label: 'Loading directions',
                        child: const Center(child: CircularProgressIndicator()),
                      )
                    : MapsWithDirectionsStack(instructions: _instructions),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
