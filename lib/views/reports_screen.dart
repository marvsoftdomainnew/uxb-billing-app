import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../roots/routes.dart';

class ReportsScreen extends StatelessWidget {
   ReportsScreen({super.key});

  final List<Map<String, String>> generalReports = [
    {"title": "1.2 Day Book Report", "route": AppRoutes.dayBookreport},
  ];

  final List<Map<String, String>> transactionReports = [
    {"title": "2.1 Sale Report", "route": AppRoutes.saleReports},
    {"title": "2.2 Staff Wise Sale Report", "route": "/staffSale"},
    {"title": "2.3 Sale Wise Profit And Loss Statement", "route": "/profitLoss"},
    {"title": "2.4 Purchase Report", "route": "/purchase"},
    {"title": "2.5 Money In Report", "route": "/moneyIn"},
    {"title": "2.6 Money Out Report", "route": "/moneyOut"},
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF9ECFF),
      appBar: AppBar(
        backgroundColor: Colors.deepPurple,
        title: const Text("Reports", style: TextStyle(color: Colors.white)),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Get.back(),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: ListView(
          children: [
            ...generalReports.map((report) => _buildReportCard(report)),
            const SizedBox(height: 16),
            const Text(
              "TRANSACTION REPORTS",
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: Color(0xFF9B2FB7),
                fontSize: 14,
              ),
            ),
            const SizedBox(height: 8),
            ...transactionReports.map((report) => _buildReportCard(report)),
          ],
        ),
      ),
    );
  }

  Widget _buildReportCard(Map<String, String> report) {
    return GestureDetector(
      onTap: () {
        Get.toNamed(report["route"]!);
      },
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 6),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 4,
              offset: const Offset(2, 2),
            ),
          ],
        ),
        child: Row(
          children: [
            const Icon(Icons.description, color: Color(0xFF5A00B2), size: 26),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                report["title"]!,
                style: const TextStyle(fontSize: 16),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
