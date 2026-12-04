import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/study_session.dart';
import '../models/study_task.dart';

class GameState extends ChangeNotifier {
  static const _tasksKey = 'sq_tasks_v2';
  static const _sessionsKey = 'sq_sessions_v1';
  static const _xpKey = 'sq_xp_v2';
  static const _coinsKey = 'sq_coins_v2';
  static const _streakKey = 'sq_streak_v2';
  static const _lastActiveKey = 'sq_last_active_v2';
  static const _ownedKey = 'sq_owned_v2';
  static const _claimedKey = 'sq_claimed_v2';

  List<StudyTask> _tasks = [];
  List<StudySession> _sessions = [];
  int xp = 0;
  int coins = 0;
  int streak = 0;
  Set<String> ownedItems = {};
  Set<String> _claimedRewards = {};
  String? _lastActiveDate;
  bool isLoaded = false;

  List<StudyTask> get tasks => List.unmodifiable(_tasks);
  List<StudySession> get sessions => List.unmodifiable(_sessions);

  int get level {
    var remaining = xp;
    var currentLevel = 1;
    var threshold = 250;
    while (remaining >= threshold) {
      remaining -= threshold;
      currentLevel++;
      threshold = 250 + ((currentLevel - 1) * 50);
    }
    return currentLevel;
  }

  int get xpPerLevel => 250 + ((level - 1) * 50);

  int get xpInLevel {
    var remaining = xp;
    var threshold = 250;
    for (var currentLevel = 1; currentLevel < level; currentLevel++) {
      remaining -= threshold;
      threshold = 250 + (currentLevel * 50);
    }
    return remaining;
  }

  double get levelProgress => xpInLevel / xpPerLevel;
  int get completedTasks => _tasks.where((task) => task.isDone).length;
  int get totalTasks => _tasks.length;
  int get totalFocusMinutes =>
      _sessions.fold(0, (sum, session) => sum + session.durationMinutes);
  int get todayMinutes => sessionsForDay(DateTime.now())
      .fold(0, (sum, session) => sum + session.durationMinutes);
  int get completedSessions => _sessions.length;

  List<int> get lastSevenDaysMinutes => List.generate(7, (index) {
        final date = DateTime.now().subtract(Duration(days: 6 - index));
        return sessionsForDay(date)
            .fold(0, (sum, session) => sum + session.durationMinutes);
      });

