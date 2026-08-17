import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/insurance_plan.dart';

class ProposalScreen extends StatefulWidget {
  final InsurancePlan plan;

  const ProposalScreen({
    super.key,
    required this.plan,
  });

  @override
  State<ProposalScreen> createState() => _ProposalScreenState();
}

class _ProposalScreenState extends State<ProposalScreen>
    with SingleTickerProviderStateMixin {
  final nameController = TextEditingController();
  final mobileController = TextEditingController();
  final emailController = TextEditingController();

  DateTime? selectedDate;
  String? selectedGender;
  String? selectedMember;
  bool isLoading = false;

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
    mobileController.dispose();
    emailController.dispose();
    animationController.dispose();
    super.dispose();
  }

  InputDecoration decoration(
      String label,
      IconData icon, {
        String? hint,
      }) {
    return InputDecoration(
      labelText: label,
      hintText: hint,
      prefixIcon: Icon(icon, color: const Color(0xFF1976D2)),
      filled: true,
      fillColor: const Color(0xFFF8FBFF),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(15),
        borderSide: BorderSide.none,
      ),
    );
  }

  Future<void> selectDOB() async {
    final date = await showDatePicker(
      context: context,
      initialDate: DateTime.now().subtract(
        const Duration(days: 365 * 25),
      ),
      firstDate: DateTime(1920),
      lastDate: DateTime.now(),
    );

    if (date != null) {
      setState(() => selectedDate = date);
    }
  }

  Future<void> submitProposal() async {
    if (nameController.text.trim().isEmpty ||
        mobileController.text.trim().length != 10 ||
        emailController.text.trim().isEmpty ||
        selectedDate == null ||
        selectedGender == null ||
        selectedMember == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Please fill all proposal details correctly"),
        ),
      );
      return;
    }

    setState(() => isLoading = true);

    try {
      final user = FirebaseAuth.instance.currentUser;

      await FirebaseDatabase.instance.ref("proposals").push().set({
        "userId": user?.uid ?? "",
        "customerName": nameController.text.trim(),
        "mobile": mobileController.text.trim(),
        "email": emailController.text.trim(),
        "dateOfBirth":
        "${selectedDate!.day}/${selectedDate!.month}/${selectedDate!.year}",
        "gender": selectedGender,
        "policyFor": selectedMember,
        "company": widget.plan.company,
        "planName": widget.plan.planName,
        "sumInsured": widget.plan.sumInsured,
        "premium": widget.plan.premium,
        "status": "New",
        "createdAt": ServerValue.timestamp,
      });

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Proposal Submitted Successfully"),
        ),
      );

      Navigator.pop(context);
    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Proposal could not be saved. Please check your internet connection."),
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
        title: const Text("Proposal Form"),
        centerTitle: true,
        backgroundColor: const Color(0xFF1976D2),
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [
                    Color(0xFF0D47A1),
                    Color(0xFF1976D2),
                    Color(0xFF64B5F6),
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(26),
                boxShadow: [
                  BoxShadow(
                    color: Colors.blue.shade200,
                    blurRadius: 15,
                    offset: const Offset(0, 7),
                  ),
                ],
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
                      radius: 40,
                      backgroundColor: Colors.white,
                      child: Icon(
                        Icons.assignment_turned_in,
                        color: Color(0xFF1976D2),
                        size: 46,
                      ),
                    ),
                  ),

                  const SizedBox(height: 12),

                  const Text(
                    "Complete Your Proposal",
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 23,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 6),

                  Text(
                    widget.plan.planName,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: Colors.white70,
                      fontSize: 16,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 16),

            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Colors.green.shade50,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: Colors.green.shade100),
              ),
              child: Row(
                children: [
                  const CircleAvatar(
                    backgroundColor: Colors.white,
                    child: Icon(
                      Icons.health_and_safety,
                      color: Colors.green,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.plan.company,
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          "${widget.plan.sumInsured} - ${widget.plan.premium}",
                          style: const TextStyle(
                            color: Colors.green,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 16),

            Card(
              elevation: 5,
              shadowColor: Colors.blue.shade100,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(22),
              ),
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Column(
                  children: [
                    const Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        "Personal Details",
                        style: TextStyle(
                          fontSize: 19,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF0D47A1),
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

                    TextField(
                      controller: mobileController,
                      maxLength: 10,
                      keyboardType: TextInputType.phone,
                      inputFormatters: [
                        FilteringTextInputFormatter.digitsOnly,
                      ],
                      decoration: decoration(
                        "Mobile Number",
                        Icons.phone,
                        hint: "Example: 9876543210",
                      ).copyWith(counterText: ""),
                    ),

                    const SizedBox(height: 15),

                    TextField(
                      controller: emailController,
                      keyboardType: TextInputType.emailAddress,
                      decoration: decoration(
                        "Email Address",
                        Icons.email,
                        hint: "Example: riya@gmail.com",
                      ),
                    ),

                    const SizedBox(height: 15),

                    InkWell(
                      onTap: selectDOB,
                      borderRadius: BorderRadius.circular(15),
                      child: InputDecorator(
                        decoration: decoration(
                          "Date of Birth",
                          Icons.calendar_month,
                        ),
                        child: Text(
                          selectedDate == null
                              ? "Select your date of birth"
                              : "${selectedDate!.day}/${selectedDate!.month}/${selectedDate!.year}",
                        ),
                      ),
                    ),

                    const SizedBox(height: 15),

                    DropdownButtonFormField<String>(
                      value: selectedGender,
                      decoration: decoration(
                        "Gender",
                        Icons.person_outline,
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
                        setState(() => selectedGender = value);
                      },
                    ),

                    const SizedBox(height: 15),

                    DropdownButtonFormField<String>(
                      value: selectedMember,
                      decoration: decoration(
                        "Policy For",
                        Icons.family_restroom,
                      ),
                      items: const [
                        DropdownMenuItem(
                          value: "Self",
                          child: Text("Self"),
                        ),
                        DropdownMenuItem(
                          value: "Spouse",
                          child: Text("Spouse"),
                        ),
                        DropdownMenuItem(
                          value: "Child",
                          child: Text("Child"),
                        ),
                        DropdownMenuItem(
                          value: "Parents",
                          child: Text("Parents"),
                        ),
                        DropdownMenuItem(
                          value: "Family Floater",
                          child: Text("Family Floater"),
                        ),
                      ],
                      onChanged: (value) {
                        setState(() => selectedMember = value);
                      },
                    ),

                    const SizedBox(height: 24),

                    SizedBox(
                      width: double.infinity,
                      height: 54,
                      child: ElevatedButton.icon(
                        onPressed: isLoading ? null : submitProposal,
                        icon: isLoading
                            ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(
                            color: Colors.white,
                            strokeWidth: 2,
                          ),
                        )
                            : const Icon(Icons.send),
                        label: Text(
                          isLoading
                              ? "Submitting..."
                              : "Submit Proposal",
                          style: const TextStyle(fontSize: 16),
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