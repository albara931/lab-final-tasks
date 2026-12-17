class Task {
  final int? id;
  final String title;
  final bool completed;
  final int userId;

  Task({this.id, required this.title, this.completed = false, this.userId = 1});

  factory Task.fromJson(Map<String, dynamic> json) {
    return Task(
      id: json['id'] is int ? json['id'] : int.tryParse(json['id'].toString()),
      title: json['title'] ?? '',
      completed: json['completed'] ?? false,
      userId: json['userId'] ?? 1,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (id != null) 'id': id,
      'title': title,
      'completed': completed,
      'userId': userId,
    };
  }

  Task copyWith({int? id, String? title, bool? completed, int? userId}) {
    return Task(
      id: id ?? this.id,
      title: title ?? this.title,
      completed: completed ?? this.completed,
      userId: userId ?? this.userId,
    );
  }
}
