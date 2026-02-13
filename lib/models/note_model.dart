class Note {
  final int? id;
  final String content;
  final DateTime date;
  final String mood;
  final double energyLevel;
  final bool isCatchUp;
  final List<String> tags;

  Note({
    this.id,
    required this.content,
    required this.date,
    required this.mood,
    required this.energyLevel,
    this.isCatchUp = false,
    this.tags = const [],
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'content': content,
      'date': date.toIso8601String(),
      'mood': mood,
      'energyLevel': energyLevel,
      'isCatchUp': isCatchUp ? 1 : 0,
      'tags': tags.join(','),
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
      tags: map['tags'] != null && map['tags'].toString().isNotEmpty
          ? map['tags'].toString().split(',')
          : [],
    );
  }
}
