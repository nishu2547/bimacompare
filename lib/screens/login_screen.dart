import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:flutter/material.dart';

import 'admin_login_screen.dart';
import 'agent_login_screen.dart';
import 'home_screen.dart';
import 'register_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen>
    with SingleTickerProviderStateMixin {
  final loginIdController = TextEditingController();
  final passwordController = TextEditingController();

  late AnimationController animationController;
  bool isPasswordVisible = false;
  bool isLoading = false;

  @override
  void initState() {
    super.initState();

    animationController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    loginIdController.dispose();
    passwordController.dispose();
    animationController.dispose();
    super.dispose();
  }

  Future<String?> getEmailFromId(String loginId) async {
    if (loginId.contains("@")) {
      return loginId;
    }

    final snapshot = await FirebaseDatabase.instance
        .ref("userIds/$loginId/email")
        .get();

    if (snapshot.exists) {
      return snapshot.value.toString();
    }

    return null;
  }

  Future<void> loginUser() async {
    final loginId = loginIdController.text.trim().toLowerCase();
    final password = passwordController.text.trim();

    if (loginId.isEmpty || password.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Please enter your User ID/Email and password."),
        ),
      );
      return;
    }

    setState(() => isLoading = true);

    try {
      final email = await getEmailFromId(loginId);

      if (email == null) {
        throw Exception("User ID was not found.");
      }

      final userCredential =
      await FirebaseAuth.instance.signInWithEmailAndPassword(
        email: email,
        password: password,
      );

      await userCredential.user!.reload();

      final verifiedUser = FirebaseAuth.instance.currentUser!;

      if (!verifiedUser.emailVerified) {
        await FirebaseAuth.instance.signOut();

        throw Exception("Please verify your email before logging in.");
      }

      final uid = verifiedUser.uid;

      final roleSnapshot = await FirebaseDatabase.instance
          .ref("users/$uid/role")
          .get();

      final role = roleSnapshot.value?.toString();

      if (role != "user") {
        await FirebaseAuth.instance.signOut();

        throw Exception(
          "This is not a user account. Please select the correct login option.",
        );
      }

      if (!mounted) return;

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => const HomeScreen(),
        ),
      );
    } on FirebaseAuthException catch (error) {
      String message = "Login failed. Please try again.";

      if (error.code == "invalid-credential" ||
          error.code == "wrong-password") {
        message = "Invalid User ID/Email or password.";
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(message)),
        );
      }
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              error.toString().replaceFirst("Exception: ", ""),
            ),
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => isLoading = false);
      }
    }
  }

  Future<void> showForgotPasswordDialog() async {
    final resetController = TextEditingController();

    await showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text("Reset Password"),
          content: TextField(
            controller: resetController,
            decoration: const InputDecoration(
              labelText: "User ID or Email",
              hintText: "Example: riya@gmail.com",
              prefixIcon: Icon(Icons.email),
              border: OutlineInputBorder(),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext);
              },
              child: const Text("Cancel"),
            ),
            ElevatedButton(
              onPressed: () async {
                final loginId = resetController.text.trim().toLowerCase();

                if (loginId.isEmpty) {
                  return;
                }

                try {
                  final email = await getEmailFromId(loginId);

                  if (email == null) {
                    throw Exception("User ID was not found.");
                  }

                  await FirebaseAuth.instance.sendPasswordResetEmail(
                    email: email,
                  );

                  if (!mounted) return;

                  Navigator.pop(dialogContext);

                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                          "Password reset link has been sent to $email."
                      ),
                    ),
                  );
                } on FirebaseAuthException catch (error) {
                  String message = "Unable to send the reset link";

                  if (error.code == "invalid-email") {
                    message = "The email address is not valid";
                  }

                  if (mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text(message)),
                    );
                  }
                } catch (error) {
                  if (mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          error.toString().replaceFirst("Exception: ", ""),
                        ),
                      ),
                    );
                  }
                }
              },
              child: const Text("Send Link"),
            ),
          ],
        );
      },
    );

    resetController.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [
              Color(0xFF0D47A1),
              Color(0xFF1976D2),
              Color(0xFF64B5F6),
            ],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(22),
              child: Column(
                children: [
                  ScaleTransition(
                    scale: Tween<double>(
                      begin: 0.90,
                      end: 1.08,
                    ).animate(animationController),
                    child: CircleAvatar(
                      radius: 55,
                      backgroundColor: Colors.white,
                      child: ClipOval(
                        child: Image.asset(
                          "lib/assets/app_icon.png",
                          width: 95,
                          height: 95,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) {
                            return const Icon(
                              Icons.health_and_safety,
                              size: 65,
                              color: Color(0xFF1976D2),
                            );
                          },
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 18),

                  const Text(
                    "Welcome to BimaCompare",
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 30,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 8),

                  const Text(
                    "Login to compare your best insurance plan",
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.white70),
                  ),

                  const SizedBox(height: 28),

                  Card(
                    elevation: 10,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(24),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(22),
                      child: Column(
                        children: [
                          TextField(
                            controller: loginIdController,
                            decoration: const InputDecoration(
                              labelText: "User ID or Email",
                              hintText: "Example: riya123 or riya@gmail.com",
                              prefixIcon: Icon(Icons.person),
                              border: OutlineInputBorder(),
                            ),
                          ),

                          const SizedBox(height: 16),

                          TextField(
                            controller: passwordController,
                            obscureText: !isPasswordVisible,
                            decoration: InputDecoration(
                              labelText: "Password",
                              hintText: "Enter your password",
                              prefixIcon: const Icon(Icons.lock),
                              border: const OutlineInputBorder(),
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

                          Align(
                            alignment: Alignment.centerRight,
                            child: TextButton(
                              onPressed: showForgotPasswordDialog,
                              child: const Text("Forgot Password?"),
                            ),
                          ),

                          const SizedBox(height: 8),

                          SizedBox(
                            width: double.infinity,
                            height: 50,
                            child: ElevatedButton(
                              onPressed: isLoading ? null : loginUser,
                              child: isLoading
                                  ? const CircularProgressIndicator(
                                color: Colors.white,
                              )
                                  : const Text("Login as User"),
                            ),
                          ),

                          const SizedBox(height: 10),

                          OutlinedButton.icon(
                            onPressed: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => const AgentLoginScreen(),
                                ),
                              );
                            },
                            icon: const Icon(Icons.support_agent),
                            label: const Text("Login as Agent"),
                          ),

                          const SizedBox(height: 10),

                          OutlinedButton.icon(
                            onPressed: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => const AdminLoginScreen(),
                                ),
                              );
                            },
                            icon: const Icon(Icons.admin_panel_settings),
                            label: const Text("Login as Admin"),
                          ),

                          TextButton(
                            onPressed: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => const RegisterScreen(),
                                ),
                              );
                            },
                            child: const Text("New user? Register here"),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}