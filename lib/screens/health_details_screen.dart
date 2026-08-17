import 'package:flutter/material.dart';
import 'recommended_plans_screen.dart';

class HealthDetailsScreen extends StatefulWidget {
  final String name;
  final int age;
  final String member;
  final String gender;
  final String city;

  const HealthDetailsScreen({
    super.key,
    required this.name,
    required this.age,
    required this.member,
    required this.gender,
    required this.city,
  });

  @override
  State<HealthDetailsScreen> createState() => _HealthDetailsScreenState();
}

class _HealthDetailsScreenState extends State<HealthDetailsScreen>
    with SingleTickerProviderStateMixin {
  String selectedCoverage = "₹10 Lakh";
  String selectedDisease = "No Disease";
  String selectedSurgery = "No";
  String selectedSmoking = "No";
  String selectedAlcohol = "No";

  final coverageList = ["₹10 Lakh", "₹15 Lakh", "₹20 Lakh"];
  final diseaseList = [
    "No Disease",
    "Diabetes",
    "Blood Pressure",
    "Heart Disease",
    "Asthma",
    "Thyroid",
    "Cancer",
    "Kidney Disease",
    "Other",
  ];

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
    animationController.dispose();
    super.dispose();
  }

  InputDecoration decoration(String label, IconData icon) {
    return InputDecoration(
      labelText: label,
      prefixIcon: Icon(icon, color: const Color(0xFF123D32)),
      filled: true,
      fillColor: const Color(0xFFF8FBFF),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(15),
        borderSide: BorderSide.none,
      ),
    );
  }

  Widget yesNoOption(
      String title,
      String selectedValue,
      ValueChanged<String> onChanged,
      IconData icon,
      ) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, color: const Color(0xFF123D32)),
                const SizedBox(width: 8),
                Text(
                  title,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
              ],
            ),
            Row(
              children: [
                Radio<String>(
                  value: "No",
                  groupValue: selectedValue,
                  onChanged: (value) => onChanged(value!),
                ),
                const Text("No"),
                const SizedBox(width: 18),
                Radio<String>(
                  value: "Yes",
                  groupValue: selectedValue,
                  onChanged: (value) => onChanged(value!),
                ),
                const Text("Yes"),
              ],
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFCFAF5),
      appBar: AppBar(
        title: const Text("Health Details"),
        centerTitle: true,
        backgroundColor: const Color(0xFF123D32),
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(22),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [
                    Color(0xFF123D32),
                    Color(0xFF1E5A49),
                  ],
                ),
                borderRadius: BorderRadius.circular(26),
              ),
              child: Column(
                children: [
                  AnimatedBuilder(
                    animation: animationController,
                    builder: (context, child) {
                      return Transform(
                        alignment: Alignment.center,
                        transform: Matrix4.identity()
                          ..setEntry(3, 2, 0.001)
                          ..rotateY(
                            (animationController.value - 0.5) * 0.45,
                          )
                          ..translate(
                            0.0,
                            animationController.value * 8,
                          ),
                        child: child,
                      );
                    },
                    child: const CircleAvatar(
                      radius: 42,
                      backgroundColor: Colors.white,
                      child: Icon(
                        Icons.health_and_safety,
                        size: 52,
                        color: Color(0xFF123D32),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    "Health Information",
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 23,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 5),
                  const Text(
                    "Get plans suitable for your health needs",
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.white70),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),
            Card(
              elevation: 5,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(22),
              ),
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Column(
                  children: [
                    DropdownButtonFormField<String>(
                      value: selectedCoverage,
                      decoration: decoration(
                        "Select Coverage Amount",
                        Icons.shield,
                      ),
                      items: coverageList
                          .map((item) => DropdownMenuItem(
                        value: item,
                        child: Text(item),
                      ))
                          .toList(),
                      onChanged: (value) {
                        setState(() => selectedCoverage = value!);
                      },
                    ),
                    const SizedBox(height: 15),
                    DropdownButtonFormField<String>(
                      value: selectedDisease,
                      decoration: decoration(
                        "Existing Disease",
                        Icons.medical_services,
                      ),
                      items: diseaseList
                          .map((item) => DropdownMenuItem(
                        value: item,
                        child: Text(item),
                      ))
                          .toList(),
                      onChanged: (value) {
                        setState(() => selectedDisease = value!);
                      },
                    ),
                    const SizedBox(height: 12),
                    yesNoOption(
                      "Previous Surgery",
                      selectedSurgery,
                          (value) => setState(() => selectedSurgery = value),
                      Icons.local_hospital,
                    ),
                    yesNoOption(
                      "Smoking",
                      selectedSmoking,
                          (value) => setState(() => selectedSmoking = value),
                      Icons.smoking_rooms,
                    ),
                    yesNoOption(
                      "Alcohol Consumption",
                      selectedAlcohol,
                          (value) => setState(() => selectedAlcohol = value),
                      Icons.local_bar,
                    ),
                    const SizedBox(height: 18),
                    SizedBox(
                      width: double.infinity,
                      height: 54,
                      child: ElevatedButton.icon(

                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFFE67862),
                          foregroundColor: Colors.white,
                          elevation: 0,
                        ),

                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => RecommendedPlansScreen(
                                selectedCoverage: selectedCoverage,
                                selectedMember: widget.member,
                                age: widget.age,
                                name: widget.name,
                              ),
                            ),
                          );
                        },
                        icon: const Icon(Icons.auto_awesome),
                        label: const Text(
                          "Show Recommended Plans",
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