class Note {
  int? id;
  String content;

  Note({this.id, required this.content});

  Map<String, dynamic> toMap() {
    final map = <String, dynamic>{'content': content};
    if (id != null) map['id'] = id;
    return map;
  }

  factory Note.fromMap(Map<String, dynamic> map) {
    return Note(id: map['id'] as int?, content: map['content'] as String);
  }
}
