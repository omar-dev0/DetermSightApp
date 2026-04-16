import '../../domain/entities/navigation_instruction.dart';
import '../../domain/repositories/obstacle_navigation_repository.dart';

class ObstacleNavigationRepositoryImpl implements ObstacleNavigationRepository {
  @override
  Future<List<NavigationInstruction>> getCurrentInstructions() async {
    await Future<void>.delayed(const Duration(milliseconds: 300));
    return const [
      NavigationInstruction(
        title: 'Continue straight',
        detail: 'Path ahead is clear. Walk toward the next corner.',
        distanceMeters: 42,
      ),
      NavigationInstruction(
        title: 'Obstacle ahead',
        detail: 'Step left to avoid a low branch, then return to center.',
        distanceMeters: 8,
      ),
    ];
  }
}
