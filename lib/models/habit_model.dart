class Habit {
  final int? id;
  final String title;
  final String icon; // Store as string (e.g., '🔥') or code point
  final String? description;

  Habit({
    this.id,
    required this.title,
    required this.icon,
    this.description,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'icon': icon,
      'description': description,
    };
  }

  factory Habit.fromMap(Map<String, dynamic> map) {
    return Habit(
      id: map['id'],
      title: map['title'],
      icon: map['icon'],
      description: map['description'],
    );
  }
}

class HabitLog {
  final int? id;
  final int habitId;
  final DateTime date;
  final bool isCompleted;

  HabitLog({
    this.id,
    required this.habitId,
    required this.date,
    this.isCompleted = true,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'habitId': habitId,
      'date': date.toIso8601String(),
      'isCompleted': isCompleted ? 1 : 0,
    };
  }

  factory HabitLog.fromMap(Map<String, dynamic> map) {
    return HabitLog(
      id: map['id'],
      habitId: map['habitId'],
      date: DateTime.parse(map['date']),
      isCompleted: map['isCompleted'] == 1,
    );
  }
}
