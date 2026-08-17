import 'package:flutter/material.dart';

import '../app_language.dart';
import '../data/insurance_data.dart';
import 'basic_details_screen.dart';
import 'my_proposals_screen.dart';
import 'plan_details_screen.dart';
import 'profile_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String searchText = "";

  static const green = Color(0xFF123D32);
  static const coral = Color(0xFFE67862);
  static const cream = Color(0xFFFCFAF5);

  String logoAsset(String company) {
    final name = company.toLowerCase();

    if (name.contains("reliance")) return "lib/logos/Reliance.jpeg";
    if (name.contains("manipal")) return "lib/logos/Manipal.jpeg";
    if (name.contains("star")) return "lib/logos/Star.jpeg";
    if (name.contains("hdfc")) return "lib/logos/HDFC.jpeg";
    if (name.contains("care")) return "lib/logos/Care.jpeg";
    if (name.contains("niva")) return "lib/logos/Niva.jpeg";
    if (name.contains("icici")) return "lib/logos/ICICI Lombard.jpeg";
    if (name.contains("aditya")) return "lib/logos/Aditya Birla.jpeg";
    if (name.contains("bajaj")) return "lib/logos/Bajaj.jpeg";
    if (name.contains("tata")) return "lib/logos/TataAIG.jpeg";

    return "";
  }

  @override
  Widget build(BuildContext context) {
    final filteredPlans = insurancePlans.where((plan) {
      return plan.company.toLowerCase().contains(searchText.toLowerCase()) ||
          plan.planName.toLowerCase().contains(searchText.toLowerCase());
    }).toList();

    return ValueListenableBuilder<String>(
      valueListenable: AppLanguage.selectedCode,
      builder: (context, languageCode, child) {
        return Scaffold(
          backgroundColor: cream,
          appBar: AppBar(
            backgroundColor: cream,
            elevation: 0,
            surfaceTintColor: cream,
            centerTitle: true,
            title: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 34,
                  height: 34,
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [
                        Color(0xFF123D32),
                        Color(0xFF2D725B),
                      ],
                    ),
                    borderRadius: BorderRadius.circular(11),
                  ),
                  child: const Icon(
                    Icons.health_and_safety_rounded,
                    color: Colors.white,
                    size: 20,
                  ),
                ),
                const SizedBox(width: 8),
                const Text(
                  "Bima",
                  style: TextStyle(
                    color: green,
                    fontWeight: FontWeight.bold,
                    fontSize: 21,
                  ),
                ),
                const Text(
                  "Compare",
                  style: TextStyle(
                    color: coral,
                    fontWeight: FontWeight.bold,
                    fontSize: 21,
                  ),
                ),
              ],
            ),
            actions: [
              PopupMenuButton<String>(
                icon: const Icon(Icons.language, color: green),
                tooltip: AppLanguage.text("language"),
                onSelected: (value) {
                  AppLanguage.selectedCode.value = value;
                },
                itemBuilder: (context) {
                  return AppLanguage.languageNames.entries.map((language) {
                    return CheckedPopupMenuItem<String>(
                      value: language.key,
                      checked: languageCode == language.key,
                      child: Text(language.value),
                    );
                  }).toList();
                },
              ),
              IconButton(
                tooltip: AppLanguage.text("my_proposals"),
                icon: const Icon(Icons.description_outlined, color: green),
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const MyProposalsScreen(),
                    ),
                  );
                },
              ),
              IconButton(
                tooltip: AppLanguage.text("profile"),
                icon: const Icon(Icons.account_circle_outlined, color: green),
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const ProfileScreen(),
                    ),
                  );
                },
              ),
            ],
          ),
          body: Padding(
            padding: const EdgeInsets.fromLTRB(20, 10, 20, 0),
            child: Column(
              children: [
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: const Color(0xFFE9F0EB),
                    borderRadius: BorderRadius.circular(24),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              AppLanguage.text("health_simple"),
                              style: const TextStyle(
                                color: green,
                                fontSize: 11,
                                letterSpacing: 1.1,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 10),
                            Text(
                              AppLanguage.text("protect_family"),
                              style: const TextStyle(
                                color: green,
                                fontSize: 20,
                                height: 1.05,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Text(
                              AppLanguage.text("fair_price"),
                              style: const TextStyle(
                                color: coral,
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 12),
                            Text(
                              AppLanguage.text("compare_description"),
                              style: const TextStyle(
                                color: Color(0xFF50645C),
                              ),
                            ),
                            const SizedBox(height: 18),
                            ElevatedButton.icon(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: coral,
                                foregroundColor: Colors.white,
                                elevation: 0,
                              ),
                              onPressed: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) =>
                                    const BasicDetailsScreen(),
                                  ),
                                );
                              },
                              icon: const Icon(Icons.auto_awesome),
                              label: Text(
                                AppLanguage.text("find_plan"),
                              ),
                            ),
                          ],
                        ),
                      ),
                      Container(
                        width: 68,
                        height: 104,
                        decoration: BoxDecoration(
                          color: green,
                          borderRadius: BorderRadius.circular(22),
                        ),
                        child: const Icon(
                          Icons.health_and_safety,
                          color: Colors.white,
                          size: 42,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  onChanged: (value) {
                    setState(() => searchText = value);
                  },
                  decoration: InputDecoration(
                    hintText: AppLanguage.text("search_plan"),
                    prefixIcon: const Icon(Icons.search, color: green),
                    filled: true,
                    fillColor: Colors.white,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: const BorderSide(
                        color: Color(0xFFD9E1DB),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    AppLanguage.text("featured_plans"),
                    style: const TextStyle(
                      fontSize: 21,
                      color: green,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                Expanded(
                  child: ListView.builder(
                    itemCount: filteredPlans.length,
                    itemBuilder: (context, index) {
                      final plan = filteredPlans[index];

                      return Card(
                        color: Colors.white,
                        elevation: 0,
                        margin: const EdgeInsets.only(bottom: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(18),
                          side: const BorderSide(
                            color: Color(0xFFD9E1DB),
                          ),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(15),
                          child: Column(
                            children: [
                              Row(
                                children: [
                                  CircleAvatar(
                                    radius: 24,
                                    backgroundColor:
                                    const Color(0xFFE9F0EB),
                                    child: ClipRRect(
                                      borderRadius: BorderRadius.circular(24),
                                      child: Image.asset(
                                        logoAsset(plan.company),
                                        width: 40,
                                        height: 40,
                                        fit: BoxFit.contain,
                                        errorBuilder: (_, __, ___) {
                                          return const Icon(
                                            Icons.shield,
                                            color: green,
                                          );
                                        },
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 11),
                                  Expanded(
                                    child: Text(
                                      plan.company,
                                      style: const TextStyle(
                                        color: green,
                                        fontSize: 17,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                  const Icon(
                                    Icons.arrow_outward,
                                    color: coral,
                                  ),
                                ],
                              ),
                              const SizedBox(height: 12),
                              Align(
                                alignment: Alignment.centerLeft,
                                child: Text(
                                  plan.planName,
                                  style: const TextStyle(fontSize: 16),
                                ),
                              ),
                              const SizedBox(height: 10),
                              Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      "${AppLanguage.text("cover")}\n${plan.sumInsured}",
                                      style: const TextStyle(color: green),
                                    ),
                                  ),
                                  Expanded(
                                    child: Text(
                                      "${AppLanguage.text("premium")}\n${plan.premium}",
                                      style: const TextStyle(
                                        color: coral,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                  OutlinedButton(
                                    style: OutlinedButton.styleFrom(
                                      foregroundColor: green,
                                      side: const BorderSide(color: green),
                                    ),
                                    onPressed: () {
                                      Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                          builder: (_) => PlanDetailsScreen(
                                            plan: plan,
                                          ),
                                        ),
                                      );
                                    },
                                    child: Text(
                                      AppLanguage.text("view"),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}