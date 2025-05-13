import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class DayBookReportScreen extends StatefulWidget {
  const DayBookReportScreen({super.key});

  @override
  State<DayBookReportScreen> createState() => _DayBookReportScreenState();
}

class _DayBookReportScreenState extends State<DayBookReportScreen> {
  String? selectedRange;
  DateTime startDate = DateTime.now();
  DateTime endDate = DateTime.now();

  final List<String> ranges = const ["Today", "Yesterday", "Last Week"];

  final List<Map<String, dynamic>> data = [
    {"sr": 0, "particulars": "Sale", "amount": 0},
    {"sr": 1, "particulars": "MoneyIn", "amount": 0},
    {"sr": 2, "particulars": "MoneyIn | Cash", "amount": 0},
    {"sr": 3, "particulars": "MoneyIn | Cheque", "amount": 0},
    {"sr": 4, "particulars": "MoneyIn | Upi", "amount": 0},
    {"sr": 5, "particulars": "Purchase", "amount": 0},
    {"sr": 6, "particulars": "MoneyOut", "amount": 0},
    {"sr": 7, "particulars": "MoneyOut | Cash", "amount": 0},
    {"sr": 8, "particulars": "MoneyOut | Cheque", "amount": 0},
    {"sr": 9, "particulars": "MoneyOut | Upi", "amount": 0},
  ];

  Future<void> _pickDate({required bool isStart}) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: isStart ? startDate : endDate,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (picked != null) {
      setState(() {
        if (isStart) {
          startDate = picked;
        } else {
          endDate = picked;
        }
        if (startDate.isAfter(endDate)) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text("Start date cannot be after end date"),
            ),
          );
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final dateFormat = DateFormat("dd/MM/yyyy");

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.deepPurple,
        title: const Text(
          "Day Book Report",
          style: TextStyle(color: Colors.white),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding:
            const EdgeInsets.symmetric(horizontal: 12.0, vertical: 10),
            child: DropdownButtonFormField<String>(
              decoration: const InputDecoration(
                border: OutlineInputBorder(),
                labelText: "Select Date Range",
              ),
              value: selectedRange,
              items: ranges.map((range) {
                return DropdownMenuItem(
                  value: range,
                  child: Text(range),
                );
              }).toList(),
              onChanged: (value) {
                if (value == null) return;
                setState(() {
                  selectedRange = value;
                  if (value == "Today") {
                    startDate = endDate = DateTime.now();
                  } else if (value == "Yesterday") {
                    startDate = endDate =
                        DateTime.now().subtract(const Duration(days: 1));
                  } else if (value == "Last Week") {
                    endDate = DateTime.now();
                    startDate = endDate.subtract(const Duration(days: 7));
                  }
                });
              },
            ),
          ),
          const SizedBox(height: 10),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12.0),
            child: Row(
              children: [
                Expanded(
                  child: InkWell(
                    onTap: () => _pickDate(isStart: true),
                    child: InputDecorator(
                      decoration: const InputDecoration(
                        labelText: 'Start Date',
                        border: OutlineInputBorder(),
                      ),
                      child: Text(dateFormat.format(startDate)),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: InkWell(
                    onTap: () => _pickDate(isStart: false),
                    child: InputDecorator(
                      decoration: const InputDecoration(
                        labelText: 'End Date',
                        border: OutlineInputBorder(),
                      ),
                      child: Text(dateFormat.format(endDate)),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Center(
            child: Text(
              "Day Book Report\n${dateFormat.format(startDate)} to ${dateFormat.format(endDate)}",
              textAlign: TextAlign.center,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
          const SizedBox(height: 16),
          Container(
            color: Colors.grey.shade200,
            padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
            child: const Row(
              children: [
                Expanded(
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child:
                    Text("Sr No", style: TextStyle(fontWeight: FontWeight.bold)),
                  ),
                ),
                Expanded(
                  flex: 2,
                  child: Center(
                    child: Text("Particulars",
                        style: TextStyle(fontWeight: FontWeight.bold)),
                  ),
                ),
                Expanded(
                  child: Align(
                    alignment: Alignment.centerRight,
                    child:
                    Text("Amount", style: TextStyle(fontWeight: FontWeight.bold)),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: ListView.builder(
              itemCount: data.length,
              itemBuilder: (context, index) {
                final int sr = data[index]['sr'] as int;
                final String particulars = data[index]['particulars'] as String;
                final int amount = data[index]['amount'] as int;

                return Container(
                  padding:
                  const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
                  decoration: BoxDecoration(
                    border: Border(
                      bottom: BorderSide(color: Colors.grey.shade300),
                    ),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Align(
                          alignment: Alignment.centerLeft,
                          child: Text(sr.toString()),
                        ),
                      ),
                      Expanded(
                        flex: 2,
                        child: Align(
                          alignment: Alignment.center,
                          child: Text(
                            particulars,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ),
                      Expanded(
                        child: Align(
                          alignment: Alignment.centerRight,
                          child: Text("₹ $amount"),
                        ),
                      ),
                    ],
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
