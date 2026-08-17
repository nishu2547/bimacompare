import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import 'login_screen.dart';

class AgentDashboardScreen extends StatelessWidget {
  const AgentDashboardScreen({super.key});

  static const blue = Color(0xFF1976D2);
  static const darkBlue = Color(0xFF0D47A1);

  Future<void> makeCall(String mobile) async {
    final url = Uri.parse("tel:$mobile");

    if (await canLaunchUrl(url)) {
      await launchUrl(url);
    }
  }

  Future<void> updateStatus(String proposalId, String status) async {
    await FirebaseDatabase.instance.ref("proposals/$proposalId").update({
      "status": status,
    });
  }

  String formatDate(DateTime date) {
    final day = date.day.toString().padLeft(2, "0");
    final month = date.month.toString().padLeft(2, "0");

    return "$day-$month-${date.year}";
  }

  Future<void> scheduleFollowUp(
      BuildContext context,
      String proposalId,
      ) async {
    final selectedDate = await showDatePicker(
      context: context,
      initialDate: DateTime.now().add(const Duration(days: 1)),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );

    if (selectedDate == null) return;

    await FirebaseDatabase.instance.ref("proposals/$proposalId").update({
      "nextFollowUp": formatDate(selectedDate),
      "status": "Follow-up Scheduled",
    });

    if (!context.mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          "Follow-up scheduled for ${formatDate(selectedDate)}",
        ),
      ),
    );
  }

  Future<void> logout(BuildContext context) async {
    await FirebaseAuth.instance.signOut();

    if (!context.mounted) return;

    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const LoginScreen()),
          (route) => false,
    );
  }

  Color statusColor(String status) {
    if (status == "Contacted") return Colors.green;
    if (status.contains("Follow-up")) return Colors.orange;
    if (status == "Assigned") return Colors.blue;
    return Colors.grey;
  }

  Widget statCard({
    required IconData icon,
    required String number,
    required String label,
    required Color color,
  }) {
    return Expanded(
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 4),
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: color.withOpacity(0.25)),
        ),
        child: Column(
          children: [
            Icon(icon, color: color),
            const SizedBox(height: 6),
            Text(
              number,
              style: TextStyle(
                color: color,
                fontWeight: FontWeight.bold,
                fontSize: 21,
              ),
            ),
            Text(
              label,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 11),
            ),
          ],
        ),
      ),
    );
  }

  Widget proposalCard(
      BuildContext context,
      Map<String, dynamic> proposal,
      ) {
    final customerName = proposal["customerName"]?.toString() ?? "Customer";
    final mobile = proposal["mobile"]?.toString() ?? "Mobile not available";
    final planName = proposal["planName"]?.toString() ?? "Plan";
    final company = proposal["company"]?.toString() ?? "Insurance Company";
    final status = proposal["status"]?.toString() ?? "Assigned";
    final followUpDate = proposal["nextFollowUp"]?.toString() ?? "";
    final proposalId = proposal["proposalId"]?.toString() ?? "";

    return Card(
      elevation: 3,
      margin: const EdgeInsets.only(bottom: 14),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const CircleAvatar(
                  backgroundColor: Color(0xFFE3F2FD),
                  child: Icon(Icons.person, color: blue),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    customerName,
                    style: const TextStyle(
                      fontSize: 19,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                Chip(
                  label: Text(
                    status,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                    ),
                  ),
                  backgroundColor: statusColor(status),
                ),
              ],
            ),
            const Divider(height: 25),
            Text("Mobile: $mobile"),
            Text("Company: $company"),
            Text("Plan: $planName"),
            Text("Sum Insured: ${proposal["sumInsured"] ?? ""}"),
            Text("Premium: ${proposal["premium"] ?? ""}"),
            if (followUpDate.isNotEmpty) ...[
              const SizedBox(height: 12),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: Colors.amber.shade100,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.calendar_month,
                      color: Colors.orange,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      "Next Follow-up: $followUpDate",
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: mobile == "Mobile not available"
                        ? null
                        : () => makeCall(mobile),
                    icon: const Icon(Icons.call),
                    label: const Text("Call"),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green,
                      foregroundColor: Colors.white,
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            "Demo SMS reminder sent to $customerName",
                          ),
                        ),
                      );
                    },
                    icon: const Icon(Icons.sms),
                    label: const Text("SMS"),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: proposalId.isEmpty
                    ? null
                    : () => scheduleFollowUp(context, proposalId),
                icon: const Icon(Icons.calendar_month),
                label: const Text("Set Follow-up Date"),
              ),
            ),
            const SizedBox(height: 8),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: proposalId.isEmpty
                    ? null
                    : () => updateStatus(proposalId, "Contacted"),
                icon: const Icon(Icons.check_circle),
                label: const Text("Mark as Contacted"),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final agentId = FirebaseAuth.instance.currentUser?.uid;

    return Scaffold(
      backgroundColor: const Color(0xFFF3F8FF),
      appBar: AppBar(
        title: const Text("Agent Dashboard"),
        centerTitle: true,
        backgroundColor: blue,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            onPressed: () => logout(context),
            icon: const Icon(Icons.logout),
          ),
        ],
      ),
      body: agentId == null
          ? const Center(child: Text("Agent login not found"))
          : StreamBuilder<DatabaseEvent>(
        stream: FirebaseDatabase.instance
            .ref("proposals")
            .orderByChild("assignedAgentId")
            .equalTo(agentId)
            .onValue,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return const Center(
              child: Text("Proposals could not be loaded"),
            );
          }

          if (!snapshot.hasData) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          final proposals = <Map<String, dynamic>>[];

          if (snapshot.data!.snapshot.exists) {
            for (final item in snapshot.data!.snapshot.children) {
              final rawData =
              Map<Object?, Object?>.from(item.value as Map);

              final proposal = <String, dynamic>{};

              rawData.forEach((key, value) {
                proposal[key.toString()] = value;
              });

              proposal["proposalId"] = item.key;
              proposals.add(proposal);
            }
          }

          final followUpCount = proposals.where((proposal) {
            return proposal["status"]
                .toString()
                .contains("Follow-up");
          }).length;

          final contactedCount = proposals.where((proposal) {
            return proposal["status"]?.toString() == "Contacted";
          }).length;

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [darkBlue, blue, Color(0xFF64B5F6)],
                  ),
                  borderRadius: BorderRadius.circular(22),
                ),
                child: const Column(
                  children: [
                    Icon(
                      Icons.support_agent,
                      color: Colors.white,
                      size: 42,
                    ),
                    SizedBox(height: 8),
                    Text(
                      "Your Customer Follow-ups",
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: 4),
                    Text(
                      "Manage assigned insurance proposals",
                      style: TextStyle(color: Colors.white70),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  statCard(
                    icon: Icons.assignment,
                    number: "${proposals.length}",
                    label: "Assigned",
                    color: blue,
                  ),
                  statCard(
                    icon: Icons.calendar_month,
                    number: "$followUpCount",
                    label: "Follow-ups",
                    color: Colors.orange,
                  ),
                  statCard(
                    icon: Icons.check_circle,
                    number: "$contactedCount",
                    label: "Contacted",
                    color: Colors.green,
                  ),
                ],
              ),
              const SizedBox(height: 22),
              const Text(
                "Assigned Customer Proposals",
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: darkBlue,
                ),
              ),
              const SizedBox(height: 12),
              if (proposals.isEmpty)
                Container(
                  padding: const EdgeInsets.all(28),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: const Column(
                    children: [
                      Icon(
                        Icons.assignment_outlined,
                        color: Colors.blueGrey,
                        size: 52,
                      ),
                      SizedBox(height: 12),
                      Text(
                        "0 proposals assigned",
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      SizedBox(height: 6),
                      Text(
                        "Once the admin assigns a proposal, it will appear here.",
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                )
              else
                ...proposals.map(
                      (proposal) => proposalCard(context, proposal),
                ),
            ],
          );
        },
      ),
    );
  }
}