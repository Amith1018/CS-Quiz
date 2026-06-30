import 'package:flutter/foundation.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../firebase/firestore_service.dart';
import '../notifications/reminder_notification_service.dart';

class UsageState extends ChangeNotifier {
  UsageState({
    FirebaseAuth? firebaseAuth,
    FirestoreService? firestoreService,
    ReminderNotificationService? reminderNotificationService,
  }) : _firebaseAuth = firebaseAuth ?? FirebaseAuth.instance,
       _firestoreService = firestoreService ?? FirestoreService(),
       _reminderNotificationService =
           reminderNotificationService ?? ReminderNotificationService.instance;

  static const _quizKey = 'usage_quiz_count';
  static const _interviewKey = 'usage_interview_count';
  static const _codingKey = 'usage_coding_count';
  static const _profileKey = 'usage_profile_count';
  static const _reminderHourKey = 'quiz_reminder_hour';
  static const _reminderMinuteKey = 'quiz_reminder_minute';
  static const _reminderSeenDayKey = 'quiz_reminder_seen_day';
  static const _reminderSoundKey = 'app_reminder_sound';
  static const _targetStartKey = 'target_start_at';

  int _quizCount = 0;
  int _interviewCount = 0;
  int _codingCount = 0;
  int _profileCount = 0;
  int? _reminderHour;
  int? _reminderMinute;
  String _reminderSound = 'alarm';
  String? _reminderSeenDay;
  DateTime? _targetStartAt;
  final FirebaseAuth _firebaseAuth;
  final FirestoreService _firestoreService;
  final ReminderNotificationService _reminderNotificationService;

  int get quizCount => _quizCount;
  int get interviewCount => _interviewCount;
  int get codingCount => _codingCount;
  int get profileCount => _profileCount;
  int? get reminderHour => _reminderHour;
  int? get reminderMinute => _reminderMinute;
  String get reminderSound => _reminderSound;
  bool get hasReminder => _reminderHour != null && _reminderMinute != null;
  DateTime get targetStartAt => _targetStartAt ?? DateTime.now();
  int get targetDay {
    final start = DateTime(
      targetStartAt.year,
      targetStartAt.month,
      targetStartAt.day,
    );
    final today = DateTime.now();
    final current = DateTime(today.year, today.month, today.day);
    return current.difference(start).inDays.clamp(0, 29) + 1;
  }

  int get targetDaysLeft => (30 - targetDay).clamp(0, 29);
  double get targetProgress => (targetDay / 30).clamp(0, 1).toDouble();
  int get totalActions =>
      _quizCount + _interviewCount + _codingCount + _profileCount;
  bool get hasStarted => totalActions > 0;

  double get readiness {
    if (!hasStarted) return 0;
    return (totalActions / 4).clamp(.08, 1).toDouble();
  }

  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    _quizCount = prefs.getInt(_quizKey) ?? 0;
    _interviewCount = prefs.getInt(_interviewKey) ?? 0;
    _codingCount = prefs.getInt(_codingKey) ?? 0;
    _profileCount = prefs.getInt(_profileKey) ?? 0;
    _reminderHour = prefs.getInt(_reminderHourKey);
    _reminderMinute = prefs.getInt(_reminderMinuteKey);
    _reminderSound = prefs.getString(_reminderSoundKey) ?? 'alarm';
    _reminderSeenDay = prefs.getString(_reminderSeenDayKey);
    final startValue = prefs.getString(_targetStartKey);
    _targetStartAt = startValue == null ? null : DateTime.tryParse(startValue);
    if (_targetStartAt == null) {
      _targetStartAt = DateTime.now();
      await prefs.setString(_targetStartKey, _targetStartAt!.toIso8601String());
    }
    if (hasReminder) {
      await _scheduleSystemReminder();
    }
    notifyListeners();
  }

  Future<void> markQuiz() =>
      _markOnce(_quizKey, 'quiz', (value) => _quizCount = value);
  Future<void> markInterview() =>
      _markOnce(_interviewKey, 'interview', (value) => _interviewCount = value);
  Future<void> markCoding() =>
      _markOnce(_codingKey, 'coding', (value) => _codingCount = value);
  Future<void> markProfile() =>
      _markOnce(_profileKey, 'profile', (value) => _profileCount = value);

  Future<void> setQuizReminder({required int hour, required int minute}) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_reminderHourKey, hour);
    await prefs.setInt(_reminderMinuteKey, minute);
    await prefs.remove(_reminderSeenDayKey);
    _reminderHour = hour;
    _reminderMinute = minute;
    _reminderSeenDay = null;
    await _scheduleSystemReminder();
    notifyListeners();
  }

  Future<void> setReminderSound(String sound) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_reminderSoundKey, sound);
    _reminderSound = sound;
    if (hasReminder) {
      await _scheduleSystemReminder();
    }
    notifyListeners();
  }

  Future<void> clearQuizReminder() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_reminderHourKey);
    await prefs.remove(_reminderMinuteKey);
    _reminderHour = null;
    _reminderMinute = null;
    await _reminderNotificationService.cancelReminder();
    notifyListeners();
  }

  bool shouldShowReminderNow() {
    if (!hasReminder) return false;
    final now = DateTime.now();
    final todayKey = _dayKey(now);
    if (_reminderSeenDay == todayKey) return false;
    final reminder = DateTime(
      now.year,
      now.month,
      now.day,
      _reminderHour!,
      _reminderMinute!,
    );
    return !now.isBefore(reminder);
  }

  Future<void> markReminderSeenToday() async {
    final prefs = await SharedPreferences.getInstance();
    _reminderSeenDay = _dayKey(DateTime.now());
    await prefs.setString(_reminderSeenDayKey, _reminderSeenDay!);
    notifyListeners();
  }

  Future<void> _markOnce(
    String key,
    String module,
    void Function(int value) apply,
  ) async {
    await _recordActivity(module);
    final prefs = await SharedPreferences.getInstance();
    if ((prefs.getInt(key) ?? 0) == 1) return;
    await prefs.setInt(key, 1);
    apply(1);
    notifyListeners();
  }

  Future<void> _recordActivity(String module) async {
    final userId = _firebaseAuth.currentUser?.uid;
    if (userId == null) return;
    try {
      await _firestoreService.recordModuleActivity(
        userId: userId,
        module: module,
      );
    } on Object {
      // Local progress should still update if the network or rules block writes.
    }
  }

  Future<void> _scheduleSystemReminder() {
    return _reminderNotificationService.scheduleDailyReminder(
      hour: _reminderHour!,
      minute: _reminderMinute!,
      sound: _reminderSound,
    );
  }

  String _dayKey(DateTime date) => '${date.year}-${date.month}-${date.day}';
}
