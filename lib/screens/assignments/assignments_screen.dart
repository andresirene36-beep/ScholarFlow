import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AssignmentsScreen extends StatefulWidget {
  final String? filter;

  const AssignmentsScreen({super.key, this.filter});

  @override
  State<AssignmentsScreen> createState() => _AssignmentsScreenState();
}

class _AssignmentsScreenState extends State<AssignmentsScreen> {
  String? filter;
  @override
  void initState() {
    super.initState();

    filter = widget.filter;
  }

  final titleController = TextEditingController();
  final courseController = TextEditingController();
  final dueDateController = TextEditingController();
  final priorityController = TextEditingController();

  Future<void> addAssignment() async {
    User? user = FirebaseAuth.instance.currentUser;

    if (user == null) return;

    await FirebaseFirestore.instance
        .collection("users")
        .doc(user.uid)
        .collection("assignments")
        .add({
          "title": titleController.text,
          "course": courseController.text,
          "dueDate": dueDateController.text,
          "priority": priorityController.text,
          "status": "Pending",
        });

    titleController.clear();
    courseController.clear();
    dueDateController.clear();
    priorityController.clear();

    Navigator.pop(context);
  }

  Future<void> deleteAssignment(String id) async {
    User? user = FirebaseAuth.instance.currentUser;

    await FirebaseFirestore.instance
        .collection("users")
        .doc(user!.uid)
        .collection("assignments")
        .doc(id)
        .delete();
  }

  Future<void> updateAssignmentStatus(String id, bool completed) async {
    User? user = FirebaseAuth.instance.currentUser;

    if (user == null) return;

    await FirebaseFirestore.instance
        .collection("users")
        .doc(user.uid)
        .collection("assignments")
        .doc(id)
        .update({"status": completed ? "Completed" : "Pending"});
  }

  void showAddAssignmentDialog() {
    showDialog(
      context: context,

      builder: (context) {
        return AlertDialog(
          title: const Text("Add Assignment"),

          content: Column(
            mainAxisSize: MainAxisSize.min,

            children: [
              TextField(
                controller: titleController,
                decoration: const InputDecoration(hintText: "Title"),
              ),

              TextField(
                controller: courseController,
                decoration: const InputDecoration(hintText: "Course"),
              ),

              TextField(
                controller: dueDateController,
                decoration: const InputDecoration(hintText: "Due Date"),
              ),

              TextField(
                controller: priorityController,
                decoration: const InputDecoration(hintText: "Priority"),
              ),
            ],
          ),

          actions: [
            ElevatedButton(onPressed: addAssignment, child: const Text("Save")),
          ],
        );
      },
    );
  }

  void showEditAssignmentDialog(String id, Map<String, dynamic> data) {
    TextEditingController title = TextEditingController(text: data["title"]);

    TextEditingController course = TextEditingController(text: data["course"]);

    TextEditingController dueDate = TextEditingController(
      text: data["dueDate"],
    );

    TextEditingController priority = TextEditingController(
      text: data["priority"],
    );

    showDialog(
      context: context,

      builder: (context) {
        return AlertDialog(
          title: const Text("Edit Assignment"),

          content: Column(
            mainAxisSize: MainAxisSize.min,

            children: [
              TextField(controller: title),

              TextField(controller: course),

              TextField(controller: dueDate),

              TextField(controller: priority),
            ],
          ),

          actions: [
            ElevatedButton(
              onPressed: () async {
                User? user = FirebaseAuth.instance.currentUser;

                await FirebaseFirestore.instance
                    .collection("users")
                    .doc(user!.uid)
                    .collection("assignments")
                    .doc(id)
                    .update({
                      "title": title.text,
                      "course": course.text,
                      "dueDate": dueDate.text,
                      "priority": priority.text,
                    });

                Navigator.pop(context);
              },

              child: const Text("Update"),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    User? user = FirebaseAuth.instance.currentUser;

    return Scaffold(
      appBar: AppBar(title: const Text("My Assignments")),

      floatingActionButton: FloatingActionButton(
        onPressed: showAddAssignmentDialog,

        child: const Icon(Icons.add),
      ),

      body: StreamBuilder(
        stream: FirebaseFirestore.instance
            .collection("users")
            .doc(user!.uid)
            .collection("assignments")
            .snapshots(),

        builder: (context, AsyncSnapshot snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          var assignments = snapshot.data.docs;

          return ListView.builder(
            itemCount: assignments.length,

            itemBuilder: (context, index) {
              var data = assignments[index].data();

              return Card(
                child: ListTile(
                  leading: Checkbox(
                    value: data["status"] == "Completed",
                    onChanged: (value) {
                      updateAssignmentStatus(
                        assignments[index].id,
                        value ?? false,
                      );
                    },
                  ),

                  title: Text(
                    data["title"],
                    style: TextStyle(
                      decoration: data["status"] == "Completed"
                          ? TextDecoration.lineThrough
                          : TextDecoration.none,
                    ),
                  ),

                  subtitle: Text(
                    "${data["course"]}\n"
                    "Due: ${data["dueDate"]}\n"
                    "Status: ${data["status"]}",
                  ),

                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,

                    children: [
                      IconButton(
                        icon: const Icon(Icons.edit),

                        onPressed: () {
                          showEditAssignmentDialog(assignments[index].id, data);
                        },
                      ),

                      IconButton(
                        icon: const Icon(Icons.delete),

                        onPressed: () {
                          deleteAssignment(assignments[index].id);
                        },
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
