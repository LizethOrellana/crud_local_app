class Reminder {
  int? id;
  String note;
  String time; // HH:mm
  int eventId;

  Reminder({
    this.id,
    required this.note,
    required this.time,
    required this.eventId,
  });

  Map<String, dynamic> toMap() {
    final map = <String, dynamic>{
      'note': note,
      'time': time,
      'eventId': eventId,
    };
    if (id != null) map['id'] = id;
    return map;
  }

  factory Reminder.fromMap(Map<String, dynamic> map) {
    return Reminder(
      id: map['id'] as int?,
      note: map['note'] as String,
      time: map['time'] as String,
      eventId: map['eventId'] as int,
    );
  }
}
