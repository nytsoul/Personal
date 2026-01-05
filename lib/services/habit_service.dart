import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'database_service.dart';
import '../models/note_model.dart';
import 'package:shared_preferences/shared_preferences.dart';

final habitServiceProvider = Provider((ref) => HabitService());

class HabitService {
  final DatabaseService _db = DatabaseService();

  Future<int> getCurrentStreak() async {
    final notes = await _db.getNotes();
    if (notes.isEmpty) return 0;

    DateTime today = DateTime.now();
    DateTime checkDate = DateTime(today.year, today.month, today.day);

    // ZERO-MISS ENGINE: Flex Streak Logic
    // If we missed yesterday, check the day before. If that exists, 
    // we return the streak from there (Grace Period).
    
    bool hasToday = notes.any((n) => _isSameDay(n.date, checkDate));
    bool hasYesterday = notes.any((n) => _isSameDay(n.date, checkDate.subtract(const Duration(days: 1))));
    bool hasTwoDaysAgo = notes.any((n) => _isSameDay(n.date, checkDate.subtract(const Duration(days: 2))));

    DateTime startCountingFrom;

    if (hasToday) {
      startCountingFrom = checkDate;
    } else if (hasYesterday) {
      startCountingFrom = checkDate.subtract(const Duration(days: 1));
    } else if (hasTwoDaysAgo) {
      // Grace Mode: User missed yesterday and today, but streak is "Frozen" 
      // from 2 days ago.
      startCountingFrom = checkDate.subtract(const Duration(days: 2));
    } else {
      return 0; // Streak broken beyond grace period
    }
    
    int streak = 0;
    DateTime current = startCountingFrom;
    
    // Allow 1-day gaps in history to count towards "Flex Streak"
    // This makes the habit stickier.
    int allowedGaps = 2; // Life happens.

    while (true) {
      bool found = notes.any((n) => _isSameDay(n.date, current));
      if (found) {
        streak++;
        current = current.subtract(const Duration(days: 1));
      } else {
        // Gap detected
        if (allowedGaps > 0) {
           allowedGaps--;
           // Skip this day, check previous
           current = current.subtract(const Duration(days: 1));
           // Don't increment streak for the gap itself, just continue searching
        } else {
          break;
        }
      }
    }
    return streak;
  }

  Future<String> getSmartSuggestion() async {
    final notes = await _db.getNotes();
    if (notes.isEmpty) return "Start your journey today!";
    
    // Analyze patterns
    int morningWrites = notes.where((n) => n.date.hour < 12).length;
    int nightWrites = notes.where((n) => n.date.hour >= 20).length;
    double avgMood = notes.fold(0.0, (sum, n) => sum + (n.mood == '😊' || n.mood == '💪' ? 1 : 0)) / notes.length;
    
    if (morningWrites > nightWrites && morningWrites > 2) {
      return "☀️ You're a morning reflector. Try writing right after coffee!";
    } else if (nightWrites > morningWrites && nightWrites > 2) {
      return "🌙 Night owl! Closing your day with a note boosts your sleep.";
    } else if (avgMood < 0.3) {
      return "💙 Tough week? Try 'Wellness' mode in settings for gentler prompts.";
    } else {
      return "🚀 Consistency is key. You're doing great!";
    }
  }

  Future<int> getLongestStreak() async {
    final prefs = await SharedPreferences.getInstance();
    int currentLongest = prefs.getInt('longest_streak') ?? 0;
    int current = await getCurrentStreak();
    
    if (current > currentLongest) {
      await prefs.setInt('longest_streak', current);
      return current;
    }
    return currentLongest;
  }

  bool _isSameDay(DateTime d1, DateTime d2) {
    return d1.year == d2.year && d1.month == d2.month && d1.day == d2.day;
  }

  Future<double> getWeeklyConsistency() async {
    final notes = await _db.getNotes();
    if (notes.isEmpty) return 0.0;

    DateTime today = DateTime.now();
    int count = 0;
    for (int i = 0; i < 7; i++) {
      DateTime day = today.subtract(Duration(days: i));
      if (notes.any((n) => _isSameDay(n.date, day))) {
        count++;
      }
    }
    return (count / 7) * 100;
  }
}
