// import 'package:flutter/material.dart';
// import 'package:intl/intl.dart';
//
// class SaleReportScreen extends StatefulWidget {
//   const SaleReportScreen({super.key});
//
//   @override
//   State<SaleReportScreen> createState() => _SaleReportScreenState();
// }
//
// class _SaleReportScreenState extends State<SaleReportScreen> {
//   String selectedRange = "Select Day Range";
//   DateTime startDate = DateTime.now();
//   DateTime endDate = DateTime.now();
//
//   final List<String> ranges = ["Today", "Yesterday", "Last Week"];
//
//   final List<Map<String, dynamic>> data = [
//     {"sr": 0, "particulars": "Sale", "amount": 0},
//     {"sr": 1, "particulars": "MoneyIn", "amount": 0},
//     {"sr": 2, "particulars": "MoneyIn | Cash", "amount": 0},
//     {"sr": 3, "particulars": "MoneyIn | Cheque", "amount": 0},
//     {"sr": 4, "particulars": "MoneyIn | Upi", "amount": 0},
//     {"sr": 5, "particulars": "Purchase", "amount": 0},
//     {"sr": 6, "particulars": "MoneyOut", "amount": 0},
//     {"sr": 7, "particulars": "MoneyOut | Cash", "amount": 0},
//     {"sr": 8, "particulars": "MoneyOut | Cheque", "amount": 0},
//     {"sr": 9, "particulars": "MoneyOut | Upi", "amount": 0},
//   ];
//
//   Future<void> _pickDate({required bool isStart}) async {
//     final DateTime? picked = await showDatePicker(
//       context: context,
//       initialDate: isStart ? startDate : endDate,
//       firstDate: DateTime(2000),
//       lastDate: DateTime(2100),
//     );
//     if (picked != null) {
//       setState(() {
//         if (isStart) {
//           startDate = picked;
//         } else {
//           endDate = picked;
//         }
//       });
//     }
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     final dateFormat = DateFormat("dd/MM/yyyy");
//
//     return Scaffold(
//       appBar: AppBar(
//         backgroundColor: Colors.deepPurple,
//         title: const Text("Day Book Report",style: TextStyle(color: Colors.white),),
//         leading: IconButton(
//           icon: const Icon(Icons.arrow_back,color: Colors.white,),
//           onPressed: () => Navigator.pop(context),
//         ),
//       ),
//       body: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Padding(
//             padding: const EdgeInsets.symmetric(horizontal: 12.0,vertical: 10),
//             child: DropdownButtonFormField<String>(
//               decoration: const InputDecoration(
//                 border: OutlineInputBorder(),
//                 labelText: "Select Date Range",
//               ),
//               value: selectedRange,
//               items: ranges.map((range) {
//                 return DropdownMenuItem(
//                   value: range,
//                   child: Text(range),
//                 );
//               }).toList(),
//               onChanged: (value) {
//                 if (value == null) return;
//                 setState(() {
//                   selectedRange = value;
//                   if (value == "Today") {
//                     startDate = endDate = DateTime.now();
//                   } else if (value == "Yesterday") {
//                     startDate = endDate = DateTime.now().subtract(const Duration(days: 1));
//                   } else if (value == "Last Week") {
//                     endDate = DateTime.now();
//                     startDate = endDate.subtract(const Duration(days: 7));
//                   }
//                 });
//               },
//             ),
//
//           ),
//           const SizedBox(height: 10),
//           Padding(
//             padding: const EdgeInsets.symmetric(horizontal: 12.0),
//             child: Row(
//               children: [
//                 Expanded(
//                   child: InkWell(
//                     onTap: () => _pickDate(isStart: true),
//                     child: InputDecorator(
//                       decoration: const InputDecoration(
//                         labelText: 'Start Date',
//                         border: OutlineInputBorder(),
//                       ),
//                       child: Text(dateFormat.format(startDate)),
//                     ),
//                   ),
//                 ),
//                 const SizedBox(width: 10),
//                 Expanded(
//                   child: InkWell(
//                     onTap: () => _pickDate(isStart: false),
//                     child: InputDecorator(
//                       decoration: const InputDecoration(
//                         labelText: 'End Date',
//                         border: OutlineInputBorder(),
//                       ),
//                       child: Text(dateFormat.format(endDate)),
//                     ),
//                   ),
//                 ),
//               ],
//             ),
//           ),
//           const SizedBox(height: 16),
//           Center(
//             child: Text(
//               "Day Book Report\n${dateFormat.format(startDate)} to ${dateFormat.format(endDate)}",
//               textAlign: TextAlign.center,
//               style: const TextStyle(fontWeight: FontWeight.bold),
//             ),
//           ),
//           const SizedBox(height: 16),
//           Padding(
//             padding: const EdgeInsets.symmetric(horizontal: 12.0),
//             child: Column(
//               children: [
//                 // Header Row
//                 Row(
//                   mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                   children: [
//                     _buildSummaryCard(context, "Total Sales", "0"),
//                     _buildSummaryCard(context, "Total Sales Quantity", "0"),
//                     _buildSummaryCard(context, "Total Sales Amount", "0"),
//                   ],
//                 ),
//                 const SizedBox(height: 20),
//                 // List Body
//                 data.isEmpty
//                     ? const Center(
//                   child: Padding(
//                     padding: EdgeInsets.only(top: 60.0),
//                     child: Text("No Record Found", style: TextStyle(color: Colors.grey)),
//                   ),
//                 )
//                     : ListView.builder(
//                   shrinkWrap: true,
//                   physics: const NeverScrollableScrollPhysics(),
//                   itemCount: data.length,
//                   itemBuilder: (context, index) {
//                     final item = data[index];
//                     return Card(
//                       margin: const EdgeInsets.symmetric(vertical: 4),
//                       child: Container(
//                         height: 50,
//                         padding: const EdgeInsets.symmetric(horizontal: 12),
//                         alignment: Alignment.center,
//                         child: Row(
//                           children: [
//                             Expanded(
//                               child: Align(
//                                 alignment: Alignment.centerLeft,
//                                 child: Text(item['sr'].toString()),
//                               ),
//                             ),
//                             Expanded(
//                               flex: 2,
//                               child: Center(
//                                 child: Text(
//                                   item['particulars']
//                                       .toString()
//                                       .replaceAll('\n', ' ')
//                                       .replaceAll(RegExp(r'\s+'), ' ')
//                                       .trim(),
//                                 ),
//                               ),
//                             ),
//                             Expanded(
//                               child: Align(
//                                 alignment: Alignment.centerRight,
//                                 child: Text("₹ ${item['amount']}"),
//                               ),
//                             ),
//                           ],
//                         ),
//                       ),
//                     );
//                   },
//                 ),
//               ],
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }
//
// Widget _buildSummaryCard(BuildContext context, String title, String value) {
//   final width = MediaQuery.of(context).size.width;
//   return Container(
//     width: (width - 48) / 3, // Equal width cards, minus padding and spacing
//     height: 100,
//     padding: const EdgeInsets.all(12),
//     decoration: BoxDecoration(
//       border: Border.all(color: Colors.black),
//       borderRadius: BorderRadius.circular(12),
//     ),
//     child: Column(
//       mainAxisAlignment: MainAxisAlignment.center,
//       children: [
//         Text(title, textAlign: TextAlign.center, style: const TextStyle(fontWeight: FontWeight.bold)),
//         const SizedBox(height: 8),
//         Text(value, style: const TextStyle(color: Colors.green, fontSize: 18, fontWeight: FontWeight.bold)),
//       ],
//     ),
//   );
// }
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class SaleReportScreen extends StatefulWidget {
  const SaleReportScreen({super.key});

  @override
  State<SaleReportScreen> createState() => _SaleReportScreenState();
}

