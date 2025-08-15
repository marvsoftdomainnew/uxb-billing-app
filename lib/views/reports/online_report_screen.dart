// import 'package:flutter/material.dart';
// import 'package:get/get.dart';
// import 'package:intl/intl.dart';
//
// import '../../constants/app_colors.dart';
// import '../../viewmodels/get_order_controller.dart';
//
// class OnlineReportScreen extends StatefulWidget {
//   const OnlineReportScreen({super.key});
//
//   @override
//   State<OnlineReportScreen> createState() => _OnlineReportScreenState();
// }
//
// class _OnlineReportScreenState extends State<OnlineReportScreen> {
//   final GetOrderController _orderController = Get.put(GetOrderController());
//
//   DateTime? fromDate;
//   DateTime? toDate;
//
//   @override
//   void initState() {
//     super.initState();
//     _orderController.getOrders();
//   }
//
//   Future<void> _pickFromDate() async {
//     final picked = await showDatePicker(
//       context: context,
//       initialDate: fromDate ?? DateTime.now(),
//       firstDate: DateTime(2000),
//       lastDate: DateTime.now(),
//     );
//     if (picked != null) {
//       setState(() {
//         fromDate = picked;
//         toDate = null;
//       });
//     }
//   }
//
//   Future<void> _pickToDate() async {
//     if (fromDate == null) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         const SnackBar(content: Text("Please select From Date first")),
//       );
//       return;
//     }
//
//     final picked = await showDatePicker(
//       context: context,
//       initialDate: toDate ?? fromDate!,
//       firstDate: fromDate!,
//       lastDate: DateTime.now(),
//     );
//     if (picked != null) {
//       setState(() {
//         toDate = picked;
//       });
//     }
//   }
//
//   void _clearDates() {
//     setState(() {
//       fromDate = null;
//       toDate = null;
//     });
//   }
//
//   bool _isWithinRange(DateTime date) {
//     final localDate = date.toLocal();
//     final from = fromDate != null ? DateTime(fromDate!.year, fromDate!.month, fromDate!.day) : null;
//     final to = toDate != null ? DateTime(toDate!.year, toDate!.month, toDate!.day, 23, 59, 59) : null;
//
//     if (from != null && localDate.isBefore(from)) return false;
//     if (to != null && localDate.isAfter(to)) return false;
//     return true;
//   }
//
//   double _calculateAmount(String mode) {
//     final orders = _orderController.orderList.where((o) => _isWithinRange(o.createdAt)).toList();
//     return orders
//         .where((order) =>
//     order.status.toLowerCase() == 'completed' &&
//         order.paymentMode.toLowerCase() == mode.toLowerCase())
//         .fold(0.0, (sum, order) => sum + (double.tryParse(order.amount) ?? 0.0));
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         title: const Text("Online Report", style: TextStyle(color: AppColors.white)),
//         backgroundColor: AppColors.primary,
//         iconTheme: const IconThemeData(color: Colors.white),
//         actions: [
//           IconButton(
//             icon: const Icon(Icons.download, color: AppColors.white),
//             onPressed: () {
//               // Handle download
//             },
//           ),
//         ],
//       ),
//       body: Obx(() {
//         if (_orderController.isLoading.value) {
//           return const Center(child: CircularProgressIndicator());
//         }
//
//         return Column(
//           children: [
//             Padding(
//               padding: const EdgeInsets.only(left: 12, right: 12, top: 12),
//               child: Row(
//                 children: [
//                   Expanded(
//                     child: GestureDetector(
//                       onTap: _pickFromDate,
//                       child: Container(
//                         padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
//                         decoration: BoxDecoration(
//                           border: Border.all(color: Colors.grey),
//                           borderRadius: BorderRadius.circular(8),
//                         ),
//                         child: Text(
//                           fromDate != null
//                               ? DateFormat('dd MMM yyyy').format(fromDate!)
//                               : 'From Date',
//                           style: const TextStyle(fontSize: 14),
//                         ),
//                       ),
//                     ),
//                   ),
//                   const SizedBox(width: 12),
//                   Expanded(
//                     child: GestureDetector(
//                       onTap: _pickToDate,
//                       child: Container(
//                         padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
//                         decoration: BoxDecoration(
//                           border: Border.all(color: Colors.grey),
//                           borderRadius: BorderRadius.circular(8),
//                         ),
//                         child: Text(
//                           toDate != null
//                               ? DateFormat('dd MMM yyyy').format(toDate!)
//                               : 'To Date',
//                           style: const TextStyle(fontSize: 14),
//                         ),
//                       ),
//                     ),
//                   ),
//                   IconButton(
//                     icon: const Icon(Icons.clear),
//                     onPressed: _clearDates,
//                   )
//                 ],
//               ),
//             ),
//             const SizedBox(height: 20),
//             Expanded(
//               child: ListView(
//                 padding: const EdgeInsets.all(16),
//                 children: [
//                   _buildCard("UPI", _calculateAmount("upi"), Icons.qr_code, Colors.green),
//                   const SizedBox(height: 12),
//                   _buildCard("Card", _calculateAmount("card"), Icons.credit_card, Colors.blue),
//                   const SizedBox(height: 12),
//                   _buildCard("Net Banking", _calculateAmount("net banking"), Icons.language, Colors.orange),
//                   const SizedBox(height: 12),
//                   _buildCard("Wallet", _calculateAmount("wallet"), Icons.account_balance_wallet, Colors.purple),
//                 ],
//               ),
//             ),
//           ],
//         );
//       }),
//     );
//   }
//
//   Widget _buildCard(String label, double amount, IconData icon, Color color) {
//     return Card(
//       shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
//       elevation: 4,
//       child: Padding(
//         padding: const EdgeInsets.all(16.0),
//         child: Row(
//           children: [
//             CircleAvatar(
//               backgroundColor: color.withOpacity(0.1),
//               child: Icon(icon, color: color),
//             ),
//             const SizedBox(width: 16),
//             Expanded(
//               child: Text(label, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
//             ),
//             Text(
//               "₹ ${amount.toStringAsFixed(2)}",
//               style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: color),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }


