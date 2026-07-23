import '../database/db_helper.dart';
import '../models/iq_result_model.dart';

class IQRepository {
  final DBHelper _dbHelper = DBHelper.instance;

  Future<int> insertResult(IQResultModel result) async {
    final db = await _dbHelper.database;
    return await db.insert('iq_test_results', result.toMap());
  }

  Future<List<IQResultModel>> getResultsForUser(int userId) async {
    final db = await _dbHelper.database;
    final maps = await db.query(
      'iq_test_results',
      where: 'user_id = ?',
      whereArgs: [userId],
      orderBy: 'tested_at ASC',
    );
    return maps.map((map) => IQResultModel.fromMap(map)).toList();
  }

  Future<IQResultModel?> getLatestResult(int userId) async {
    final db = await _dbHelper.database;
    final maps = await db.query(
      'iq_test_results',
      where: 'user_id = ?',
      whereArgs: [userId],
      orderBy: 'tested_at DESC',
      limit: 1,
    );
    if (maps.isNotEmpty) {
      return IQResultModel.fromMap(maps.first);
    }
    return null;
  }

  Future<IQResultModel?> getBaselineResult(int userId) async {
    final db = await _dbHelper.database;
    final maps = await db.query(
      'iq_test_results',
      where: 'user_id = ?',
      whereArgs: [userId],
      orderBy: 'tested_at ASC',
      limit: 1,
    );
    if (maps.isNotEmpty) {
      return IQResultModel.fromMap(maps.first);
    }
    return null;
  }
}
