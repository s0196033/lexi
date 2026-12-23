
class SavedDeckWord {
  final String deckId;
  final String english;
  final String transcription;
  final String translation;
  final String example;
  final String exampleTranslation;

  // Дополнительные данные пользовательского слова.
  // Для старых записей эти поля могут отсутствовать.
  final String? customWordId;
  final String? imagePath;

  const SavedDeckWord({
    required this.deckId,
    required this.english,
    required this.transcription,
    required this.translation,
    required this.example,
    required this.exampleTranslation,
    this.customWordId,
    this.imagePath,
  });

  Map<String, dynamic> toMap() => {
    'deckId': deckId,
    'english': english,
    'transcription': transcription,
    'translation': translation,
    'example': example,
    'exampleTranslation': exampleTranslation,
    'customWordId': customWordId,
    'imagePath': imagePath,
  };

  factory SavedDeckWord.fromMap(Map<String, dynamic> map) {
    return SavedDeckWord(
      deckId: map['deckId'] ?? '',
      english: map['english'] ?? '',
      transcription: map['transcription'] ?? '',
      translation: map['translation'] ?? '',
      example: map['example'] ?? '',
      exampleTranslation: map['exampleTranslation'] ?? '',
      customWordId: map['customWordId'],
      imagePath: map['imagePath'],
    );
  }
}
