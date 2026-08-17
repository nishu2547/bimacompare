import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'health_details_screen.dart';

class BasicDetailsScreen extends StatefulWidget {
  const BasicDetailsScreen({super.key});

  @override
  State<BasicDetailsScreen> createState() => _BasicDetailsScreenState();
}

class _BasicDetailsScreenState extends State<BasicDetailsScreen>
    with SingleTickerProviderStateMixin {
  final nameController = TextEditingController();
  final ageController = TextEditingController();
  final cityController = TextEditingController();

  String selectedMember = "Self";
  String selectedGender = "Male";

  final members = ["Self", "Self + Spouse", "Family", "Parents"];
  final genders = ["Male", "Female", "Other"];

  late AnimationController animationController;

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
    nameController.dispose();
    ageController.dispose();
    cityController.dispose();
    animationController.dispose();
    super.dispose();
  }

  InputDecoration decoration(String label, IconData icon, {String? hint}) {
    return InputDecoration(
      labelText: label,
      hintText: hint,
      prefixIcon: Icon(icon, color: const Color(0xFF123D32)),
      filled: true,
      fillColor: Colors.white,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(15),
        borderSide: const BorderSide(color: Color(0xFFD9E1DB)),
      ),
    );
  }

  void goToNext() {
    final age = int.tryParse(ageController.text);

    if (nameController.text.trim().isEmpty ||
        cityController.text.trim().isEmpty ||
        age == null ||
        age < 18 ||
        age > 100) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Please enter valid details and age (18-100)"),
        ),
      );
      return;
    }

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => HealthDetailsScreen(
          name: nameController.text.trim(),
          age: age,
          member: selectedMember,
          gender: selectedGender,
          city: cityController.text.trim(),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFCFAF5),
      appBar: AppBar(
        title: const Text("Basic Details"),
        centerTitle: true,
        backgroundColor: const Color(0xFFFCFAF5),
        foregroundColor: const Color(0xFF123D32),
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(18),
        child: Column(
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(22),
              decoration: BoxDecoration(
                color: const Color(0xFFE9F0EB),
                borderRadius: BorderRadius.circular(26),
              ),
              child: Column(
                children: [
                  AnimatedBuilder(
                    animation: animationController,
                    builder: (context, child) {
                      return Transform.translate(
                        offset: Offset(0, animationController.value * 8),
                        child: child,
                      );
                    },
                    child: const CircleAvatar(
                      radius: 40,
                      backgroundColor: Color(0xFF123D32),
                      child: Icon(
                        Icons.person_pin_circle,
                        color: Colors.white,
                        size: 50,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    "Tell us about yourself",
                    style: TextStyle(
                      color: Color(0xFF123D32),
                      fontSize: 23,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    "This helps us find suitable insurance plans",
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Color(0xFF50645C)),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),
            Card(
              elevation: 0,
              color: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(22),
                side: const BorderSide(color: Color(0xFFD9E1DB)),
              ),
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Column(
                  children: [
                    const Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        "Personal Information",
                        style: TextStyle(
                          fontSize: 19,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF123D32),
                        ),
                      ),
                    ),
                    const SizedBox(height: 18),
                    TextField(
                      controller: nameController,
                      decoration: decoration(
                        "Full Name",
                        Icons.person,
                        hint: "Example: Riya Sharma",
                      ),
                    ),
                    const SizedBox(height: 15),
                    DropdownButtonFormField<String>(
                      value: selectedMember,
                      decoration: decoration(
                        "Who needs insurance?",
                        Icons.family_restroom,
                      ),
                      items: members
                          .map((item) => DropdownMenuItem(
                        value: item,
                        child: Text(item),
                      ))
                          .toList(),
                      onChanged: (value) {
                        setState(() => selectedMember = value!);
                      },
                    ),
                    const SizedBox(height: 15),
                    DropdownButtonFormField<String>(
                      value: selectedGender,
                      decoration: decoration(
                        "Gender",
                        Icons.person_outline,
                      ),
                      items: genders
                          .map((item) => DropdownMenuItem(
                        value: item,
                        child: Text(item),
                      ))
                          .toList(),
                      onChanged: (value) {
                        setState(() => selectedGender = value!);
                      },
                    ),
                    const SizedBox(height: 15),
                    TextField(
                      controller: ageController,
                      keyboardType: TextInputType.number,
                      inputFormatters: [
                        FilteringTextInputFormatter.digitsOnly,
                      ],
                      decoration: decoration(
                        "Age",
                        Icons.cake,
                        hint: "Example: 25",
                      ),
                    ),
                    const SizedBox(height: 15),
                    TextField(
                      controller: cityController,
                      decoration: decoration(
                        "City",
                        Icons.location_city,
                        hint: "Example: Hyderabad",
                      ),
                    ),
                    const SizedBox(height: 25),
                    SizedBox(
                      width: double.infinity,
                      height: 54,
                      child: ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFFE67862),
                          foregroundColor: Colors.white,
                          elevation: 0,
                        ),
                        onPressed: goToNext,
                        icon: const Icon(Icons.arrow_forward),
                        label: const Text(
                          "Next: Health Details",
                          style: TextStyle(fontSize: 16),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}