class ActivityModel {
  final int? id;
  final int userId;
  final String activityType; // 'MENTAL' | 'PHYSICAL'
  final String activityName;
  final int durationMinutes;
  final DateTime completedAt;

  ActivityModel({
    this.id,
    required this.userId,
    required this.activityType,
    required this.activityName,
    required this.durationMinutes,
    required this.completedAt,
  });

  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'user_id': userId,
      'activity_type': activityType,
      'activity_name': activityName,
      'duration_minutes': durationMinutes,
      'completed_at': completedAt.toIso8601String(),
    };
  }

  factory ActivityModel.fromMap(Map<String, dynamic> map) {
    return ActivityModel(
      id: map['id'] as int?,
      userId: map['user_id'] as int,
      activityType: map['activity_type'] as String,
      activityName: map['activity_name'] as String,
      durationMinutes: map['duration_minutes'] as int,
      completedAt: DateTime.parse(map['completed_at'] as String),
    );
  }
}
