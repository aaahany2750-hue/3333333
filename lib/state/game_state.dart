import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/study_task.dart';

class GameState extends ChangeNotifier {
  static const _tasksKey = 'sq_tasks_v1';
  static const _xpKey = 'sq_xp_v1';
  static const _coinsKey = 'sq_coins_v1';
  static const _streakKey = 'sq_streak_v1';
  static const _logKey = 'sq_log_v1';
  static const _ownedKey = 'sq_owned_v1';
  static const _lastActiveKey = 'sq_last_active_v1';

  List<StudyTask> _tasks = [];
  int xp = 120;
  int coins = 75;
  int streak = 1;
  Map<String, int> dailyMinutes = {};
  Set<String> ownedItems = {};
  String? _lastActiveDate;
  bool isLoaded = false;

  List<StudyTask> get tasks => List.unmodifiable(_tasks);
  int get level => (xp ~/ 250) + 1;
  int get xpInLevel => xp % 250;
  double get levelProgress => xpInLevel / 250;
  int get completedTasks => _tasks.where((task) => task.isDone).length;
  int get totalTasks => _tasks.length;
  int get todayMinutes => dailyMinutes[_dateKey(DateTime.now())] ?? 0;
  int get totalFocusMinutes =>
      dailyMinutes.values.fold<int>(0, (sum, value) => sum + value);

  List<int> get lastSevenDaysMinutes {
    final now = DateTime.now();
    return List.generate(7, (index) {
      final day = DateTime(now.year, now.month, now.day)
          .subtract(Duration(days: 6 - index));
      return dailyMinutes[_dateKey(day)] ?? 0;
    });
  }

  String _dateKey(DateTime date) =>
      '${date.year.toString().padLeft(4, '0')}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';

  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    final rawTasks = prefs.getString(_tasksKey);
    if (rawTasks != null) {
      try {
        final decoded = jsonDecode(rawTasks) as List<dynamic>;
        _tasks = decoded
            .map((item) =>
                StudyTask.fromMap(Map<String, dynamic>.from(item as Map)))
            .toList();
      } catch (_) {
        _tasks = [];
      }
    }
    xp = prefs.getInt(_xpKey) ?? xp;
    coins = prefs.getInt(_coinsKey) ?? coins;
    streak = prefs.getInt(_streakKey) ?? streak;
    _lastActiveDate = prefs.getString(_lastActiveKey);

    final rawLog = prefs.getString(_logKey);
    if (rawLog != null) {
      try {
        final decoded = jsonDecode(rawLog) as Map<String, dynamic>;
        dailyMinutes = decoded.map(
          (key, value) => MapEntry(key, (value as num).toInt()),
        );
      } catch (_) {
        dailyMinutes = {};
      }
    }
    ownedItems = (prefs.getStringList(_ownedKey) ?? []).toSet();
    isLoaded = true;
    notifyListeners();
  }

  Future<void> addTask({
    required String title,
    required String subject,
    required int minutes,
    required String priority,
  }) async {
    _tasks.insert(
      0,
      StudyTask(
        id: DateTime.now().microsecondsSinceEpoch.toString(),
        title: title.trim(),
        subject: subject,
        minutes: minutes,
        priority: priority,
      ),
    );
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

  Future<void> rewardFocusSession(int minutes) async {
    if (minutes <= 0) return;
    xp += (minutes / 2).round().clamp(10, 100).toInt();
    coins += (minutes / 10).round().clamp(1, 20).toInt();
    final key = _dateKey(DateTime.now());
    dailyMinutes[key] = (dailyMinutes[key] ?? 0) + minutes;
    _registerActiveDay();
    await _save();
    notifyListeners();
  }

  void _registerActiveDay() {
    final today = _dateKey(DateTime.now());
    final yesterday = _dateKey(DateTime.now().subtract(const Duration(days: 1)));
    if (_lastActiveDate == null) {
      _lastActiveDate = today;
    } else if (_lastActiveDate != today) {
      streak = _lastActiveDate == yesterday ? streak + 1 : 1;
      _lastActiveDate = today;
    }
  }

  Future<bool> buyItem(String id, int price) async {
    if (ownedItems.contains(id) || coins < price) return false;
    coins -= price;
    ownedItems.add(id);
    await _save();
    notifyListeners();
    return true;
  }

  Future<void> _save() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _tasksKey,
      jsonEncode(_tasks.map((task) => task.toMap()).toList()),
    );
    await prefs.setInt(_xpKey, xp);
    await prefs.setInt(_coinsKey, coins);
    await prefs.setInt(_streakKey, streak);
    await prefs.setString(_logKey, jsonEncode(dailyMinutes));
    await prefs.setStringList(_ownedKey, ownedItems.toList());
    if (_lastActiveDate != null) {
      await prefs.setString(_lastActiveKey, _lastActiveDate!);
    }
  }
}
