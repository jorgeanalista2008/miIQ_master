import '../database/db_helper.dart';
import '../models/activity_model.dart';

class ActivityRepository {
  final DBHelper _dbHelper = DBHelper.instance;

  Future<int> logActivity(ActivityModel activity) async {
    final db = await _dbHelper.database;
    return await db.insert('activity_logs', activity.toMap());
  }

  Future<List<ActivityModel>> getActivitiesForUser(int userId) async {
    final db = await _dbHelper.database;
    final maps = await db.query(
      'activity_logs',
      where: 'user_id = ?',
      whereArgs: [userId],
      orderBy: 'completed_at DESC',
    );
    return maps.map((map) => ActivityModel.fromMap(map)).toList();
  }

  Future<int> calculateStreakDays(int userId) async {
    final db = await _dbHelper.database;
    final maps = await db.rawQuery('''
      SELECT DISTINCT DATE(completed_at) as activity_date
      FROM activity_logs
      WHERE user_id = ?
      ORDER BY activity_date DESC
    ''', [userId]);

    if (maps.isEmpty) return 0;

    int streak = 0;
    DateTime now = DateTime.now();
    DateTime today = DateTime(now.year, now.month, now.day);

    for (var row in maps) {
      String dateStr = row['activity_date'] as String;
      DateTime actDate = DateTime.parse(dateStr);
      DateTime checkDate = today.subtract(Duration(days: streak));

      // Allow today or yesterday as start of streak
      if (streak == 0 && actDate.isBefore(today.subtract(const Duration(days: 1)))) {
        break;
      }

      if (actDate.year == checkDate.year &&
          actDate.month == checkDate.month &&
          actDate.day == checkDate.day) {
        streak++;
      } else if (streak == 0 &&
          actDate.year == today.subtract(const Duration(days: 1)).year &&
          actDate.month == today.subtract(const Duration(days: 1)).month &&
          actDate.day == today.subtract(const Duration(days: 1)).day) {
        streak++;
      } else {
        break;
      }
    }

    return streak;
  }
}