class _SaleReportScreenState extends State<SaleReportScreen> {
  String? selectedRange;
  DateTime startDate = DateTime.now();
  DateTime endDate = DateTime.now();

  final List<String> ranges = ["Today", "Yesterday", "Last Week"];

  final List<Map<String, dynamic>> data = [];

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
    final width = MediaQuery.of(context).size.width;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.deepPurple,
        title: const Text(
          "Sale Report",
          style: TextStyle(color: Colors.white),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Dropdown
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 10),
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
                      startDate = endDate = DateTime.now().subtract(const Duration(days: 1));
                    } else if (value == "Last Week") {
                      endDate = DateTime.now();
                      startDate = endDate.subtract(const Duration(days: 7));
                    }
                  });
                },
              ),
            ),

            // Date pickers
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

            // Title
            Center(
              child: Text(
                "Sale Report\n${dateFormat.format(startDate)} to ${dateFormat.format(endDate)}",
                textAlign: TextAlign.center,
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
            ),

            const SizedBox(height: 16),

            // Summary Cards
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _buildSummaryCard(context, "Total Sales", "0"),
                  _buildSummaryCard(context, "Sales Qty", "0"),
                  _buildSummaryCard(context, "Sales Amount", "0"),
                ],
              ),
            ),

            const SizedBox(height: 20),

            // Report List
            data.isEmpty
                ? const Center(
              child: Padding(
                padding: EdgeInsets.only(top: 60.0),
                child: Text("No Record Found", style: TextStyle(color: Colors.grey)),
              ),
            )
                : Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12.0),
              child: ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: data.length,
                itemBuilder: (context, index) {
                  final item = data[index];
                  return Card(
                    margin: const EdgeInsets.symmetric(vertical: 4),
                    child: Container(
                      height: 50,
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      alignment: Alignment.center,
                      child: Row(
                        children: [
                          Expanded(
                            child: Align(
                              alignment: Alignment.centerLeft,
                              child: Text(item['sr'].toString()),
                            ),
                          ),
                          Expanded(
                            flex: 2,
                            child: Center(
                              child: Text(
                                item['particulars']
                                    .toString()
                                    .replaceAll('\n', ' ')
                                    .replaceAll(RegExp(r'\s+'), ' ')
                                    .trim(),
                              ),
                            ),
                          ),
                          Expanded(
                            child: Align(
                              alignment: Alignment.centerRight,
                              child: Text("₹ ${item['amount']}"),
                            ),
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
  }

  Widget _buildSummaryCard(BuildContext context, String title, String value) {
    final width = MediaQuery.of(context).size.width;
    return Container(
      width: (width - 48) / 3,
      height: 120,
      // padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        border: Border.all(color: Colors.black),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(title,
              textAlign: TextAlign.center,
              style: const TextStyle(fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          Text(value,
              style: const TextStyle(
                  color: Colors.green, fontSize: 18, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }
}
