import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../assignments/assignments_screen.dart';
import '../courses/courses_screen.dart';
import '../profile/profile_screen.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    User? user = FirebaseAuth.instance.currentUser;

    final hour = DateTime.now().hour;

    String greeting;

    if (hour < 12) {
      greeting = "Good Morning";
    } else if (hour < 17) {
      greeting = "Good Afternoon";
    } else {
      greeting = "Good Evening";
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          "ScholarFlow",
          style: TextStyle(fontWeight: FontWeight.bold),
        ),

        centerTitle: true,

        backgroundColor: Colors.blue,

        actions: [
          IconButton(icon: const Icon(Icons.notifications), onPressed: () {}),

          IconButton(
            icon: const Icon(Icons.person),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const ProfileScreen()),
              );
            },
          ),
        ],
      ),

      body: FutureBuilder<DocumentSnapshot>(
        future: FirebaseFirestore.instance
            .collection("users")
            .doc(user!.uid)
            .get(),

        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (!snapshot.hasData || !snapshot.data!.exists) {
            return const Center(child: Text("No profile found"));
          }

          Map<String, dynamic> data =
              snapshot.data!.data() as Map<String, dynamic>;

          return SingleChildScrollView(
            padding: const EdgeInsets.all(15),

            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,

              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "$greeting 👋",

                      style: const TextStyle(
                        fontSize: 26,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 5),

                    Text(
                      data["name"],

                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 8),

                const SizedBox(height: 15),

                Card(
                  elevation: 3,

                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(15),
                  ),

                  child: Padding(
                    padding: const EdgeInsets.all(15),

                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,

                      children: [
                        Row(
                          children: [
                            const Icon(Icons.school, color: Colors.blue),

                            const SizedBox(width: 10),

                            Text(
                              data["course"],
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 12),

                        Row(
                          children: [
                            const Icon(
                              Icons.calendar_today,
                              color: Colors.blue,
                            ),

                            const SizedBox(width: 10),

                            Text(
                              "${data["year"]} of Study",
                              style: const TextStyle(fontSize: 16),
                            ),
                          ],
                        ),

                        const SizedBox(height: 12),

                        Row(
                          children: [
                            const Icon(
                              Icons.account_balance,
                              color: Colors.blue,
                            ),

                            const SizedBox(width: 10),

                            Expanded(
                              child: Text(
                                data["university"],
                                style: const TextStyle(
                                  fontSize: 16,
                                  color: Colors.grey,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 20),

                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,

                  children: [
                    dashboardCard(context, Icons.book, "Courses"),

                    dashboardCard(context, Icons.assignment, "Assignments"),
                  ],
                ),

                const SizedBox(height: 15),

                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,

                  children: [
                    dashboardCard(context, Icons.schedule, "Timetable"),

                    dashboardCard(context, Icons.grade, "Results"),
                  ],
                ),

                const SizedBox(height: 25),

                const Text(
                  "Assignment Overview",

                  style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                ),

                const SizedBox(height: 15),

                StreamBuilder<QuerySnapshot>(
                  stream: FirebaseFirestore.instance
                      .collection("users")
                      .doc(user.uid)
                      .collection("assignments")
                      .snapshots(),

                  builder: (context, snapshot) {
                    if (!snapshot.hasData) {
                      return const CircularProgressIndicator();
                    }

                    var docs = snapshot.data!.docs;

                    int total = docs.length;

                    int completed = docs
                        .where((doc) => doc["status"] == "Completed")
                        .length;

                    int pending = docs
                        .where((doc) => doc["status"] == "Pending")
                        .length;

                    int high = docs
                        .where((doc) => doc["priority"] == "High")
                        .length;

                    double progress = total == 0 ? 0 : completed / total;

                    return Card(
                      elevation: 5,

                      child: Padding(
                        padding: const EdgeInsets.all(12),

                        child: Column(
                          children: [
                            Row(
                              children: [
                                statsCard(
                                  context,
                                  "Total",
                                  total.toString(),
                                  Icons.assignment,
                                  Colors.blue,
                                ),

                                statsCard(
                                  context,
                                  "Pending",
                                  pending.toString(),
                                  Icons.pending_actions,
                                  Colors.orange,
                                ),
                              ],
                            ),

                            Row(
                              children: [
                                statsCard(
                                  context,
                                  "Completed",
                                  completed.toString(),
                                  Icons.check_circle,
                                  Colors.green,
                                ),

                                statsCard(
                                  context,
                                  "High Priority",
                                  high.toString(),
                                  Icons.priority_high,
                                  Colors.red,
                                ),
                              ],
                            ),
                            const SizedBox(height: 20),

                            const Align(
                              alignment: Alignment.centerLeft,

                              child: Text(
                                "Progress",

                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16,
                                ),
                              ),
                            ),

                            const SizedBox(height: 10),

                            LinearProgressIndicator(
                              value: progress,
                              minHeight: 10,
                            ),

                            const SizedBox(height: 10),

                            Text(
                              "${(progress * 100).toStringAsFixed(0)}% Completed",
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget dashboardCard(BuildContext context, IconData icon, String title) {
    return GestureDetector(
      onTap: () {
        if (title == "Courses") {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const CoursesScreen()),
          );
        }

        if (title == "Assignments") {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const AssignmentsScreen()),
          );
        }
      },

      child: Container(
        width: MediaQuery.of(context).size.width * 0.42,

        height: 100,

        decoration: BoxDecoration(
          color: Colors.blue,

          borderRadius: BorderRadius.circular(15),
        ),

        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,

          children: [
            Icon(icon, color: Colors.white, size: 35),

            const SizedBox(height: 8),

            Text(
              title,

              style: const TextStyle(
                color: Colors.white,

                fontSize: 17,

                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget statsCard(
    BuildContext context,

    String title,

    String value,

    IconData icon,

    Color color,
  ) {
    return Expanded(
      child: GestureDetector(
        onTap: () {
          Navigator.push(
            context,

            MaterialPageRoute(builder: (_) => AssignmentsScreen(filter: title)),
          );
        },

        child: Container(
          margin: const EdgeInsets.all(5),

          padding: const EdgeInsets.all(10),

          decoration: BoxDecoration(
            color: color,

            borderRadius: BorderRadius.circular(15),
          ),

          child: Column(
            children: [
              Icon(icon, color: Colors.white, size: 25),

              const SizedBox(height: 5),

              Text(
                value,

                style: const TextStyle(
                  color: Colors.white,

                  fontSize: 22,

                  fontWeight: FontWeight.bold,
                ),
              ),

              Text(
                title,

                style: const TextStyle(color: Colors.white, fontSize: 12),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
