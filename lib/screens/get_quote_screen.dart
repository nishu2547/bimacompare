import 'package:flutter/material.dart';
import 'recommended_plans_screen.dart';

class GetQuoteScreen extends StatefulWidget {
  const GetQuoteScreen({super.key});

  @override
  State<GetQuoteScreen> createState() => _GetQuoteScreenState();
}

class _GetQuoteScreenState extends State<GetQuoteScreen> {
  final TextEditingController ageController = TextEditingController();

  String? selectedGender;
  String? selectedMember;
  String? selectedCoverage;

  @override
  void dispose() {
    ageController.dispose();
    super.dispose();
  }

  void findPlans() {
    final age = int.tryParse(ageController.text.trim());

    if (selectedGender == null ||
        selectedMember == null ||
        selectedCoverage == null ||
        age == null ||
        age < 18 ||
        age > 100) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            "Please select all details and enter a valid age.",
          ),
        ),
      );
      return;
    }

    Navigator.push(
      context,
      MaterialPageRoute(
         builder: (_) => RecommendedPlansScreen(
          selectedCoverage: selectedCoverage!,
          selectedMember: selectedMember!,
          age: age,
          name: "Customer",
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Get Quote"),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            const Icon(
              Icons.health_and_safety,
              size: 70,
              color: Color(0xFF0D3B36),
            ),

            const SizedBox(height: 12),

            const Text(
              "Find Your Best Health Insurance Plan",
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 8),

            const Text(
              "Enter your details to view suitable plans.",
              textAlign: TextAlign.center,
            ),

            const SizedBox(height: 28),

            TextField(
              controller: ageController,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                labelText: "Your Age",
                prefixIcon: const Icon(Icons.cake_outlined),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),

            const SizedBox(height: 15),

            DropdownButtonFormField<String>(
              value: selectedGender,
              decoration: InputDecoration(
                labelText: "Gender",
                prefixIcon: const Icon(Icons.person_outline),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              items: const [
                DropdownMenuItem(
                  value: "Male",
                  child: Text("Male"),
                ),
                DropdownMenuItem(
                  value: "Female",
                  child: Text("Female"),
                ),
                DropdownMenuItem(
                  value: "Other",
                  child: Text("Other"),
                ),
              ],
              onChanged: (value) {
                setState(() {
                  selectedGender = value;
                });
              },
            ),

            const SizedBox(height: 15),

            DropdownButtonFormField<String>(
              value: selectedMember,
              decoration: InputDecoration(
                labelText: "Policy For",
                prefixIcon: const Icon(Icons.family_restroom),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              items: const [
                DropdownMenuItem(
                  value: "Self",
                  child: Text("Self"),
                ),
                DropdownMenuItem(
                  value: "Family",
                  child: Text("Family"),
                ),
                DropdownMenuItem(
                  value: "Parents",
                  child: Text("Parents"),
                ),
              ],
              onChanged: (value) {
                setState(() {
                  selectedMember = value;
                });
              },
            ),

            const SizedBox(height: 15),

            DropdownButtonFormField<String>(
              value: selectedCoverage,
              decoration: InputDecoration(
                labelText: "Coverage Required",
                prefixIcon: const Icon(Icons.shield_outlined),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              items: const [
                DropdownMenuItem(
                  value: "₹10 Lakh",
                  child: Text("₹10 Lakh"),
                ),
                DropdownMenuItem(
                  value: "₹15 Lakh",
                  child: Text("₹15 Lakh"),
                ),
                DropdownMenuItem(
                  value: "₹20 Lakh",
                  child: Text("₹20 Lakh"),
                ),
              ],
              onChanged: (value) {
                setState(() {
                  selectedCoverage = value;
                });
              },
            ),

            const SizedBox(height: 30),

            SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton.icon(
                onPressed: findPlans,
                icon: const Icon(Icons.search),
                label: const Text(
                  "Find Best Plans",
                  style: TextStyle(fontSize: 17),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}