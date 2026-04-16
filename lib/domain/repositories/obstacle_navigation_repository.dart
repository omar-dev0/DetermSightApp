import '../entities/navigation_instruction.dart';

/// Feeds turn-by-turn / obstacle guidance. Later: video upload + API.
abstract class ObstacleNavigationRepository {
  /// Mock or live instructions for the current route session.
  Future<List<NavigationInstruction>> getCurrentInstructions();
}
