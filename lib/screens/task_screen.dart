import 'dart:convert';
import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../models/task.dart';

class TaskScreen extends StatefulWidget {
  @override
  _TaskScreenState createState() => _TaskScreenState();
}

class _TaskScreenState extends State<TaskScreen> {
  final api = ApiService();
  final titleCtrl = TextEditingController();
  List<Task> tasks = [];

  Future<void> loadTasks() async {
    final res = await api.get("/tasks");
    final List data = jsonDecode(res.body);
    setState(() {
      tasks = data.map((e) => Task.fromJson(e)).toList();
    });
  }

  @override
  void initState() {
    super.initState();
    loadTasks();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("My Tasks")),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(8),
            child: Row(
              children: [
                Expanded(
                  child: TextField(controller: titleCtrl, decoration: InputDecoration(labelText: "New Task")),
                ),
                IconButton(
                  icon: Icon(Icons.add),
                  onPressed: () async {
                    await api.post("/tasks", {"title": titleCtrl.text});
                    titleCtrl.clear();
                    loadTasks();
                  },
                )
              ],
            ),
          ),
          Expanded(
            child: ListView.builder(
              itemCount: tasks.length,
              itemBuilder: (_, i) {
                return ListTile(
                  title: Text(tasks[i].title),
                  subtitle: Text(tasks[i].status),
                );
              },
            ),
          )
        ],
      ),
    );
  }
}
