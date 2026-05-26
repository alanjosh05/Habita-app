class Task {
  final int? id;
  final String name;
  final DateTime date;
  bool isCompleted;

  Task({
    this.id,
    required this.name,
    required this.date,
    this.isCompleted = false,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'date': dateKey(date),
      'isCompleted': isCompleted ? 1 : 0,
    };
  }

  factory Task.fromMap(Map<String, dynamic> map) {
    return Task(
      id: map['id'] as int,
      name: map['name'] as String,
      date: DateTime.parse(map['date'] as String),
      isCompleted: (map['isCompleted'] as int) == 1,
    );
  }

  static String dateKey(DateTime dt) {
    return DateTime(dt.year, dt.month, dt.day)
        .toIso8601String()
        .split('T')[0];
  }
}
