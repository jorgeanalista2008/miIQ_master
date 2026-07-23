class IQResultModel {
  final int? id;
  final int userId;
  final int scoreRaw;
  final int iqScore;
  final int timeTakenSeconds;
  final DateTime testedAt;

  IQResultModel({
    this.id,
    required this.userId,
    required this.scoreRaw,
    required this.iqScore,
    required this.timeTakenSeconds,
    required this.testedAt,
  });

  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'user_id': userId,
      'score_raw': scoreRaw,
      'iq_score': iqScore,
      'time_taken_seconds': timeTakenSeconds,
      'tested_at': testedAt.toIso8601String(),
    };
  }

  factory IQResultModel.fromMap(Map<String, dynamic> map) {
    return IQResultModel(
      id: map['id'] as int?,
      userId: map['user_id'] as int,
      scoreRaw: map['score_raw'] as int,
      iqScore: map['iq_score'] as int,
      timeTakenSeconds: map['time_taken_seconds'] as int,
      testedAt: DateTime.parse(map['tested_at'] as String),
    );
  }
}
