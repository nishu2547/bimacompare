import 'package:flutter/material.dart';

import '../data/insurance_data.dart';
import 'proposal_screen.dart';

class RecommendedPlansScreen extends StatefulWidget {
  final String selectedCoverage;
  final String selectedMember;
  final int age;
  final String name;

  const RecommendedPlansScreen({
    super.key,
    required this.selectedCoverage,
    required this.selectedMember,
    required this.age,
    required this.name,
  });

  @override
  State<RecommendedPlansScreen> createState() =>
      _RecommendedPlansScreenState();
}

class _RecommendedPlansScreenState extends State<RecommendedPlansScreen>
    with SingleTickerProviderStateMixin {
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

  String logoPath(String company) {
    final name = company.toLowerCase();

    if (name.contains("reliance")) return "lib/logos/Reliance.jpeg";
    if (name.contains("manipal")) return "lib/logos/Manipal.jpeg";
    if (name.contains("star")) return "lib/logos/Star.jpeg";
    if (name.contains("hdfc")) return "lib/logos/HDFC.jpeg";
    if (name.contains("care")) return "lib/logos/Care.jpeg";
    if (name.contains("niva")) return "lib/logos/NivaBupa.jpeg";
    if (name.contains("icici")) return "lib/logos/ICICI.jpeg";
    if (name.contains("aditya")) return "lib/logos/AdityaBirla.jpeg";
    if (name.contains("tata")) return "lib/logos/TataAIG.jpeg";
    if (name.contains("bajaj")) return "lib/logos/Bajaj.jpeg";

    return "lib/logos/Bajaj.jpeg";
  }

  Widget companyLogo(
      String company, {
        double size = 44,
      }) {
    return ClipOval(
      child: Image.asset(
        logoPath(company),
        width: size,
        height: size,
        fit: BoxFit.contain,
        errorBuilder: (context, error, stackTrace) {
          return Icon(
            Icons.health_and_safety,
            color: const Color(0xFF1976D2),
            size: size * 0.7,
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final filteredPlans = insurancePlans.where((plan) {
      return plan.sumInsured == widget.selectedCoverage;
    }).toList();

    final bestPlan = filteredPlans.isNotEmpty ? filteredPlans.first : null;

    return Scaffold(
      backgroundColor: const Color(0xFFF3F8FF),
      appBar: AppBar(
        title: const Text("Recommended Plans"),
        centerTitle: true,
        backgroundColor: const Color(0xFF1976D2),
        foregroundColor: Colors.white,
      ),
      body: Column(
        children: [
          Container(
            width: double.infinity,
            margin: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [
                  Color(0xFF0D47A1),
                  Color(0xFF42A5F5),
                ],
              ),
              borderRadius: BorderRadius.circular(24),
              boxShadow: [
                BoxShadow(
                  color: Colors.blue.shade200,
                  blurRadius: 12,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: Row(
              children: [
                AnimatedBuilder(
                  animation: animationController,
                  builder: (context, child) {
                    return Transform(
                      alignment: Alignment.center,
                      transform: Matrix4.identity()
                        ..setEntry(3, 2, 0.001)
                        ..rotateY(
                          (animationController.value - 0.5) * 0.5,
                        )
                        ..translate(
                          0.0,
                          animationController.value * 7,
                        ),
                      child: child,
                    );
                  },
                  child: CircleAvatar(
                    radius: 34,
                    backgroundColor: Colors.white,
                    child: bestPlan == null
                        ? const Icon(
                      Icons.auto_awesome,
                      size: 38,
                      color: Color(0xFFFFA000),
                    )
                        : companyLogo(
                      bestPlan.company,
                      size: 52,
                    ),
                  ),
                ),

                const SizedBox(width: 14),

                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "Best plans for ${widget.name}",
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 19,
                          fontWeight: FontWeight.bold,
                        ),
                      ),

                      const SizedBox(height: 5),

                      Text(
                        "${widget.selectedMember} | Age ${widget.age}",
                        style: const TextStyle(
                          color: Colors.white70,
                        ),
                      ),

                      const SizedBox(height: 4),

                      Text(
                        "Coverage: ${widget.selectedCoverage}",
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w600,
                        ),
                      ),

                      if (bestPlan != null) ...[
                        const SizedBox(height: 5),
                        Text(
                          "Top pick: ${bestPlan.company}",
                          style: const TextStyle(
                            color: Color(0xFFFFD54F),
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),

          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: 18,
              vertical: 8,
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.recommend,
                  color: Color(0xFF1976D2),
                ),
                const SizedBox(width: 8),
                Text(
                  "${filteredPlans.length} plans matched for you",
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF0D47A1),
                  ),
                ),
              ],
            ),
          ),

          Expanded(
            child: filteredPlans.isEmpty
                ? const Center(
              child: Text(
                "No plans available for selected coverage",
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            )
                : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: filteredPlans.length,
              itemBuilder: (context, index) {
                final plan = filteredPlans[index];
                final isBestPlan = index == 0;

                return TweenAnimationBuilder<double>(
                  tween: Tween(begin: 0.92, end: 1.0),
                  duration: Duration(
                    milliseconds: 450 + (index * 120),
                  ),
                  curve: Curves.easeOutBack,
                  builder: (context, value, child) {
                    return Transform.scale(
                      scale: value,
                      child: Opacity(
                        opacity: value > 0.95 ? 1 : value,
                        child: child,
                      ),
                    );
                  },
                  child: Card(
                    elevation: isBestPlan ? 9 : 6,
                    shadowColor: isBestPlan
                        ? Colors.amber.shade200
                        : Colors.blue.shade100,
                    margin: const EdgeInsets.only(bottom: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(22),
                      side: isBestPlan
                          ? BorderSide(
                        color: Colors.amber.shade400,
                        width: 2,
                      )
                          : BorderSide.none,
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(4),
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: const Color(0xFFE3F2FD),
                                  border: Border.all(
                                    color: Colors.blue.shade100,
                                  ),
                                ),
                                child: CircleAvatar(
                                  radius: 25,
                                  backgroundColor: Colors.white,
                                  child: companyLogo(
                                    plan.company,
                                    size: 44,
                                  ),
                                ),
                              ),

                              const SizedBox(width: 12),

                              Expanded(
                                child: Text(
                                  plan.company,
                                  style: const TextStyle(
                                    fontSize: 19,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),

                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 9,
                                  vertical: 6,
                                ),
                                decoration: BoxDecoration(
                                  color: isBestPlan
                                      ? Colors.amber.shade100
                                      : Colors.green.shade100,
                                  borderRadius: BorderRadius.circular(18),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      isBestPlan
                                          ? Icons.workspace_premium
                                          : Icons.recommend,
                                      color: isBestPlan
                                          ? Colors.deepOrange
                                          : Colors.green,
                                      size: 17,
                                    ),
                                    const SizedBox(width: 3),
                                    Text(
                                      isBestPlan
                                          ? "Best Plan"
                                          : "Recommended",
                                      style: TextStyle(
                                        fontWeight: FontWeight.bold,
                                        color: isBestPlan
                                            ? Colors.deepOrange
                                            : Colors.green.shade800,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),

                          const SizedBox(height: 15),

                          Text(
                            plan.planName,
                            style: const TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.w600,
                            ),
                          ),

                          const SizedBox(height: 12),

                          Row(
                            children: [
                              Expanded(
                                child: Container(
                                  padding: const EdgeInsets.all(11),
                                  decoration: BoxDecoration(
                                    color: Colors.orange.shade50,
                                    borderRadius:
                                    BorderRadius.circular(14),
                                  ),
                                  child: Column(
                                    crossAxisAlignment:
                                    CrossAxisAlignment.start,
                                    children: [
                                      const Text(
                                        "Coverage",
                                        style: TextStyle(
                                          color: Colors.grey,
                                          fontSize: 12,
                                        ),
                                      ),
                                      const SizedBox(height: 3),
                                      Text(
                                        plan.sumInsured,
                                        style: const TextStyle(
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),

                              const SizedBox(width: 10),

                              Expanded(
                                child: Container(
                                  padding: const EdgeInsets.all(11),
                                  decoration: BoxDecoration(
                                    color: Colors.green.shade50,
                                    borderRadius:
                                    BorderRadius.circular(14),
                                  ),
                                  child: Column(
                                    crossAxisAlignment:
                                    CrossAxisAlignment.start,
                                    children: [
                                      const Text(
                                        "Premium",
                                        style: TextStyle(
                                          color: Colors.grey,
                                          fontSize: 12,
                                        ),
                                      ),
                                      const SizedBox(height: 3),
                                      Text(
                                        plan.premium,
                                        style: const TextStyle(
                                          fontWeight: FontWeight.bold,
                                          color: Colors.green,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),

                          const SizedBox(height: 12),

                          Text(
                            plan.coverage,
                            style: TextStyle(
                              color: Colors.grey.shade700,
                            ),
                          ),

                          const SizedBox(height: 16),

                          SizedBox(
                            width: double.infinity,
                            height: 48,
                            child: ElevatedButton.icon(
                              onPressed: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => ProposalScreen(
                                      plan: plan,
                                    ),
                                  ),
                                );
                              },
                              icon: const Icon(Icons.check_circle),
                              label: const Text("Select This Plan"),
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
      ),
    );
  }
}