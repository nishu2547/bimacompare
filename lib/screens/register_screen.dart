import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'login_screen.dart';
import 'email_verification_screen.dart';

import 'home_screen.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final nameController = TextEditingController();
  final userIdController = TextEditingController();
  final emailController = TextEditingController();
  final mobileController = TextEditingController();
  final passwordController = TextEditingController();

  bool isPasswordVisible = false;
  bool isLoading = false;

  @override
  void dispose() {
    nameController.dispose();
    userIdController.dispose();
    emailController.dispose();
    mobileController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  InputDecoration decoration(
      String label,
      IconData icon,
      String hint, {
        String? helper,
      }) {
    return InputDecoration(
      labelText: label,
      hintText: hint,
      helperText: helper,
      prefixIcon: Icon(icon, color: const Color(0xFF1976D2)),
      filled: true,
      fillColor: Colors.white,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide.none,
      ),
    );
  }

  Future<void> registerUser() async {
    final name = nameController.text.trim();
    final userId = userIdController.text.trim().toLowerCase();
    final email = emailController.text.trim();
    final mobile = mobileController.text.trim();
    final password = passwordController.text.trim();

    if (name.isEmpty ||
        userId.isEmpty ||
        email.isEmpty ||
        mobile.isEmpty ||
        password.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Please fill all details"),
        ),
      );
      return;
    }

    if (!RegExp(r'^[a-z0-9_]{4,15}$').hasMatch(userId)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            "User ID: 4-15 small letters, numbers or underscore only",
          ),
        ),
      );
      return;
    }

    if (mobile.length != 10) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Mobile number exactly 10 digits ka hona chahiye"),
        ),
      );
      return;
    }

    if (password.length < 6) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Password minimum 6 characters ka rakho"),
        ),
      );
      return;
    }

    setState(() => isLoading = true);

    try {
      final userIdRef = FirebaseDatabase.instance.ref("userIds/$userId");
      final userIdCheck = await userIdRef.get();

      if (userIdCheck.exists) {
        if (!mounted) return;

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("This User ID is already taken"),
          ),
        );
        return;
      }

      final userCredential =
      await FirebaseAuth.instance.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      final uid = userCredential.user!.uid;

      await userCredential.user?.updateDisplayName(name);
      await userCredential.user?.sendEmailVerification();

      await FirebaseDatabase.instance.ref("users/$uid").set({
        "name": name,
        "userId": userId,
        "email": email,
        "mobile": mobile,
        "role": "user",
        "createdAt": ServerValue.timestamp,
      });

      await userIdRef.set({
        "email": email,
        "uid": uid,
      });

      if (!mounted) return;

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => const EmailVerificationScreen(),
        ),
      );
    } on FirebaseAuthException catch (error) {
      if (!mounted) return;

      String message = "Registration failed";

      if (error.code == "email-already-in-use") {
        message = "This email is already registered";
      } else if (error.code == "invalid-email") {
        message = "Please enter a valid email address";
      } else if (error.code == "weak-password") {
        message = "Password is too weak";
      }

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(message)),
      );
    } finally {
      if (mounted) {
        setState(() => isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF3F8FF),
      appBar: AppBar(
        title: const Text("Create Account"),
        centerTitle: true,
        backgroundColor: const Color(0xFF1976D2),
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Card(
          elevation: 4,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              children: [
                const Icon(
                  Icons.person_add_alt_1,
                  size: 55,
                  color: Color(0xFF1976D2),
                ),

                const SizedBox(height: 10),

                const Text(
                  "Create your BimaCompare account",
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 20),

                TextField(
                  controller: nameController,
                  decoration: decoration(
                    "Full Name",
                    Icons.person,
                    "Example: Riya Sharma",
                  ),
                ),

                const SizedBox(height: 15),

                TextField(
                  controller: userIdController,
                  textCapitalization: TextCapitalization.none,
                  decoration: decoration(
                    "Create User ID",
                    Icons.alternate_email,
                    "Example: agent_riya",
                    helper: "Use small letters, numbers and underscore only",
                  ),
                ),

                const SizedBox(height: 15),

                TextField(
                  controller: emailController,
                  keyboardType: TextInputType.emailAddress,
                  decoration: decoration(
                    "Email Address",
                    Icons.email,
                    "Example: riya@gmail.com",
                  ),
                ),

                const SizedBox(height: 15),

                TextField(
                  controller: mobileController,
                  maxLength: 10,
                  keyboardType: TextInputType.phone,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  decoration: decoration(
                    "Mobile Number",
                    Icons.phone,
                    "Example: 9876543210",
                  ).copyWith(counterText: ""),
                ),

                const SizedBox(height: 15),

                TextField(
                  controller: passwordController,
                  obscureText: !isPasswordVisible,
                  decoration: decoration(
                    "Password",
                    Icons.lock,
                    "Minimum 6 characters",
                  ).copyWith(
                    suffixIcon: IconButton(
                      icon: Icon(
                        isPasswordVisible
                            ? Icons.visibility
                            : Icons.visibility_off,
                      ),
                      onPressed: () {
                        setState(() {
                          isPasswordVisible = !isPasswordVisible;
                        });
                      },
                    ),
                  ),
                ),

                const SizedBox(height: 22),

                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton.icon(
                    onPressed: isLoading ? null : registerUser,
                    icon: isLoading
                        ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(
                        color: Colors.white,
                        strokeWidth: 2,
                      ),
                    )
                        : const Icon(Icons.app_registration),
                    label: Text(
                      isLoading ? "Creating Account..." : "Create Account",
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}