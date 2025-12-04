class Event {
  int? id;
  String title;
  String description;
  String date; // YYYY-MM-DD
  String time; // HH:mm
  int categoryId;

  Event({
    this.id,
    required this.title,
    required this.description,
    required this.date,
    required this.time,
    required this.categoryId,
  });

  Map<String, dynamic> toMap() {
    final map = <String, dynamic>{
      'title': title,
      'description': description,
      'date': date,
      'time': time,
      'categoryId': categoryId,
    };
    if (id != null) map['id'] = id;
    return map;
  }

  factory Event.fromMap(Map<String, dynamic> map) {
    return Event(
      id: map['id'] as int?,
      title: map['title'] as String,
      description: (map['description'] ?? '') as String,
      date: map['date'] as String,
      time: map['time'] as String,
      categoryId: map['categoryId'] as int,
    );
  }
}
