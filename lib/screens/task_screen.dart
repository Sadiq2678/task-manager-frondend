import 'dart:convert';
import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../services/auth_service.dart';
import '../models/task.dart';
import 'login_screen.dart';

class TaskScreen extends StatefulWidget {
  @override
  _TaskScreenState createState() => _TaskScreenState();
}

class _TaskScreenState extends State<TaskScreen> {
  final api = ApiService();
  final auth = AuthService();
  final titleCtrl = TextEditingController();
  List<Task> tasks = [];

  Future<void> loadTasks() async {
    final res = await api.get("/tasks");
    final List data = jsonDecode(res.body);
    setState(() {
      tasks = data.map((e) => Task.fromJson(e)).toList();
    });
  }

  Future<void> deleteTask(String taskId) async {
    try {
      await api.delete("/tasks/$taskId");
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Task deleted successfully")),
      );
      loadTasks();
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Failed to delete task")),
      );
    }
  }

  void showUpdateDialog(Task task) {
    final titleCtrl = TextEditingController(text: task.title);
    final descCtrl = TextEditingController(text: task.description);
    String status = task.status;

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: Text("Update Task"),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: titleCtrl,
                decoration: InputDecoration(labelText: "Title"),
              ),
              SizedBox(height: 8),
              TextField(
                controller: descCtrl,
                decoration: InputDecoration(labelText: "Description"),
                maxLines: 2,
              ),
              SizedBox(height: 8),
              DropdownButton<String>(
                value: status,
                isExpanded: true,
                items: [
                  DropdownMenuItem(value: "todo", child: Text("To Do")),
                  DropdownMenuItem(value: "in-progress", child: Text("In Progress")),
                  DropdownMenuItem(value: "done", child: Text("Done")),
                ],
                onChanged: (value) {
                  setDialogState(() {
                    status = value!;
                  });
                },
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text("Cancel"),
            ),
            ElevatedButton(
              onPressed: () async {
                try {
                  await api.put("/tasks/${task.id}", {
                    "title": titleCtrl.text,
                    "description": descCtrl.text,
                    "status": status,
                  });
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text("Task updated successfully")),
                  );
                  loadTasks();
                } catch (e) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text("Failed to update task")),
                  );
                }
              },
              child: Text("Update"),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> handleLogout() async {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: Text("Logout"),
        content: Text("Are you sure you want to logout?"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text("Cancel"),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(context); // Close dialog
              
              // Show loading indicator
              showDialog(
                context: context,
                barrierDismissible: false,
                builder: (context) => Center(
                  child: CircularProgressIndicator(),
                ),
              );
              
              await auth.logout();
              
              // Pop loading indicator
              Navigator.pop(context);
              
              // Navigate to login and clear all previous routes
              Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(builder: (_) => LoginScreen()),
                (route) => false,
              );
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: Text("Logout"),
          ),
        ],
      ),
    );
  }

  @override
  void initState() {
    super.initState();
    loadTasks();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("My Tasks"),
        actions: [
          IconButton(
            icon: Icon(Icons.logout),
            tooltip: "Logout",
            onPressed: handleLogout,
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(8),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: titleCtrl,
                    decoration: InputDecoration(labelText: "New Task"),
                  ),
                ),
                IconButton(
                  icon: Icon(Icons.add),
                  onPressed: () async {
                    if (titleCtrl.text.isNotEmpty) {
                      await api.post("/tasks", {
                        "title": titleCtrl.text,
                        "description": "",
                        "status": "todo"
                      });
                      titleCtrl.clear();
                      loadTasks();
                    }
                  },
                )
              ],
            ),
          ),
          Expanded(
            child: tasks.isEmpty
                ? Center(child: Text("No tasks yet"))
                : ListView.builder(
                    itemCount: tasks.length,
                    itemBuilder: (_, i) {
                      final task = tasks[i];
                      return Card(
                        margin: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        child: ListTile(
                          title: Text(task.title),
                          subtitle: Text(
                            "${task.description}\nStatus: ${task.status}",
                            style: TextStyle(fontSize: 12),
                          ),
                          isThreeLine: true,
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconButton(
                                icon: Icon(Icons.edit, color: Colors.blue),
                                onPressed: () => showUpdateDialog(task),
                              ),
                              IconButton(
                                icon: Icon(Icons.delete, color: Colors.red),
                                onPressed: () {
                                  showDialog(
                                    context: context,
                                    builder: (context) => AlertDialog(
                                      title: Text("Delete Task"),
                                      content: Text(
                                          "Are you sure you want to delete this task?"),
                                      actions: [
                                        TextButton(
                                          onPressed: () => Navigator.pop(context),
                                          child: Text("Cancel"),
                                        ),
                                        ElevatedButton(
                                          onPressed: () {
                                            Navigator.pop(context);
                                            deleteTask(task.id);
                                          },
                                          style: ElevatedButton.styleFrom(
                                            backgroundColor: Colors.red,
                                          ),
                                          child: Text("Delete"),
                                        ),
                                      ],
                                    ),
                                  );
                                },
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
          )
        ],
      ),
    );
  }
}
