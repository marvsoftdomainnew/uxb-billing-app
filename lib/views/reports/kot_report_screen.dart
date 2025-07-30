import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../constants/app_colors.dart';

class KOTReportScreen extends StatefulWidget {
  const KOTReportScreen({super.key});

  @override
  State<KOTReportScreen> createState() => _KOTReportScreenState();
}

class _KOTReportScreenState extends State<KOTReportScreen> {
  DateTime startDate = DateTime.now();
  DateTime endDate = DateTime.now();

  final List<Map<String, dynamic>> kotData = [
    {
      "orderId": "#KOT1023",
      "table": "T1",
      "items": "Paneer Tikka, Naan",
      "time": "12:34 PM",
      "status": "Printed",
    },
    {
      "orderId": "#KOT1024",
      "table": "T2",
      "items": "Fried Rice, Manchurian",
      "time": "1:15 PM",
      "status": "Pending",
    },
    {
      "orderId": "#KOT1025",
      "table": "T3",
      "items": "Dal Makhani, Roti",
      "time": "2:05 PM",
      "status": "Printed",
    },
  ];

  String _formatDate(DateTime date) => DateFormat("dd/MM/yyyy").format(date);

  Future<void> _selectDate(bool isStart) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: isStart ? startDate : endDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );

    if (picked != null) {
      setState(() {
        if (isStart) {
          startDate = picked;
        } else {
          endDate = picked;
        }
      });
    }
  }

  Color getStatusColor(String status) {
    switch (status) {
      case "Printed":
        return Colors.green;
      case "Pending":
        return Colors.orange;
      default:
        return Colors.grey;
    }
  }

  @override
  Widget build(BuildContext context) {
    final dateTextStyle = const TextStyle(fontSize: 16, fontWeight: FontWeight.w500);

    return Scaffold(
      appBar: AppBar(
        title: const Text("KOT Report", style: TextStyle(color: AppColors.white,)),
        backgroundColor: AppColors.primary,
        iconTheme: const IconThemeData(color: Colors.white),
        actions: [
          IconButton(
            icon: const Icon(Icons.download, color: AppColors.white),
            onPressed: () {
              // Handle download
            },
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // Date Filters
            Row(
              children: [
                Expanded(
                  child: InkWell(
                    onTap: () => _selectDate(true),
                    child: InputDecorator(
                      decoration: InputDecoration(
                        // labelText: "Start Date",
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                        suffixIcon: const Icon(Icons.arrow_drop_down_outlined),
                      ),
                      child: Text(_formatDate(startDate), style: dateTextStyle),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: InkWell(
                    onTap: () => _selectDate(false),
                    child: InputDecorator(
                      decoration: InputDecoration(
                        // labelText: "End Date",
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                        suffixIcon: const Icon(Icons.arrow_drop_down_outlined),
                      ),
                      child: Text(_formatDate(endDate), style: dateTextStyle),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),

            // KOT Ticket List
            Expanded(
              child: ListView.separated(
                itemCount: kotData.length,
                separatorBuilder: (_, __) => const SizedBox(height: 10),
                itemBuilder: (context, index) {
                  final kot = kotData[index];
                  return Card(
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    elevation: 3,
                    child: ListTile(
                      contentPadding: const EdgeInsets.all(12),
                      title: Text(kot['orderId'], style: const TextStyle(fontWeight: FontWeight.bold)),
                      subtitle: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const SizedBox(height: 4),
                          Text("Table: ${kot['table']}"),
                          Text("Items: ${kot['items']}"),
                          Text("Time: ${kot['time']}"),
                        ],
                      ),
                      trailing: Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            kot['status'],
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: getStatusColor(kot['status']),
                            ),
                          ),
                          const Spacer(),
                          const Icon(Icons.arrow_forward_ios, size: 16),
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
  }
}
