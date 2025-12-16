import 'dart:convert';

class Todo {
  int id;
  String title;
  String? tanggal;
  String? category;
  String? priority;
  String? note;
  bool isDone;

  Todo({
    required this.id,
    required this.title,
    this.tanggal,
    this.category,
    this.priority,
    this.note,
    this.isDone = false,
  });

  Map<String, dynamic> toMap() {
    return {
      "id": id,
      "title": title,
      "tanggal": tanggal ?? "",
      "category": category ?? "",
      "priority": priority ?? "",
      "note": note ?? "",
      "isDone": isDone,
    };
  }

  // Convert Map ke Todo (AMAN)
  factory Todo.fromMap(Map<String, dynamic> map) {
    return Todo(
      id: map["id"] ?? 0,
      title: map["title"] ?? "",
      tanggal: map["tanggal"] ?? "",
      category: map["category"] ?? "",
      priority: map["priority"] ?? "",
      note: map["note"] ?? "",
      isDone: map["isDone"] ?? false,
    );
  }


  String toJson() => jsonEncode(toMap());


  factory Todo.fromJson(String jsonStr) {
    final map = jsonDecode(jsonStr);
    return Todo.fromMap(map);
  }
}
