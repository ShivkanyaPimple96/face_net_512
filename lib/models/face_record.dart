// lib/models/face_record.dart

class FaceRecord {
  final int? id;
  final String name;
  final List<double> embedding;
  final String? imagePath;
  final DateTime createdAt;

  FaceRecord({
    this.id,
    required this.name,
    required this.embedding,
    this.imagePath,
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'embedding': embedding.join(','),
      'image_path': imagePath,
      'created_at': createdAt.toIso8601String(),
    };
  }

  factory FaceRecord.fromMap(Map<String, dynamic> map) {
    return FaceRecord(
      id: map['id'] as int?,
      name: map['name'] as String,
      embedding: (map['embedding'] as String)
          .split(',')
          .map(double.parse)
          .toList(),
      imagePath: map['image_path'] as String?,
      createdAt: DateTime.parse(map['created_at'] as String),
    );
  }
}

enum MatchVerdict { samePerson, uncertain, differentPerson }

class ComparisonResult {
  final double matchPercent;
  final double rawSimilarity;
  final MatchVerdict verdict;
  final String? errorMessage;
  final bool hasError;

  ComparisonResult({
    required this.matchPercent,
    required this.rawSimilarity,
    required this.verdict,
  }) : errorMessage = null,
       hasError = false;

  ComparisonResult.error(String message)
    : matchPercent = 0,
      rawSimilarity = 0,
      verdict = MatchVerdict.differentPerson,
      errorMessage = message,
      hasError = true;

  String get verdictLabel {
    switch (verdict) {
      case MatchVerdict.samePerson:
        return 'Same Person';
      case MatchVerdict.uncertain:
        return 'Uncertain';
      case MatchVerdict.differentPerson:
        return 'Different Person';
    }
  }

  String get percentLabel => '${matchPercent.toStringAsFixed(1)}%';
}
