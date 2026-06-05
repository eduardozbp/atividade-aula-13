class Task {
  final int? id;
  final String task;
  final bool done;
  final DateTime created;

  Task({
    this.id,
    required this.task,
    required this.done,
    required this.created,
  });

  Task copyWith({int? id, String? task, bool? done, DateTime? created}) {
    return Task(
      id: id ?? this.id,
      task: task ?? this.task,
      done: done ?? this.done,
      created: created ?? this.created,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'task': task,
      'done': done ? 1 : 0,
      'created': created.toIso8601String(),
    };
  }

  factory Task.fromMap(Map<String, dynamic> map) {
    return Task(
      id: map['id'] as int?,
      task: map['task'] as String,
      done: (map['done'] as int) == 1,
      created: DateTime.parse(map['created'] as String),
    );
  }

  @override
  String toString() => 'Task(id: $id, task: $task, done: $done)';
}
