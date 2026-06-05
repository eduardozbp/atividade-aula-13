import 'package:flutter/material.dart';
import '../models/task.dart';
import '../repositories/task_repository.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _repo = TaskRepository();
  final _controller = TextEditingController();
  List<Task> _tasks = [];

  @override
  void initState() {
    super.initState();
    _loadTasks();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  // LIST ALL
  Future<void> _loadTasks() async {
    final tasks = await _repo.findAll();
    setState(() => _tasks = tasks);
  }

  // CREATE
  Future<void> _addTask() async {
    final text = _controller.text.trim();
    if (text.isEmpty) return;
    await _repo.insert(
      Task(task: text, done: false, created: DateTime.now()),
    );
    _controller.clear();
    await _loadTasks();
  }

  // UPDATE - toggle done
  Future<void> _toggleDone(Task task) async {
    await _repo.update(task.copyWith(done: !task.done));
    await _loadTasks();
  }

  // UPDATE - edit text
  Future<void> _editTask(Task task) async {
    final editController = TextEditingController(text: task.task);
    final result = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Editar tarefa'),
        content: TextField(
          controller: editController,
          autofocus: true,
          decoration: const InputDecoration(hintText: 'Nome da tarefa'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, editController.text.trim()),
            child: const Text('Salvar'),
          ),
        ],
      ),
    );
    if (result != null && result.isNotEmpty) {
      await _repo.update(task.copyWith(task: result));
      await _loadTasks();
    }
  }

  // DELETE
  Future<void> _deleteTask(Task task) async {
    await _repo.delete(task.id!);
    await _loadTasks();
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Tarefa removida')),
      );
    }
  }

  // FIND BY ID (demonstração)
  Future<void> _findById(int id) async {
    final task = await _repo.findById(id);
    if (!mounted) return;
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text('Tarefa #$id'),
        content: task == null
            ? const Text('Nenhuma tarefa encontrada com esse ID.')
            : Text('Texto: ${task.task}\nConcluída: ${task.done ? "Sim" : "Não"}\nCriada: ${task.created}'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Fechar'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Tarefas'),
        actions: [
          // Botão buscar por ID
          IconButton(
            icon: const Icon(Icons.search),
            tooltip: 'Buscar por ID',
            onPressed: () async {
              final idController = TextEditingController();
              final id = await showDialog<int>(
                context: context,
                builder: (_) => AlertDialog(
                  title: const Text('Buscar por ID'),
                  content: TextField(
                    controller: idController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(hintText: 'Digite o ID'),
                  ),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text('Cancelar'),
                    ),
                    TextButton(
                      onPressed: () => Navigator.pop(
                        context,
                        int.tryParse(idController.text),
                      ),
                      child: const Text('Buscar'),
                    ),
                  ],
                ),
              );
              if (id != null) _findById(id);
            },
          ),
        ],
      ),
      body: Column(
        children: [
          // Campo de criação
          Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _controller,
                    decoration: const InputDecoration(
                      hintText: 'Nova tarefa...',
                      border: OutlineInputBorder(),
                      contentPadding:
                          EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                    ),
                    onSubmitted: (_) => _addTask(),
                  ),
                ),
                const SizedBox(width: 8),
                ElevatedButton(
                  onPressed: _addTask,
                  child: const Text('Adicionar'),
                ),
              ],
            ),
          ),

          // Contador
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            child: Row(
              children: [
                Text(
                  '${_tasks.length} tarefa(s) • '
                  '${_tasks.where((t) => t.done).length} concluída(s)',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
          ),

          const Divider(height: 1),

          // Lista
          Expanded(
            child: _tasks.isEmpty
                ? const Center(
                    child: Text('Nenhuma tarefa. Adicione uma acima!'),
                  )
                : ListView.builder(
                    itemCount: _tasks.length,
                    itemBuilder: (context, index) {
                      final task = _tasks[index];
                      return ListTile(
                        leading: Checkbox(
                          value: task.done,
                          onChanged: (_) => _toggleDone(task),
                        ),
                        title: Text(
                          task.task,
                          style: TextStyle(
                            decoration: task.done
                                ? TextDecoration.lineThrough
                                : null,
                            color: task.done ? Colors.grey : null,
                          ),
                        ),
                        subtitle: Text(
                          'ID: ${task.id}',
                          style: const TextStyle(fontSize: 11),
                        ),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            // UPDATE
                            IconButton(
                              icon: const Icon(Icons.edit, size: 20),
                              tooltip: 'Editar',
                              onPressed: () => _editTask(task),
                            ),
                            // DELETE
                            IconButton(
                              icon: const Icon(Icons.delete, size: 20, color: Colors.red),
                              tooltip: 'Excluir',
                              onPressed: () => _deleteTask(task),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
