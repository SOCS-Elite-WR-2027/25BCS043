class SlotSuggestion {
  const SlotSuggestion({
    required this.startTime,
    required this.endTime,
    required this.score,
    required this.reasons,
  });

  final DateTime startTime;
  final DateTime endTime;
  final int score;
  final List<String> reasons;

  int get durationMinutes => endTime.difference(startTime).inMinutes;
}
