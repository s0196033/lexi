class WordProgress {
  final String word;
  int repetitions;
  int intervalDays;
  double easeFactor;
  DateTime? lastReviewed;
  DateTime nextReviewDate;

  //конструктор
  WordProgress({
    required this.word,
    this.repetitions = 0,
    this.intervalDays = 0,
    this.easeFactor = 2.5,
    this.lastReviewed,
    DateTime? nextReviewDate,
  }) : nextReviewDate = nextReviewDate ?? DateTime.now();

  // Преобразуем прогресс слова в Map
  Map<String, dynamic> toMap() {
    return {
      'word': word,
      'repetitions': repetitions,
      'intervalDays': intervalDays,
      'easeFactor': easeFactor,
      'lastReviewed': lastReviewed?.toIso8601String(),
      'nextReviewDate': nextReviewDate.toIso8601String(),
    };
  }

  // Создаём прогресс слова из Map
  factory WordProgress.fromMap(Map<String, dynamic> map) {
    return WordProgress(
      word: map['word'],
      repetitions: map['repetitions'],
      intervalDays: map['intervalDays'],
      easeFactor: (map['easeFactor'] as num).toDouble(),
      lastReviewed: map['lastReviewed'] == null
          ? null
          : DateTime.parse(map['lastReviewed']),
      nextReviewDate: DateTime.parse(map['nextReviewDate']),
    );
  }
}
