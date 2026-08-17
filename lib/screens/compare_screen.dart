import 'package:flutter/material.dart';

import '../data/insurance_data.dart';
import '../models/insurance_plan.dart';

class CompareScreen extends StatefulWidget {
  const CompareScreen({super.key});

  @override
  State<CompareScreen> createState() => _CompareScreenState();
}

class _CompareScreenState extends State<CompareScreen>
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

  String logoAsset(String company) {
    final name = company.toLowerCase();

    if (name.contains("reliance")) return "lib/logos/Reliance.jpeg";
    if (name.contains("manipal")) return "lib/logos/Manipal.jpeg";
    if (name.contains("star")) return "lib/logos/Star.jpeg";
    if (name.contains("hdfc")) return "lib/logos/HDFC.jpeg";
    if (name.contains("care")) return "lib/logos/Care.jpeg";
    if (name.contains("niva")) return "lib/logos/Niva.jpeg";
    if (name.contains("icici")) return "lib/logos/ICICI.jpeg";
    if (name.contains("aditya")) return "lib/logos/Aditya.jpeg";
    if (name.contains("tata")) return "lib/logos/TataAIG.jpeg";
    if (name.contains("bajaj")) return "lib/logos/Bajaj.jpeg";

    return "";
  }

  DataRow comparisonRow(
      String feature,
      String Function(InsurancePlan plan) value,
      ) {
    return DataRow(
      cells: [
        DataCell(
          SizedBox(
            width: 135,
            child: Text(
              feature,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                color: Color(0xFF0D47A1),
              ),
            ),
          ),
        ),
        ...insurancePlans.map(
              (plan) => DataCell(
            SizedBox(
              width: 145,
              child: Text(
                value(plan),
                style: const TextStyle(fontSize: 13),
              ),
            ),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF3F8FF),
      appBar: AppBar(
        title: const Text(
          "Compare Plans",
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        backgroundColor: const Color(0xFF1976D2),
        foregroundColor: Colors.white,
      ),
      body: Column(
        children: [
          Container(
            width: double.infinity,
            margin: const EdgeInsets.all(16),
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [
                  Color(0xFF0D47A1),
                  Color(0xFF1976D2),
                  Color(0xFF64B5F6),
                ],
              ),
              borderRadius: BorderRadius.circular(24),
              boxShadow: [
                BoxShadow(
                  color: Colors.blueAccent,
                  blurRadius: 14,
                  offset: Offset(0, 7),
                ),
              ],
            ),
            child: Column(
              children: [
                AnimatedBuilder(
                  animation: animationController,
                  builder: (context, child) {
                    return Transform.translate(
                      offset: Offset(
                        (animationController.value - 0.5) * 14,
                        0,
                      ),
                      child: child,
                    );
                  },
                  child: const Icon(
                    Icons.compare_arrows,
                    color: Colors.white,
                    size: 50,
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  "Compare Health Insurance Plans",
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 21,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 5),
                const Text(
                  "Swipe left and right to compare all companies",
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.white70),
                ),
              ],
            ),
          ),
          Container(
            margin: const EdgeInsets.only(
              left: 16,
              right: 16,
              bottom: 10,
            ),
            padding: const EdgeInsets.symmetric(
              horizontal: 12,
              vertical: 9,
            ),
            decoration: BoxDecoration(
              color: Colors.amber.shade50,
              borderRadius: BorderRadius.circular(14),
            ),
            child: const Row(
              children: [
                Icon(Icons.swipe, color: Colors.orange),
                SizedBox(width: 8),
                Expanded(
                  child: Text(
                    "Tip: Swipe left or right to view all plans",
                    style: TextStyle(fontSize: 13),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.only(
                left: 12,
                right: 12,
                bottom: 20,
              ),
              scrollDirection: Axis.horizontal,
              child: Card(
                elevation: 6,
                shadowColor: Colors.blue.shade100,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
                child: SingleChildScrollView(
                  child: DataTable(
                    headingRowHeight: 105,
                    headingRowColor: WidgetStateProperty.all(
                      const Color(0xFFE3F2FD),
                    ),
                    columnSpacing: 16,
                    columns: [
                      const DataColumn(
                        label: SizedBox(
                          width: 135,
                          child: Text(
                            "Feature",
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF0D47A1),
                            ),
                          ),
                        ),
                      ),
                      ...insurancePlans.map(
                            (plan) => DataColumn(
                          label: SizedBox(
                            width: 145,
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                CircleAvatar(
                                  radius: 20,
                                  backgroundColor: Colors.white,
                                  child: ClipOval(
                                    child: Image.asset(
                                      logoAsset(plan.company),
                                      width: 32,
                                      height: 32,
                                      fit: BoxFit.contain,
                                      errorBuilder:
                                          (context, error, stackTrace) {
                                        return const Icon(
                                          Icons.health_and_safety,
                                          color: Color(0xFF1976D2),
                                        );
                                      },
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 5),
                                Text(
                                  plan.company,
                                  maxLines: 2,
                                  textAlign: TextAlign.center,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold,
                                    color: Color(0xFF0D47A1),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                    rows: [
                      comparisonRow("Plan Name", (plan) => plan.planName),
                      comparisonRow("Premium", (plan) => plan.premium),
                      comparisonRow(
                        "Sum Insured",
                            (plan) => plan.sumInsured,
                      ),
                      comparisonRow("Room Rent", (plan) => plan.roomRent),
                      comparisonRow(
                        "Waiting Period",
                            (plan) => plan.waitingPeriod,
                      ),
                      comparisonRow(
                        "Cashless Hospitals",
                            (plan) => plan.cashlessHospitals,
                      ),
                      comparisonRow("Coverage", (plan) => plan.coverage),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}