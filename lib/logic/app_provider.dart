import 'package:flutter/foundation.dart';
import '../data/models/user_model.dart';
import '../data/models/iq_result_model.dart';
import '../data/models/activity_model.dart';
import '../data/repositories/user_repository.dart';
import '../data/repositories/iq_repository.dart';
import '../data/repositories/activity_repository.dart';
import 'iq_engine.dart';
import 'recommendation_engine.dart';

class AppProvider extends ChangeNotifier {
  final UserRepository _userRepo = UserRepository();
  final IQRepository _iqRepo = IQRepository();
  final ActivityRepository _actRepo = ActivityRepository();

  bool _isLoading = true;
  bool get isLoading => _isLoading;

  bool _isDarkMode = true;
  bool get isDarkMode => _isDarkMode;

  void toggleTheme() {
    _isDarkMode = !_isDarkMode;
    notifyListeners();
  }

  UserModel? _currentUser;
  UserModel? get currentUser => _currentUser;

  IQResultModel? _baselineIQ;
  IQResultModel? get baselineIQ => _baselineIQ;

  IQResultModel? _latestIQ;
  IQResultModel? get latestIQ => _latestIQ;

  List<IQResultModel> _iqHistory = [];
  List<IQResultModel> get iqHistory => List.unmodifiable(_iqHistory);

  List<ActivityModel> _activities = [];
  List<ActivityModel> get activities => List.unmodifiable(_activities);

  int _streakDays = 0;
  int get streakDays => _streakDays;

  List<RecommendationCardItem> _recommendations = [];
  List<RecommendationCardItem> get recommendations => List.unmodifiable(_recommendations);

  bool get isOnboarded => _currentUser != null && _baselineIQ != null;

  int get iqDifference {
    if (_latestIQ == null || _baselineIQ == null) return 0;
    return _latestIQ!.iqScore - _baselineIQ!.iqScore;
  }

  Future<void> initialize() async {
    _isLoading = true;
    notifyListeners();

    try {
      _currentUser = await _userRepo.getCurrentUser();
      if (_currentUser != null) {
        final userId = _currentUser!.id!;
        _baselineIQ = await _iqRepo.getBaselineResult(userId);
        _latestIQ = await _iqRepo.getLatestResult(userId);
        _iqHistory = await _iqRepo.getResultsForUser(userId);
        _activities = await _actRepo.getActivitiesForUser(userId);
        _streakDays = await _actRepo.calculateStreakDays(userId);
        _recommendations = RecommendationEngine.generateRecommendations(
          latestIQ: _latestIQ,
          activities: _activities,
        );
      }
    } catch (e) {
      debugPrint('Error initializing AppProvider: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> registerUser({
    required String name,
    required int age,
    required String gender,
  }) async {
    final newUser = UserModel(
      name: name,
      age: age,
      gender: gender,
      createdAt: DateTime.now(),
    );

    final id = await _userRepo.createUser(newUser);
    _currentUser = UserModel(
      id: id,
      name: name,
      age: age,
      gender: gender,
      createdAt: newUser.createdAt,
    );
    notifyListeners();
  }

  Future<IQResultModel> saveIQTestResult({
    required int scoreRaw,
    required int totalQuestions,
    required int timeTakenSeconds,
  }) async {
    if (_currentUser == null) throw Exception('Usuario no registrado');

    final userId = _currentUser!.id!;
    final age = _currentUser!.age;

    final calculatedIQ = IQEngine.calculateIQ(
      scoreRaw: scoreRaw,
      totalQuestions: totalQuestions,
      userAge: age,
    );

    final result = IQResultModel(
      userId: userId,
      scoreRaw: scoreRaw,
      iqScore: calculatedIQ,
      timeTakenSeconds: timeTakenSeconds,
      testedAt: DateTime.now(),
    );

    final resultId = await _iqRepo.insertResult(result);
    final savedResult = IQResultModel(
      id: resultId,
      userId: userId,
      scoreRaw: scoreRaw,
      iqScore: calculatedIQ,
      timeTakenSeconds: timeTakenSeconds,
      testedAt: result.testedAt,
    );

    _latestIQ = savedResult;
    _baselineIQ ??= savedResult;
    _iqHistory = await _iqRepo.getResultsForUser(userId);
    _recommendations = RecommendationEngine.generateRecommendations(
      latestIQ: _latestIQ,
      activities: _activities,
    );

    notifyListeners();
    return savedResult;
  }

  Future<void> logActivity({
    required String type,
    required String name,
    required int durationMinutes,
  }) async {
    if (_currentUser == null) return;
    final userId = _currentUser!.id!;

    final activity = ActivityModel(
      userId: userId,
      activityType: type,
      activityName: name,
      durationMinutes: durationMinutes,
      completedAt: DateTime.now(),
    );

    await _actRepo.logActivity(activity);
    _activities = await _actRepo.getActivitiesForUser(userId);
    _streakDays = await _actRepo.calculateStreakDays(userId);
    _recommendations = RecommendationEngine.generateRecommendations(
      latestIQ: _latestIQ,
      activities: _activities,
    );

    notifyListeners();
  }
}
