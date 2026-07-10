import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final nameController = TextEditingController();
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  final universityController = TextEditingController();
  final courseController = TextEditingController();
  final yearController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.blue,

      body: Padding(
        padding: const EdgeInsets.all(30),

        child: Center(
          child: SingleChildScrollView(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,

              children: [
                const Icon(Icons.person_add, size: 90, color: Colors.white),

                const SizedBox(height: 20),

                const Text(
                  'Create Account',
                  style: TextStyle(
                    fontSize: 32,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),

                const SizedBox(height: 30),

                TextField(
                  controller: nameController,
                  decoration: inputDecoration("Full Name"),
                ),

                const SizedBox(height: 15),

                TextField(
                  controller: emailController,
                  decoration: inputDecoration("Email"),
                ),

                const SizedBox(height: 15),

                TextField(
                  controller: passwordController,
                  obscureText: true,
                  decoration: inputDecoration("Password"),
                ),

                const SizedBox(height: 15),

                TextField(
                  controller: universityController,
                  decoration: inputDecoration("University"),
                ),

                const SizedBox(height: 15),

                TextField(
                  controller: courseController,
                  decoration: inputDecoration("Course"),
                ),

                const SizedBox(height: 15),

                TextField(
                  controller: yearController,
                  decoration: inputDecoration("Year of Study"),
                ),

                const SizedBox(height: 30),

                ElevatedButton(
                  onPressed: () async {
                    try {
                      // Create Firebase Authentication account
                      UserCredential userCredential = await FirebaseAuth
                          .instance
                          .createUserWithEmailAndPassword(
                            email: emailController.text.trim(),

                            password: passwordController.text.trim(),
                          );

                      // Save extra information in Firestore
                      await FirebaseFirestore.instance
                          .collection("users")
                          .doc(userCredential.user!.uid)
                          .set({
                            "name": nameController.text.trim(),

                            "email": emailController.text.trim(),

                            "university": universityController.text.trim(),

                            "course": courseController.text.trim(),

                            "year": yearController.text.trim(),
                          });

                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text("Account created successfully!"),
                        ),
                      );
                    } catch (e) {
                      ScaffoldMessenger.of(
                        context,
                      ).showSnackBar(SnackBar(content: Text(e.toString())));
                    }
                  },

                  child: const Text("Create Account"),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  InputDecoration inputDecoration(String hint) {
    return InputDecoration(
      hintText: hint,

      filled: true,

      fillColor: Colors.white,

      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
    );
  }
}
