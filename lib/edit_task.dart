import 'package:flutter/material.dart';
import 'sql_helper.dart';

class EditTaskScreen extends StatefulWidget {
  final Map<String, dynamic> task;

  const EditTaskScreen({super.key, required this.task});

  @override
  State<EditTaskScreen> createState() => _EditTaskScreenState();
}

class _EditTaskScreenState extends State<EditTaskScreen> {
  late TextEditingController titleController;
  late TextEditingController descController;
  late bool isComplete;

  @override
  void initState() {
    super.initState();
    titleController =
        TextEditingController(text: widget.task['title']);
    descController =
        TextEditingController(text: widget.task['description']);
    isComplete = widget.task['isComplete'] == 1;
  }

  void _updateTask() async {
    await SQLHelper.updateTask(
      widget.task['id'],
      titleController.text,
      descController.text,
      isComplete ? 1 : 0,
    );

    Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Edit Task')),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            TextField(
              controller: titleController,
              decoration: const InputDecoration(labelText: 'Task Title'),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: descController,
              decoration:
                  const InputDecoration(labelText: 'Description'),
            ),
            CheckboxListTile(
              title: const Text('Completed'),
              value: isComplete,
              onChanged: (value) {
                setState(() {
                  isComplete = value!;
                });
              },
            ),
            ElevatedButton(
              onPressed: _updateTask,
              child: const Text('Update Task'),
            ),
          ],
        ),
      ),
    );
  }
}
