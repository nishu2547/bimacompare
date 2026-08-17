import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'recommended_plans_screen.dart';

class UserDetailsScreen extends StatefulWidget {
  const UserDetailsScreen({super.key});

  @override
  State<UserDetailsScreen> createState() => _UserDetailsScreenState();
}

class _UserDetailsScreenState extends State<UserDetailsScreen> {
  String selectedMember = "Self";
  String selectedCoverage = "₹10 Lakh";
  String selectedDisease = "No Existing Disease";
  String selectedSurgery = "No";

  final TextEditingController surgeryController = TextEditingController();
  final TextEditingController nameController = TextEditingController();
  final TextEditingController ageController = TextEditingController();

  final List<String> members = ["Self", "Self + Spouse", "Family", "Parents"];

  final List<String> coverage = [
    "₹5 Lakh",
    "₹10 Lakh",
    "₹15 Lakh",
    "₹25 Lakh",
    "₹50 Lakh",
  ];

  final List<String> diseases = [
    "No Existing Disease",
    "Diabetes",
    "High Blood Pressure",
    "Heart Disease",
    "Asthma",
    "Thyroid",
    "Cancer",
    "Kidney Disease",
    "Liver Disease",
    "Stroke",
    "Mental Health Condition",
    "Previous Surgery",
    "Hospitalized in Last 2 Years",
    "Other",
  ];

  @override
  void dispose() {
    nameController.dispose();
    ageController.dispose();
    surgeryController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Tell us your requirement"),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Full Name
            const Text(
              "Full Name",
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 10),

            TextField(
              controller: nameController,
              decoration: const InputDecoration(
                hintText: "Enter Full Name",
                prefixIcon: Icon(Icons.person_outline),
                border: OutlineInputBorder(),
              ),
            ),

            const SizedBox(height: 20),

            // Insurance For
            const Text(
              "Who needs insurance?",
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 10),

            DropdownButtonFormField<String>(
              initialValue: selectedMember,
              decoration: const InputDecoration(border: OutlineInputBorder()),
              items: members.map((item) {
                return DropdownMenuItem(value: item, child: Text(item));
              }).toList(),
              onChanged: (value) {
                setState(() {
                  selectedMember = value!;
                });
              },
            ),

            const SizedBox(height: 20),

            const Text(
              "Previous Surgery",
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 10),

            Row(
              children: [
                Expanded(
                  child: RadioListTile<String>(
                    title: const Text("No"),
                    value: "No",
                    groupValue: selectedSurgery,
                    onChanged: (value) {
                      setState(() {
                        selectedSurgery = value!;
                      });
                    },
                  ),
                ),
                Expanded(
                  child: RadioListTile<String>(
                    title: const Text("Yes"),
                    value: "Yes",
                    groupValue: selectedSurgery,
                    onChanged: (value) {
                      setState(() {
                        selectedSurgery = value!;
                      });
                    },
                  ),
                ),
              ],
            ),

            if (selectedSurgery == "Yes") ...[
              const SizedBox(height: 10),

              TextField(
                controller: surgeryController,
                decoration: const InputDecoration(
                  hintText: "Example: Heart Surgery (2022)",
                  prefixIcon: Icon(Icons.local_hospital),
                  border: OutlineInputBorder(),
                ),
              ),
            ],

            const SizedBox(height: 20),

            // Age
            const Text(
              "Enter Your Age",
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 10),

            TextField(
              controller: ageController,
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              decoration: const InputDecoration(
                hintText: "Enter Age",
                prefixIcon: Icon(Icons.cake),
                border: OutlineInputBorder(),
              ),
            ),

            const SizedBox(height: 20),

            // Coverage
            const Text(
              "Select Coverage Amount",
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 10),

            DropdownButtonFormField<String>(
              initialValue: selectedCoverage,
              decoration: const InputDecoration(border: OutlineInputBorder()),
              items: coverage.map((item) {
                return DropdownMenuItem(value: item, child: Text(item));
              }).toList(),
              onChanged: (value) {
                setState(() {
                  selectedCoverage = value!;
                });
              },
            ),

            const SizedBox(height: 20),

            // Disease
            const Text(
              "Existing Disease",
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 10),

            DropdownButtonFormField<String>(
              initialValue: selectedDisease,
              decoration: const InputDecoration(border: OutlineInputBorder()),
              items: diseases.map((item) {
                return DropdownMenuItem(value: item, child: Text(item));
              }).toList(),
              onChanged: (value) {
                setState(() {
                  selectedDisease = value!;
                });
              },
            ),

            const SizedBox(height: 30),

            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: () {
                  if (nameController.text.isEmpty) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text("Please enter your name")),
                    );
                    return;
                  }

                  if (ageController.text.isEmpty) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text("Please enter your age")),
                    );
                    return;
                  }

                  int? age = int.tryParse(ageController.text);

                  if (age == null || age < 18 || age > 100) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text("Please enter a valid age (18-100)"),
                      ),
                    );
                    return;
                  }

                  if (selectedSurgery == "Yes" &&
                      surgeryController.text.trim().isEmpty) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text("Please enter surgery details"),
                      ),
                    );
                    return;
                  }

                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => RecommendedPlansScreen(
                        selectedCoverage: selectedCoverage,
                        selectedMember: selectedMember,
                        age: age,
                        name: nameController.text,
                      ),
                    ),
                  );
                },
                child: const Text("Show Plans", style: TextStyle(fontSize: 18)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
