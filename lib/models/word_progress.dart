class WordProgress {
  final String word;
  int repetitions;
  int intervalDays;
  double easeFactor;
  DateTime? lastReviewed;
  DateTime nextReviewDate;

  WordProgress({
    required this.word,
    this.repetitions = 0,
    this.intervalDays = 0,
    this.easeFactor = 2.5,
    this.lastReviewed,
    DateTime? nextReviewDate,
  }) : nextReviewDate = nextReviewDate ?? DateTime.now();
}