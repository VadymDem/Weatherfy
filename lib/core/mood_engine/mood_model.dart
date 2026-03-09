class MoodModel {
  final double energy;
  final double valence;

  const MoodModel({
    required this.energy,
    required this.valence,
  });

  @override
  String toString() => 'Mood(energy: $energy, valence: $valence)';
}