import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import '../../constants/app_colors.dart';
import '../../viewmodels/get_order_controller.dart';

class OnlineReportScreen extends StatefulWidget {
  const OnlineReportScreen({super.key});

  @override
  State<OnlineReportScreen> createState() => _OnlineReportScreenState();
}

class _OnlineReportScreenState extends State<OnlineReportScreen> {
  final GetOrderController _orderController = Get.put(GetOrderController());

  DateTime? fromDate;
  DateTime? toDate;

  @override
  void initState() {
    super.initState();
    _orderController.getOrders();
  }

  Future<void> _pickFromDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: fromDate ?? DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime.now(),
    );
    if (picked != null) {
      setState(() {
        fromDate = picked;
        toDate = null;
      });
    }
  }

  Future<void> _pickToDate() async {
    if (fromDate == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please select From Date first")),
      );
      return;
    }

    final picked = await showDatePicker(
      context: context,
      initialDate: toDate ?? fromDate!,
      firstDate: fromDate!,
      lastDate: DateTime.now(),
    );
    if (picked != null) {
      setState(() {
        toDate = picked;
      });
    }
  }

  void _clearDates() {
    setState(() {
      fromDate = null;
      toDate = null;
    });
  }

  bool _isWithinRange(DateTime date) {
    final localDate = date.toLocal();
    final from = fromDate != null ? DateTime(fromDate!.year, fromDate!.month, fromDate!.day) : null;
    final to = toDate != null ? DateTime(toDate!.year, toDate!.month, toDate!.day, 23, 59, 59) : null;

    if (from != null && localDate.isBefore(from)) return false;
    if (to != null && localDate.isAfter(to)) return false;
    return true;
  }

  List get filteredOrders {
    return _orderController.orderList.where((order) {
      return order.status.toLowerCase() == 'completed' &&
          order.paymentMode.toLowerCase() != 'cash' &&
          _isWithinRange(order.createdAt);
    }).toList();
  }

  double _calculateAmount(String mode) {
    return filteredOrders
        .where((order) => order.paymentMode.toLowerCase() == mode.toLowerCase())
        .fold(0.0, (sum, order) => sum + (double.tryParse(order.amount) ?? 0.0));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Online Report", style: TextStyle(color: AppColors.white)),
        backgroundColor: AppColors.primary,
        iconTheme: const IconThemeData(color: Colors.white),
        actions: [
          IconButton(
            icon: const Icon(Icons.download, color: AppColors.white),
            onPressed: _generatePdf,
          ),
        ],
      ),
      body: Obx(() {
        if (_orderController.isLoading.value) {
          return const Center(child: CircularProgressIndicator());
        }

        return Column(
          children: [
            Padding(
              padding: const EdgeInsets.only(left: 12, right: 12, top: 12),
              child: Row(
                children: [
                  Expanded(
                    child: GestureDetector(
                      onTap: _pickFromDate,
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
                        decoration: BoxDecoration(
                          border: Border.all(color: Colors.grey),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          fromDate != null
                              ? DateFormat('dd MMM yyyy').format(fromDate!)
                              : 'From Date',
                          style: const TextStyle(fontSize: 14),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: GestureDetector(
                      onTap: _pickToDate,
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
                        decoration: BoxDecoration(
                          border: Border.all(color: Colors.grey),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          toDate != null
                              ? DateFormat('dd MMM yyyy').format(toDate!)
                              : 'To Date',
                          style: const TextStyle(fontSize: 14),
                        ),
                      ),
                    ),
                  ),
                  IconButton(icon: const Icon(Icons.clear), onPressed: _clearDates),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Summary cards in Column
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Column(
                children: [
                  Row(
                    children: [
                      Expanded(child: _buildCard("UPI", _calculateAmount("upi"), Colors.green)),
                      const SizedBox(width: 12),
                      Expanded(child: _buildCard("Card", _calculateAmount("card"), Colors.blue)),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(child: _buildCard("Net Banking", _calculateAmount("net banking"), Colors.orange)),
                      const SizedBox(width: 12),
                      Expanded(child: _buildCard("Wallet", _calculateAmount("wallet"), Colors.purple)),
                    ],
                  ),
                ],
              ),
            ),


            const SizedBox(height: 20),

            // Table
            Expanded(
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: SizedBox(
                  width: 400,
                  child: Column(
                    children: [
                      Container(
                        decoration: BoxDecoration(
                          color: Colors.grey.shade300,
                          border: Border.all(color: Colors.black26),
                        ),
                        child: Row(
                          children: const [
                            _TableCell("Invoice", isHeader: true),
                            _TableCell("Date", isHeader: true),
                            _TableCell("Amount", isHeader: true),
                            _TableCell("Mode", isHeader: true),
                          ],
                        ),
                      ),
                      Expanded(
                        child: ListView.builder(
                          itemCount: filteredOrders.length,
                          itemBuilder: (context, index) {
                            final order = filteredOrders[index];
                            return Container(
                              decoration: const BoxDecoration(
                                border: Border(
                                  left: BorderSide(color: Colors.black12),
                                  right: BorderSide(color: Colors.black12),
                                  bottom: BorderSide(color: Colors.black12),
                                ),
                              ),
                              child: Row(
                                children: [
                                  _TableCell(order.orderNo ?? "-"),
                                  _TableCell(DateFormat('dd/MM/yyyy').format(order.createdAt)),
                                  _TableCell("₹ ${order.amount}"),
                                  _TableCell(order.paymentMode),
                                ],
                              ),
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        );
      }),
    );
  }

  Widget _buildCard(String label, double amount, Color color) {
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      elevation: 4,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 16.0, horizontal: 12),
        child: Row(
          children: [
            Expanded(
              child: Text(
                label,
                style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
              ),
            ),
            Text(
              "₹ ${amount.toStringAsFixed(2)}",
              style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: color),
            ),
          ],
        ),
      ),
    );
  }


  Future<void> _generatePdf() async {
    final pdf = pw.Document();
    final orders = filteredOrders;

    pdf.addPage(
      pw.Page(
        build: (context) => pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            pw.Text("Online Payment Report", style: pw.TextStyle(fontSize: 18, fontWeight: pw.FontWeight.bold)),
            pw.SizedBox(height: 12),
            pw.Table.fromTextArray(
              headers: ['Invoice', 'Date', 'Amount', 'Mode'],
              cellStyle: const pw.TextStyle(fontSize: 9),
              headerStyle: pw.TextStyle(fontSize: 10, fontWeight: pw.FontWeight.bold),
              data: orders.map((order) {
                return [
                  order.orderNo ?? "-",
                  DateFormat('dd/MM/yyyy').format(order.createdAt),
                  "₹ ${order.amount}",
                  order.paymentMode,
                ];
              }).toList(),
            ),
          ],
        ),
      ),
    );

    await Printing.layoutPdf(onLayout: (format) async => pdf.save());
  }
}

class _TableCell extends StatelessWidget {
  final String text;
  final bool isHeader;

  const _TableCell(this.text, {this.isHeader = false, super.key});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        alignment: Alignment.center,
        padding: const EdgeInsets.symmetric(vertical: 6),
        decoration: const BoxDecoration(
          border: Border(right: BorderSide(color: Colors.black12)),
        ),
        child: Text(
          text,
          style: TextStyle(
            fontSize: 12,
            fontWeight: isHeader ? FontWeight.bold : FontWeight.normal,
          ),
        ),
      ),
    );
  }
}
