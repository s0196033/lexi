class LearningEvent {
  final String word;
  final bool isKnown;
  final DateTime reviewedAt;

  LearningEvent({
    required this.word,
    required this.isKnown,
    required this.reviewedAt,
  });

  // Преобразуем событие в Map
  Map<String, dynamic> toMap() {
    return {
      'word': word,
      'isKnown': isKnown,
      'reviewedAt': reviewedAt.toIso8601String(),
    };
  }

  // Создаём событие из Map
  factory LearningEvent.fromMap(Map<String, dynamic> map) {
    return LearningEvent(
      word: map['word'],
      isKnown: map['isKnown'],
      reviewedAt: DateTime.parse(map['reviewedAt']),
    );
  }
}