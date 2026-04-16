/// Turn-by-turn style hint produced by navigation / obstacle analysis.
class NavigationInstruction {
  const NavigationInstruction({
    required this.title,
    required this.detail,
    this.distanceMeters,
  });

  final String title;
  final String detail;
  final int? distanceMeters;
}
