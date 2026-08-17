import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:flutter/material.dart';
import 'agent_dashboard_screen.dart';

class AgentLoginScreen extends StatefulWidget {
  const AgentLoginScreen({super.key});

  @override
  State<AgentLoginScreen> createState() => _AgentLoginScreenState();
}

class _AgentLoginScreenState extends State<AgentLoginScreen> {
  final loginIdController = TextEditingController();
  final passwordController = TextEditingController();

  bool isPasswordVisible = false;
  bool isLoading = false;

  @override
  void dispose() {
    loginIdController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  Future<String?> getEmailFromId(String loginId) async {
    if (loginId.contains("@")) {
      return loginId;
    }

    final snapshot = await FirebaseDatabase.instance
        .ref("userIds/${loginId.toLowerCase()}/email")
        .get();

    return snapshot.value?.toString();
  }

  Future<void> loginAgent() async {
    final loginId = loginIdController.text.trim().toLowerCase();
    final password = passwordController.text.trim();

    if (loginId.isEmpty || password.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Please enter your Agent ID/Email and password."),
        ),
      );
      return;
    }

    setState(() => isLoading = true);

    try {
      final email = await getEmailFromId(loginId);

      if (email == null) {
        throw Exception("Agent ID was not found.");
      }

      final userCredential =
      await FirebaseAuth.instance.signInWithEmailAndPassword(
        email: email,
        password: password,
      );

      final roleSnapshot = await FirebaseDatabase.instance
          .ref("users/${userCredential.user!.uid}/role")
          .get();

      if (roleSnapshot.value?.toString() != "agent") {
        await FirebaseAuth.instance.signOut();

        throw Exception(
          "This account is not registered as an agent.",
        );
      }

      if (!mounted) return;

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => const AgentDashboardScreen(),
        ),
      );
    } on FirebaseAuthException catch (error) {
      if (!mounted) return;

      String message = "Login failed. Please try again.";

      if (error.code == "invalid-credential" ||
          error.code == "wrong-password") {
        message = "Invalid Agent ID/Email or password.";
      }

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(message)),
      );
    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            error.toString().replaceFirst("Exception: ", ""),
          ),
        ),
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
        title: const Text("Agent Login"),
        centerTitle: true,
        backgroundColor: const Color(0xFF1976D2),
        foregroundColor: Colors.white,
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(22),
          child: Card(
            elevation: 6,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(22),
            ),
            child: Padding(
              padding: const EdgeInsets.all(22),
              child: Column(
                children: [
                  const CircleAvatar(
                    radius: 42,
                    backgroundColor: Color(0xFFE3F2FD),
                    child: Icon(
                      Icons.support_agent,
                      size: 50,
                      color: Color(0xFF1976D2),
                    ),
                  ),
                  const SizedBox(height: 15),
                  const Text(
                    "Agent Portal",
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 25),
                  TextField(
                    controller: loginIdController,
                    decoration: const InputDecoration(
                      labelText: "Agent ID or Email",
                      prefixIcon: Icon(Icons.badge),
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 15),
                  TextField(
                    controller: passwordController,
                    obscureText: !isPasswordVisible,
                    decoration: InputDecoration(
                      labelText: "Password",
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
                  const SizedBox(height: 25),
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton.icon(
                      onPressed: isLoading ? null : loginAgent,
                      icon: const Icon(Icons.login),
                      label: isLoading
                          ? const CircularProgressIndicator()
                          : const Text("Login as Agent"),
                    ),
                  ),
                  TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text("Back to User Login"),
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