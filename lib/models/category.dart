class Category {
  int? id;
  String name;

  Category({this.id, required this.name});

  Map<String, dynamic> toMap() {
    final map = <String, dynamic>{'name': name};
    if (id != null) map['id'] = id;
    return map;
  }

  factory Category.fromMap(Map<String, dynamic> map) {
    return Category(id: map['id'] as int?, name: map['name'] as String);
  }
}
