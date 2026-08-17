import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:flutter/material.dart';

class MyProposalsScreen extends StatelessWidget {
  const MyProposalsScreen({super.key});

  Color statusColor(String status) {
    if (status == "Contacted") {
      return Colors.green;
    }

    if (status == "Assigned") {
      return Colors.blue;
    }

    return Colors.orange;
  }

  IconData statusIcon(String status) {
    if (status == "Contacted") {
      return Icons.check_circle;
    }

    if (status == "Assigned") {
      return Icons.support_agent;
    }

    return Icons.hourglass_top;
  }

  @override
  Widget build(BuildContext context) {
    final userId = FirebaseAuth.instance.currentUser?.uid;

    return Scaffold(
      appBar: AppBar(
        title: const Text("My Applications"),
        centerTitle: true,
      ),
      body: userId == null
          ? const Center(
        child: Text("Please login again"),
      )
          : StreamBuilder<DatabaseEvent>(
        stream: FirebaseDatabase.instance
            .ref("proposals")
            .orderByChild("userId")
            .equalTo(userId)
            .onValue,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return const Center(
              child: Text("Applications could not be loaded"),
            );
          }

          if (!snapshot.hasData) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          final dataSnapshot = snapshot.data!.snapshot;

          if (!dataSnapshot.exists) {
            return const Center(
              child: Padding(
                padding: EdgeInsets.all(25),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.description_outlined,
                      size: 75,
                      color: Colors.blue,
                    ),
                    SizedBox(height: 15),
                    Text(
                      "No application has been submitted yet",
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            );
          }

          final proposals = <Map<String, dynamic>>[];

          for (final item in dataSnapshot.children) {
            final rawData =
            Map<Object?, Object?>.from(item.value as Map);

            final proposal = <String, dynamic>{};

            rawData.forEach((key, value) {
              proposal[key.toString()] = value;
            });

            proposals.add(proposal);
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: proposals.length,
            itemBuilder: (context, index) {
              final proposal = proposals[index];

              final company =
                  proposal["company"]?.toString() ?? "Insurance Company";

              final planName =
                  proposal["planName"]?.toString() ?? "Plan";

              final sumInsured =
                  proposal["sumInsured"]?.toString() ?? "";

              final premium =
                  proposal["premium"]?.toString() ?? "";

              final status =
                  proposal["status"]?.toString() ?? "New";

              final agentName =
              proposal["assignedAgentName"]?.toString();

              final followUpDate =
                  proposal["nextFollowUp"]?.toString() ?? "";

              return Card(
                elevation: 5,
                margin: const EdgeInsets.only(bottom: 16),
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
                            child: Icon(
                              Icons.health_and_safety,
                              color: Colors.blue,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              company,
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          Icon(
                            statusIcon(status),
                            color: statusColor(status),
                          ),
                        ],
                      ),

                      const Divider(height: 24),

                      Text(
                        planName,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),

                      const SizedBox(height: 8),

                      Text("Sum Insured: $sumInsured"),
                      Text("Premium: $premium"),

                      const SizedBox(height: 14),

                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: statusColor(status).withOpacity(0.12),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          "Status: $status",
                          style: TextStyle(
                            color: statusColor(status),
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),

                      if (followUpDate.isNotEmpty) ...[
                        const SizedBox(height: 12),
                        Row(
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
                      ],

                      if (agentName != null && agentName.isNotEmpty) ...[
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            const Icon(
                              Icons.support_agent,
                              color: Colors.blue,
                            ),
                            const SizedBox(width: 8),
                            Text("Agent: $agentName"),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}