import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class CompleteProfileScreen extends StatefulWidget {
  const CompleteProfileScreen({super.key});

  @override
  State<CompleteProfileScreen> createState() => _CompleteProfileScreenState();
}

class _CompleteProfileScreenState extends State<CompleteProfileScreen> {
  final nameController = TextEditingController();
  final universityController = TextEditingController();
  final courseController = TextEditingController();
  final yearController = TextEditingController();

  Future<void> saveProfile() async {
    try {
      User? user = FirebaseAuth.instance.currentUser;

      if (user == null) return;

      await FirebaseFirestore.instance.collection("users").doc(user.uid).set({
        "name": nameController.text.trim(),

        "email": user.email,

        "university": universityController.text.trim(),

        "course": courseController.text.trim(),

        "year": yearController.text.trim(),

        "profileCompleted": true,
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Profile saved successfully!")),
      );

      Navigator.pushReplacementNamed(context, "/dashboard");
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(e.toString())));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.blue,

      body: Padding(
        padding: const EdgeInsets.all(30),

        child: Center(
          child: SingleChildScrollView(
            child: Column(
              children: [
                const Icon(Icons.school, size: 90, color: Colors.white),

                const SizedBox(height: 20),

                const Text(
                  "Complete Your Profile",
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),

                const SizedBox(height: 30),

                buildField("Full Name", nameController),

                const SizedBox(height: 15),

                buildField("University", universityController),

                const SizedBox(height: 15),

                buildField("Course", courseController),

                const SizedBox(height: 15),

                buildField("Year of Study", yearController),

                const SizedBox(height: 30),

                ElevatedButton(
                  onPressed: saveProfile,

                  child: const Text("Save Profile"),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget buildField(String hint, TextEditingController controller) {
    return TextField(
      controller: controller,

      decoration: InputDecoration(
        hintText: hint,

        filled: true,

        fillColor: Colors.white,

        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }
}
