class CustomWord {
  final String id;
  final String english;
  final String transcription;
  final String translation;
  final String example;
  final String exampleTranslation;
  final String? imagePath;

  const CustomWord({
    required this.id,
    required this.english,
    required this.transcription,
    required this.translation,
    required this.example,
    required this.exampleTranslation,
    this.imagePath,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'english': english,
      'transcription': transcription,
      'translation': translation,
      'example': example,
      'exampleTranslation': exampleTranslation,
      'imagePath': imagePath,
    };
  }

  factory CustomWord.fromMap(Map<String, dynamic> map) {
    return CustomWord(
      id: map['id'] ?? '',
      english: map['english'] ?? '',
      transcription: map['transcription'] ?? '',
      translation: map['translation'] ?? '',
      example: map['example'] ?? '',
      exampleTranslation: map['exampleTranslation'] ?? '',
      imagePath: map['imagePath'],
    );
  }

  CustomWord copyWith({
    String? english,
    String? transcription,
    String? translation,
    String? example,
    String? exampleTranslation,
    String? imagePath,
    bool removeImage = false,
  }) {
    return CustomWord(
      id: id,
      english: english ?? this.english,
      transcription: transcription ?? this.transcription,
      translation: translation ?? this.translation,
      example: example ?? this.example,
      exampleTranslation:
      exampleTranslation ?? this.exampleTranslation,
      imagePath: removeImage ? null : imagePath ?? this.imagePath,
    );
  }
}