import 'package:flutter/material.dart';
import 'sql_helper.dart';
import 'add_task.dart';
import 'edit_task.dart';

class TaskListScreen extends StatefulWidget {
  const TaskListScreen({super.key});

  @override
  State<TaskListScreen> createState() => _TaskListScreenState();
}

class _TaskListScreenState extends State<TaskListScreen> {
  List<Map<String, dynamic>> tasks = [];
  int filterStatus = -1; // -1 = All, 0 = Pending, 1 = Completed

  // تحميل المهام مع الفلترة
  void loadTasks() async {
    final data = await SQLHelper.getTasks();
    setState(() {
      if (filterStatus == -1) {
        tasks = data;
      } else {
        tasks = data
            .where((task) => task['isComplete'] == filterStatus)
            .toList();
      }
    });
  }

  @override
  void initState() {
    super.initState();
    loadTasks();
  }

  @override
  Widget build(BuildContext context) {
    const Color mainColor = Colors.blue;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: mainColor,
        centerTitle: true, // يحط العنوان بالنص
        title: const Text(
          'To-Do App | Amal Safi',
          style: TextStyle(
            fontSize: 26, // حجم أكبر
            fontWeight: FontWeight.bold, // بولد
            fontFamily: 'Roboto',
            color: Colors.white, // نوع الخط
          ),
        ),
        actions: [
          // زر حذف المهام المكتملة
          IconButton(
            icon: const Icon(Icons.cleaning_services),
            onPressed: () async {
              await SQLHelper.deleteCompletedTasks();
              loadTasks();
            },
          ),
        ],
      ),

      // زر إضافة مهمة
      floatingActionButton: FloatingActionButton(
        backgroundColor: mainColor,
        child: const Icon(Icons.add),
        onPressed: () async {
          final result = await Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const AddTaskScreen()),
          );
          if (result == true) loadTasks();
        },
      ),

      body: Column(
        children: [
          // Bonus: فلترة المهام
          Padding(
            padding: const EdgeInsets.all(8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                ElevatedButton(
                  onPressed: () {
                    filterStatus = -1;
                    loadTasks();
                  },
                  child: const Text('All'),
                ),
                ElevatedButton(
                  onPressed: () {
                    filterStatus = 0;
                    loadTasks();
                  },
                  child: const Text('Pending'),
                ),
                ElevatedButton(
                  onPressed: () {
                    filterStatus = 1;
                    loadTasks();
                  },
                  child: const Text('Completed'),
                ),
              ],
            ),
          ),

          // عرض المهام
          Expanded(
            child: ListView.builder(
              itemCount: tasks.length,
              itemBuilder: (context, index) {
                final task = tasks[index];

                return Card(
                  margin: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 5,
                  ),
                  child: ListTile(
                    title: Text(
                      task['title'],
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    subtitle: Text(task['description']),

                    // أيقونة حالة المهمة
                    leading: Icon(
                      task['isComplete'] == 1
                          ? Icons.check_circle
                          : Icons.circle_outlined,
                      color: task['isComplete'] == 1
                          ? Colors.green
                          : Colors.grey,
                    ),

                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        // تعديل
                        IconButton(
                          icon: const Icon(Icons.edit, color: mainColor),
                          onPressed: () async {
                            final result = await Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => EditTaskScreen(task: task),
                              ),
                            );
                            if (result == true) loadTasks();
                          },
                        ),

                        // حذف مع Confirmation Dialog
                        IconButton(
                          icon: const Icon(Icons.delete, color: Colors.red),
                          onPressed: () async {
                            final confirm = await showDialog(
                              context: context,
                              builder: (_) => AlertDialog(
                                title: const Text('Delete Task'),
                                content: const Text(
                                  'Are you sure you want to delete this task?',
                                ),
                                actions: [
                                  TextButton(
                                    onPressed: () =>
                                        Navigator.pop(context, false),
                                    child: const Text('Cancel'),
                                  ),
                                  TextButton(
                                    onPressed: () =>
                                        Navigator.pop(context, true),
                                    child: const Text('Delete'),
                                  ),
                                ],
                              ),
                            );

                            if (confirm == true) {
                              await SQLHelper.deleteTask(task['id']);
                              loadTasks();
                            }
                          },
                        ),
                      ],
                    ),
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
