import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/note_model.dart';
import '../models/habit_model.dart';
import '../services/database_service.dart';
import '../services/habit_service.dart';

final databaseProvider = Provider((ref) => DatabaseService());

final notesProvider = FutureProvider<List<Note>>((ref) async {
  return ref.watch(databaseProvider).getNotes();
});

final todayNoteProvider = FutureProvider<Note?>((ref) async {
  return ref.watch(databaseProvider).getNoteByDate(DateTime.now());
});

final streakProvider = FutureProvider<int>((ref) async {
  return ref.watch(habitServiceProvider).getCurrentStreak();
});

final longestStreakProvider = FutureProvider<int>((ref) async {
  return ref.watch(habitServiceProvider).getLongestStreak();
});

final habitServiceProvider = Provider((ref) => HabitService());

final consistencyProvider = FutureProvider<double>((ref) async {
  return ref.watch(habitServiceProvider).getWeeklyConsistency();
});

final suggestionProvider = FutureProvider<String>((ref) async {
  return ref.watch(habitServiceProvider).getSmartSuggestion();
});

final habitsProvider = FutureProvider<List<Habit>>((ref) async {
  return ref.watch(databaseProvider).getHabits();
});

final todayHabitLogsProvider = FutureProvider<List<HabitLog>>((ref) async {
  return ref.watch(databaseProvider).getHabitLogs(DateTime.now());
});
