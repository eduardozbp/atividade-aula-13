import '../database/connection_db.dart';
import '../models/task.dart';

class TaskRepository {
  final _db = ConnectionDb.instance;

  // CREATE
  Future<int> insert(Task task) async {
    final db = await _db.database;
    return await db.insert('tasks', task.toMap());
  }

  // READ - todos
  Future<List<Task>> findAll() async {
    final db = await _db.database;
    final maps = await db.query('tasks', orderBy: 'created DESC');
    return maps.map((m) => Task.fromMap(m)).toList();
  }

  // READ - por ID
  Future<Task?> findById(int id) async {
    final db = await _db.database;
    final maps = await db.query('tasks', where: 'id = ?', whereArgs: [id]);
    if (maps.isEmpty) return null;
    return Task.fromMap(maps.first);
  }

  // UPDATE
  Future<int> update(Task task) async {
    final db = await _db.database;
    return await db.update(
      'tasks',
      task.toMap(),
      where: 'id = ?',
      whereArgs: [task.id],
    );
  }

  // DELETE
  Future<int> delete(int id) async {
    final db = await _db.database;
    return await db.delete('tasks', where: 'id = ?', whereArgs: [id]);
  }
}
