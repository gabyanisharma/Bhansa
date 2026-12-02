class Recipe {
  final String title;
  final String imagePath;
  final int minutes;
  final String difficulty;
  final int matchPercent;
  final String? tag;

  const Recipe({
    required this.title,
    required this.imagePath,
    required this.minutes,
    required this.difficulty,
    this.matchPercent = 0,
    this.tag,
  });
}