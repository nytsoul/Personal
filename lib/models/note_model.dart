class Note {
  final int? id;
  final String content;
  final DateTime date;
  final String mood;
  final double energyLevel;
  final bool isCatchUp;

  Note({
    this.id,
    required this.content,
    required this.date,
    required this.mood,
    required this.energyLevel,
    this.isCatchUp = false,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'content': content,
      'date': date.toIso8601String(),
      'mood': mood,
      'energyLevel': energyLevel,
      'isCatchUp': isCatchUp ? 1 : 0,
    };
  }

  factory Note.fromMap(Map<String, dynamic> map) {
    return Note(
      id: map['id'],
      content: map['content'],
      date: DateTime.parse(map['date']),
      mood: map['mood'],
      energyLevel: map['energyLevel'],
      isCatchUp: map['isCatchUp'] == 1,
    );
  }
}
