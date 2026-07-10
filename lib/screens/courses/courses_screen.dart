import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class CoursesScreen extends StatefulWidget {
  const CoursesScreen({super.key});

  @override
  State<CoursesScreen> createState() => _CoursesScreenState();
}

class _CoursesScreenState extends State<CoursesScreen> {
  final nameController = TextEditingController();
  final codeController = TextEditingController();
  final creditsController = TextEditingController();
  final semesterController = TextEditingController();

  Future<void> addCourse() async {
    User? user = FirebaseAuth.instance.currentUser;

    if (user == null) return;

    await FirebaseFirestore.instance
        .collection("users")
        .doc(user.uid)
        .collection("courses")
        .add({
          "name": nameController.text.trim(),

          "code": codeController.text.trim(),

          "credits": creditsController.text.trim(),

          "semester": semesterController.text.trim(),
        });

    nameController.clear();
    codeController.clear();
    creditsController.clear();
    semesterController.clear();

    Navigator.pop(context);
  }

  void showAddCourseDialog() {
    showDialog(
      context: context,

      builder: (context) {
        return AlertDialog(
          title: const Text("Add Course"),

          content: Column(
            mainAxisSize: MainAxisSize.min,

            children: [
              TextField(
                controller: nameController,

                decoration: const InputDecoration(hintText: "Course Name"),
              ),

              TextField(
                controller: codeController,

                decoration: const InputDecoration(hintText: "Course Code"),
              ),

              TextField(
                controller: creditsController,

                decoration: const InputDecoration(hintText: "Credits"),
              ),

              TextField(
                controller: semesterController,

                decoration: const InputDecoration(hintText: "Semester"),
              ),
            ],
          ),

          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context);
              },

              child: const Text("Cancel"),
            ),

            ElevatedButton(onPressed: addCourse, child: const Text("Save")),
          ],
        );
      },
    );
  }

  void showEditCourseDialog(
    BuildContext context,

    String courseId,

    Map<String, dynamic> course,
  ) {
    final editName = TextEditingController(text: course["name"]);

    final editCode = TextEditingController(text: course["code"]);

    final editCredits = TextEditingController(text: course["credits"]);

    final editSemester = TextEditingController(text: course["semester"]);

    showDialog(
      context: context,

      builder: (context) {
        return AlertDialog(
          title: const Text("Edit Course"),

          content: Column(
            mainAxisSize: MainAxisSize.min,

            children: [
              TextField(
                controller: editName,

                decoration: const InputDecoration(hintText: "Course Name"),
              ),

              TextField(
                controller: editCode,

                decoration: const InputDecoration(hintText: "Course Code"),
              ),

              TextField(
                controller: editCredits,

                decoration: const InputDecoration(hintText: "Credits"),
              ),

              TextField(
                controller: editSemester,

                decoration: const InputDecoration(hintText: "Semester"),
              ),
            ],
          ),

          actions: [
            ElevatedButton(
              onPressed: () async {
                User? user = FirebaseAuth.instance.currentUser;

                await FirebaseFirestore.instance
                    .collection("users")
                    .doc(user!.uid)
                    .collection("courses")
                    .doc(courseId)
                    .update({
                      "name": editName.text,

                      "code": editCode.text,

                      "credits": editCredits.text,

                      "semester": editSemester.text,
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
      appBar: AppBar(
        title: const Text("My Courses"),

        backgroundColor: Colors.blue,
      ),

      floatingActionButton: FloatingActionButton(
        onPressed: showAddCourseDialog,

        child: const Icon(Icons.add),
      ),

      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection("users")
            .doc(user!.uid)
            .collection("courses")
            .snapshots(),

        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          var courses = snapshot.data!.docs;

          if (courses.isEmpty) {
            return const Center(child: Text("No courses added yet"));
          }

          return ListView.builder(
            itemCount: courses.length,

            itemBuilder: (context, index) {
              var course = courses[index].data() as Map<String, dynamic>;

              return Card(
                margin: const EdgeInsets.all(10),

                child: ListTile(
                  leading: const Icon(Icons.book),

                  title: Text(course["name"]),

                  subtitle: Text(
                    "${course["code"]} | Credits: ${course["credits"]} | Semester ${course["semester"]}",
                  ),

                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,

                    children: [
                      IconButton(
                        icon: const Icon(Icons.edit, color: Colors.blue),

                        onPressed: () {
                          showEditCourseDialog(
                            context,

                            courses[index].id,

                            course,
                          );
                        },
                      ),

                      IconButton(
                        icon: const Icon(Icons.delete, color: Colors.red),

                        onPressed: () async {
                          await FirebaseFirestore.instance
                              .collection("users")
                              .doc(user.uid)
                              .collection("courses")
                              .doc(courses[index].id)
                              .delete();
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
