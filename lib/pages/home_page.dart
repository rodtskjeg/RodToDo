import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../domain/task.dart';
import '../ui/tasks/task_list_view_model.dart';
import '../utils/dialo_box.dart';
import '../utils/to_do_tile.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final TextEditingController controller = TextEditingController();
  late final TaskListViewModel vm = context.read<TaskListViewModel>();

  @override
  void initState() {
    super.initState();
    vm.addListener(_showErrors);
  }

  @override
  void dispose() {
    vm.removeListener(_showErrors);
    controller.dispose();
    super.dispose();
  }

  void _showErrors() {
    if (vm.takeError() == TaskError.saveFailed && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not save. Please try again.')),
      );
    }
  }

  Future<void> saveNewTask() async {
    final added = await vm.add(TaskDraft(title: controller.text));
    if (!added || !mounted) return;
    controller.clear();
    Navigator.of(context).pop();
  }

  void createNewTask() {
    showDialog<void>(
      context: context,
      builder:
          (context) => DialogBox(
            title: 'What is your task?',
            hintText: 'Give me Text!',
            controller: controller,
            onSave: saveNewTask,
            onCancel: () {
              controller.clear();
              Navigator.of(context).pop();
            },
          ),
    );
  }

  Future<void> deleteTask(Task task) async {
    await vm.delete(task);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('"${task.title}" deleted'),
        action: SnackBarAction(
          label: 'Undo',
          onPressed: () => vm.undoDelete(task),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<TaskListViewModel>();
    final Widget body;
    if (vm.isLoading) {
      body = const Center(child: CircularProgressIndicator());
    } else if (vm.loadError != null) {
      body = Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'Couldn’t open your tasks',
              style: TextStyle(fontSize: 20),
            ),
            const SizedBox(height: 16),
            ElevatedButton(onPressed: vm.load, child: const Text('Try again')),
          ],
        ),
      );
    } else if (vm.tasks.isEmpty) {
      body = Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Center(
            child: Text('No Tasks Yet!', style: TextStyle(fontSize: 20)),
          ),
          const SizedBox(height: 20),
          ElevatedButton(
            onPressed: createNewTask,
            style: ElevatedButton.styleFrom(backgroundColor: Colors.yellow),
            child: const Text(
              'Add Task',
              style: TextStyle(color: Colors.black),
            ),
          ),
        ],
      );
    } else {
      body = Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 15),
        child: ListView.builder(
          itemCount: vm.tasks.length,
          itemBuilder: (context, index) {
            final task = vm.tasks[index];
            return ToDoTile(
              key: ValueKey(task.id),
              taskCompleted: task.done,
              taskTitle: task.title,
              onChanged: (_) => vm.toggle(task),
              onDelete: (_) => deleteTask(task),
            );
          },
        ),
      );
    }
    return Scaffold(
      appBar: AppBar(title: const Text('RodToDo')),
      backgroundColor: Colors.yellow[100],
      body: body,
      floatingActionButton:
          vm.tasks.isEmpty
              ? null
              : FloatingActionButton(
                onPressed: createNewTask,
                backgroundColor: Colors.orange,
                child: const Icon(Icons.add),
              ),
    );
  }
}