  List<StudySession> sessionsForDay(DateTime date) => _sessions
      .where((session) =>
          session.startedAt.year == date.year &&
          session.startedAt.month == date.month &&
          session.startedAt.day == date.day)
      .toList();

  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    _tasks = _decodeList(prefs.getString(_tasksKey))
        .map(StudyTask.fromMap)
        .toList();
    _sessions = _decodeList(prefs.getString(_sessionsKey))
        .map(StudySession.fromMap)
        .toList()
      ..sort((a, b) => b.startedAt.compareTo(a.startedAt));
    xp = prefs.getInt(_xpKey) ?? 0;
    coins = prefs.getInt(_coinsKey) ?? 0;
    streak = prefs.getInt(_streakKey) ?? 0;
    _lastActiveDate = prefs.getString(_lastActiveKey);
    ownedItems = (prefs.getStringList(_ownedKey) ?? <String>[]).toSet();
    _claimedRewards = (prefs.getStringList(_claimedKey) ?? <String>[]).toSet();
    isLoaded = true;
    notifyListeners();
  }

  List<Map<String, dynamic>> _decodeList(String? raw) {
    if (raw == null) return [];
    try {
      final decoded = jsonDecode(raw) as List<dynamic>;
      return decoded
          .map((item) => Map<String, dynamic>.from(item as Map))
          .toList();
    } catch (_) {
      return [];
    }
  }

  Future<void> addTask({
    required String title,
    required String subject,
    required int minutes,
    required String priority,
  }) async {
    final cleanTitle = title.trim();
    if (cleanTitle.isEmpty || minutes <= 0) return;
    _tasks.insert(
      0,
      StudyTask(
        id: DateTime.now().microsecondsSinceEpoch.toString(),
        title: cleanTitle,
        subject: subject,
        minutes: minutes,
        priority: priority,
        createdAt: DateTime.now(),
      ),
    );
    await _save();
    notifyListeners();
  }

  Future<void> deleteTask(String id) async {
    _tasks.removeWhere((task) => task.id == id);
    await _save();
    notifyListeners();
  }

  Future<void> completeTask(String id) async {
    final index = _tasks.indexWhere((task) => task.id == id);
    if (index < 0 || _tasks[index].isDone) return;
    _tasks[index].isDone = true;
    xp += 35;
    coins += 12;
    _registerActiveDay();
    await _save();
    notifyListeners();
  }

  Future<StudySession?> rewardFocusSession({
    required String sessionId,
    required DateTime startedAt,
    required int minutes,
    required String subject,
  }) async {
    if (minutes <= 0 ||
        minutes > 180 ||
        _sessions.any((session) => session.id == sessionId) ||
        _claimedRewards.contains(sessionId)) {
      return null;
    }
    final awardedXp = (minutes / 2).round().clamp(10, 100).toInt();
    final awardedCoins = (minutes / 10).round().clamp(1, 20).toInt();
    final session = StudySession(
      id: sessionId,
      startedAt: startedAt,
      durationMinutes: minutes,
      subject: subject,
      xpAwarded: awardedXp,
      coinsAwarded: awardedCoins,
    );
    _sessions.insert(0, session);
    _claimedRewards.add(sessionId);
    xp += awardedXp;
    coins += awardedCoins;
    _registerActiveDay();
    await _save();
    notifyListeners();
    return session;
  }

  Future<bool> deleteSession(String id) async {
    final index = _sessions.indexWhere((session) => session.id == id);
    if (index < 0) return false;
    final removed = _sessions.removeAt(index);
    xp = (xp - removed.xpAwarded).clamp(0, 1 << 30);
    coins = (coins - removed.coinsAwarded).clamp(0, 1 << 30);
    _claimedRewards.remove(id);
    await _save();
    notifyListeners();
    return true;
  }

  void _registerActiveDay() {
    final now = DateTime.now();
    final today = _dateKey(now);
    final yesterday = _dateKey(now.subtract(const Duration(days: 1)));
    if (_lastActiveDate == today) return;
    streak = _lastActiveDate == yesterday ? streak + 1 : 1;
    _lastActiveDate = today;
  }

  String _dateKey(DateTime date) =>
      '${date.year.toString().padLeft(4, '0')}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';

  Future<bool> buyItem(String id, int price) async {
    if (price < 0 || ownedItems.contains(id) || coins < price) return false;
    coins -= price;
    ownedItems.add(id);
    await _save();
    notifyListeners();
    return true;
  }

  Map<String, dynamic> exportBackup() => {
        'schemaVersion': 1,
        'exportedAt': DateTime.now().toIso8601String(),
        'xp': xp,
        'coins': coins,
        'streak': streak,
        'lastActiveDate': _lastActiveDate,
        'tasks': _tasks.map((task) => task.toMap()).toList(),
        'sessions': _sessions.map((session) => session.toMap()).toList(),
        'ownedItems': ownedItems.toList(),
        'claimedRewards': _claimedRewards.toList(),
      };

  Future<bool> importBackup(Map<String, dynamic> backup) async {
    if (backup['schemaVersion'] != 1 ||
        backup['tasks'] is! List ||
        backup['sessions'] is! List ||
        backup['xp'] is! num ||
        backup['coins'] is! num ||
        backup['streak'] is! num) {
      return false;
    }
    try {
      final tasks = (backup['tasks'] as List)
          .map((item) =>
              StudyTask.fromMap(Map<String, dynamic>.from(item as Map)))
          .toList();
      final sessions = (backup['sessions'] as List)
          .map((item) =>
              StudySession.fromMap(Map<String, dynamic>.from(item as Map)))
          .toList();
      _tasks = tasks;
      _sessions = sessions;
      xp = (backup['xp'] as num).toInt().clamp(0, 1 << 30);
      coins = (backup['coins'] as num).toInt().clamp(0, 1 << 30);
      streak = (backup['streak'] as num).toInt().clamp(0, 100000);
      _lastActiveDate = backup['lastActiveDate'] as String?;
      ownedItems = (backup['ownedItems'] as List? ?? <dynamic>[])
          .cast<String>()
          .toSet();
      _claimedRewards =
          (backup['claimedRewards'] as List? ?? <dynamic>[])
              .cast<String>()
              .toSet();
      await _save();
      notifyListeners();
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<void> clearAllData() async {
    _tasks.clear();
    _sessions.clear();
    ownedItems.clear();
    _claimedRewards.clear();
    xp = 0;
    coins = 0;
    streak = 0;
    _lastActiveDate = null;
    await _save();
    notifyListeners();
  }

  Future<void> _save() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _tasksKey,
      jsonEncode(_tasks.map((task) => task.toMap()).toList()),
    );
    await prefs.setString(
      _sessionsKey,
      jsonEncode(_sessions.map((session) => session.toMap()).toList()),
    );
    await prefs.setInt(_xpKey, xp);
    await prefs.setInt(_coinsKey, coins);
    await prefs.setInt(_streakKey, streak);
    await prefs.setStringList(_ownedKey, ownedItems.toList());
    await prefs.setStringList(_claimedKey, _claimedRewards.toList());
    if (_lastActiveDate != null) {
      await prefs.setString(_lastActiveKey, _lastActiveDate!);
    } else {
      await prefs.remove(_lastActiveKey);
    }
  }
}
