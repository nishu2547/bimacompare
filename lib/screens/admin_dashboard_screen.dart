import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:flutter/material.dart';

import 'login_screen.dart';

class AdminDashboardScreen extends StatelessWidget {
  const AdminDashboardScreen({super.key});

  static const blue = Color(0xFF1976D2);
  static const darkBlue = Color(0xFF0D47A1);

  Future<void> assignAgent(
      String proposalId,
      String agentId,
      String agentName,
      ) async {
    await FirebaseDatabase.instance.ref("proposals/$proposalId").update({
      "assignedAgentId": agentId,
      "assignedAgentName": agentName,
      "status": "Assigned",
    });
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

  void showAgentsDialog(
      BuildContext context,
      List<Map<String, String>> agents,
      ) {
    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text("Registered Agents"),
          content: SizedBox(
            width: double.maxFinite,
            child: agents.isEmpty
                ? const Text("No agent account is currently available.")
                : ListView.separated(
              shrinkWrap: true,
              itemCount: agents.length,
              separatorBuilder: (_, __) => const Divider(),
              itemBuilder: (context, index) {
                final agent = agents[index];

                return ListTile(
                  leading: const CircleAvatar(
                    backgroundColor: Color(0xFFE3F2FD),
                    child: Icon(Icons.support_agent, color: blue),
                  ),
                  title: Text(agent["name"] ?? "Agent"),
                  subtitle: Text(
                    agent["email"] ?? "Agent account",
                  ),
                  trailing: const Icon(
                    Icons.verified,
                    color: Colors.green,
                  ),
                );
              },
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text("Close"),
            ),
          ],
        );
      },
    );
  }

  void showAssignDialog(
      BuildContext parentContext,
      String proposalId,
      List<Map<String, String>> agents,
      ) {
    String? selectedAgentId;

    showDialog(
      context: parentContext,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: const Text("Assign Agent"),
              content: DropdownButtonFormField<String>(
                value: selectedAgentId,
                isExpanded: true,
                hint: const Text("Select Agent"),
                items: agents.map((agent) {
                  return DropdownMenuItem(
                    value: agent["id"],
                    child: Text(agent["name"] ?? "Agent"),
                  );
                }).toList(),
                onChanged: (value) {
                  setDialogState(() {
                    selectedAgentId = value;
                  });
                },
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(dialogContext),
                  child: const Text("Cancel"),
                ),
                ElevatedButton(
                  onPressed: selectedAgentId == null
                      ? null
                      : () async {
                    final agent = agents.firstWhere(
                          (item) => item["id"] == selectedAgentId,
                    );

                    await assignAgent(
                      proposalId,
                      agent["id"]!,
                      agent["name"] ?? "Agent",
                    );

                    if (!dialogContext.mounted) return;

                    Navigator.pop(dialogContext);

                    ScaffoldMessenger.of(parentContext).showSnackBar(
                      SnackBar(
                        content: Text(
                          "Proposal assigned to ${agent["name"]}",
                        ),
                      ),
                    );
                  },
                  child: const Text("Assign"),
                ),
              ],
            );
          },
        );
      },
    );
  }

  Widget dashboardCard({
    required IconData icon,
    required String number,
    required String label,
    required VoidCallback? onTap,
  }) {
    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 5),
          child: Column(
            children: [
              Icon(icon, color: Colors.white),
              const SizedBox(height: 4),
              Text(
                number,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 23,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                label,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: Colors.white70,
                  fontSize: 12,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final usersRef = FirebaseDatabase.instance.ref("users");
    final proposalsRef = FirebaseDatabase.instance.ref("proposals");

    return Scaffold(
      backgroundColor: const Color(0xFFF3F8FF),
      appBar: AppBar(
        title: const Text("Admin Dashboard"),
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
      body: StreamBuilder<DatabaseEvent>(
        stream: usersRef.onValue,
        builder: (context, userSnapshot) {
          if (!userSnapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final agents = <Map<String, String>>[];
          final usersRaw = userSnapshot.data!.snapshot.value;

          if (usersRaw != null) {
            final users = Map<dynamic, dynamic>.from(usersRaw as Map);

            for (final entry in users.entries) {
              final user = Map<dynamic, dynamic>.from(entry.value as Map);

              if (user["role"]?.toString() == "agent") {
                agents.add({
                  "id": entry.key.toString(),
                  "name": user["name"]?.toString() ?? "Agent",
                  "email": user["email"]?.toString() ?? "Agent account",
                });
              }
            }
          }

          return StreamBuilder<DatabaseEvent>(
            stream: proposalsRef.onValue,
            builder: (context, proposalSnapshot) {
              if (!proposalSnapshot.hasData) {
                return const Center(child: CircularProgressIndicator());
              }

              final proposals = <Map<String, dynamic>>[];
              final proposalRaw = proposalSnapshot.data!.snapshot.value;

              if (proposalRaw != null) {
                final raw = Map<dynamic, dynamic>.from(proposalRaw as Map);

                for (final entry in raw.entries) {
                  final proposal =
                  Map<dynamic, dynamic>.from(entry.value as Map);

                  proposals.add({
                    "id": entry.key.toString(),
                    "customerName":
                    proposal["customerName"]?.toString() ?? "Customer",
                    "planName":
                    proposal["planName"]?.toString() ?? "Plan",
                    "status": proposal["status"]?.toString() ?? "New",
                    "agent":
                    proposal["assignedAgentName"]?.toString() ??
                        "Not Assigned",
                    "agentId":
                    proposal["assignedAgentId"]?.toString() ?? "",
                  });
                }
              }

              final assignedCount = proposals.where((proposal) {
                return proposal["agentId"]?.toString().isNotEmpty ?? false;
              }).length;

              final unassignedCount = proposals.length - assignedCount;

              return Column(
                children: [
                  Container(
                    width: double.infinity,
                    margin: const EdgeInsets.all(16),
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [
                          darkBlue,
                          blue,
                          Color(0xFF42A5F5),
                        ],
                      ),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Column(
                      children: [
                        Row(
                          children: [
                            dashboardCard(
                              icon: Icons.support_agent,
                              number: "${agents.length}",
                              label: "Agents\nTap to view",
                              onTap: () => showAgentsDialog(context, agents),
                            ),
                            dashboardCard(
                              icon: Icons.assignment,
                              number: "${proposals.length}",
                              label: "Total\nProposals",
                              onTap: null,
                            ),
                            dashboardCard(
                              icon: Icons.pending_actions,
                              number: "$unassignedCount",
                              label: "Not\nAssigned",
                              onTap: null,
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Text(
                          "$assignedCount proposal(s) assigned successfully",
                          style: const TextStyle(color: Colors.white70),
                        ),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Row(
                      children: [
                        const Expanded(
                          child: Text(
                            "Assign Customer Proposals",
                            style: TextStyle(
                              fontSize: 19,
                              fontWeight: FontWeight.bold,
                              color: darkBlue,
                            ),
                          ),
                        ),
                        if (agents.isNotEmpty)
                          TextButton.icon(
                            onPressed: () => showAgentsDialog(context, agents),
                            icon: const Icon(Icons.groups),
                            label: const Text("View Agents"),
                          ),
                      ],
                    ),
                  ),
                  if (agents.isEmpty)
                    Container(
                      width: double.infinity,
                      margin: const EdgeInsets.all(16),
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: Colors.orange.shade50,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: const Text(
                        "First set a user's role to 'agent' in Firebase. Then the proposal can be assigned.",
                      ),
                    ),
                  Expanded(
                    child: proposals.isEmpty
                        ? const Center(
                      child: Text(
                        "No proposals have been submitted yet.",
                        style: TextStyle(fontSize: 17),
                      ),
                    )
                        : ListView.builder(
                      itemCount: proposals.length,
                      itemBuilder: (context, index) {
                        final proposal = proposals[index];
                        final isAssigned =
                            proposal["agentId"].toString().isNotEmpty;

                        return Card(
                          elevation: 2,
                          margin: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 7,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: InkWell(
                            borderRadius: BorderRadius.circular(16),
                            onTap: agents.isEmpty
                                ? null
                                : () => showAssignDialog(
                              context,
                              proposal["id"]!,
                              agents,
                            ),
                            child: Padding(
                              padding: const EdgeInsets.all(14),
                              child: Row(
                                children: [
                                  const CircleAvatar(
                                    backgroundColor: Color(0xFFE3F2FD),
                                    child: Icon(
                                      Icons.person,
                                      color: blue,
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                      CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          proposal["customerName"]!,
                                          style: const TextStyle(
                                            fontSize: 17,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                        const SizedBox(height: 4),
                                        Text(proposal["planName"]!),
                                        Text(
                                          "Agent: ${proposal["agent"]}",
                                        ),
                                        Text(
                                          "Status: ${proposal["status"]}",
                                        ),
                                      ],
                                    ),
                                  ),
                                  ElevatedButton.icon(
                                    onPressed: agents.isEmpty
                                        ? null
                                        : () => showAssignDialog(
                                      context,
                                      proposal["id"]!,
                                      agents,
                                    ),
                                    icon: Icon(
                                      isAssigned
                                          ? Icons.swap_horiz
                                          : Icons.person_add,
                                      size: 18,
                                    ),
                                    label: Text(
                                      isAssigned
                                          ? "Reassign"
                                          : "Assign",
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ],
              );
            },
          );
        },
      ),
    );
  }
}