import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

import '../../constants/app_colors.dart';
import '../../viewmodels/get_order_controller.dart';

class CashReportScreen extends StatefulWidget {
  const CashReportScreen({super.key});

  @override
  State<CashReportScreen> createState() => _CashReportScreenState();
}

class _CashReportScreenState extends State<CashReportScreen> {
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
      Fluttertoast.showToast(msg: "Please select From Date first");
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
          order.paymentMode.toLowerCase() == 'cash' &&
          _isWithinRange(order.createdAt);
    }).toList();
  }

  Future<void> _generatePdf() async {
    final pdf = pw.Document();
    final orders = filteredOrders;

    pdf.addPage(
      pw.Page(
        build: (pw.Context context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Text("Cash Report", style: pw.TextStyle(fontSize: 20, fontWeight: pw.FontWeight.bold)),
              pw.SizedBox(height: 12),
              pw.Table.fromTextArray(
                headers: ['Invoice', 'Date', 'Amount'],
                cellStyle: pw.TextStyle(fontSize: 9),
                headerStyle: pw.TextStyle(fontSize: 10, fontWeight: pw.FontWeight.bold),
                data: orders.map((order) {
                  return [
                    "${order.orderNo}",
                    DateFormat('dd/MM/yyyy').format(order.createdAt),
                    "${order.amount}",
                  ];
                }).toList(),
              ),
              pw.SizedBox(height: 16),
              pw.Text(
                "Total Cash In:${orders.fold<double>(0, (sum, o) => sum + (double.tryParse(o.amount) ?? 0)).toStringAsFixed(2)}",
                style: pw.TextStyle(fontSize: 12, fontWeight: pw.FontWeight.bold),
              ),
            ],
          );
        },
      ),
    );

    await Printing.layoutPdf(onLayout: (format) async => pdf.save());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Cash Report", style: TextStyle(color: Colors.white)),
        backgroundColor: AppColors.primary,
        iconTheme: const IconThemeData(color: Colors.white),
        actions: [
          IconButton(
            icon: const Icon(Icons.download, color: Colors.white),
            onPressed: _generatePdf,
          ),
        ],
      ),
      body: Obx(() {
        if (_orderController.isLoading.value) {
          return const Center(child: CircularProgressIndicator());
        }

        final orders = filteredOrders;
        final cashIn = orders.fold<double>(0, (sum, o) => sum + (double.tryParse(o.amount) ?? 0));
        final cashOut = _orderController.cashOut;
        final netCash = cashIn - cashOut;

        return Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(12),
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
                  IconButton(
                    icon: const Icon(Icons.clear),
                    onPressed: _clearDates,
                  )
                ],
              ),
            ),

            const SizedBox(height: 12),

            Row(
              children: [
                _buildCard("Cash In", cashIn, Icons.arrow_downward, Colors.green),
                _buildCard("Cash Out", cashOut, Icons.arrow_upward, Colors.red),
                _buildCard("Net Cash", netCash, Icons.account_balance_wallet, Colors.blue),
              ],
            ),

            const SizedBox(height: 12),

            Expanded(
              child: orders.isEmpty
                  ? const Center(child: Text("No records found."))
                  : SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: SizedBox(
                  width: MediaQuery.of(context).size.width,
                  child: Column(
                    children: [
                      // Table Header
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
                          ],
                        ),
                      ),
                      // Table Rows
                      Expanded(
                        child: ListView.builder(
                          itemCount: orders.length,
                          itemBuilder: (context, index) {
                            final order = orders[index];
                            return Container(
                              decoration: BoxDecoration(
                                border: Border(
                                  left: BorderSide(color: Colors.black12),
                                  right: BorderSide(color: Colors.black12),
                                  bottom: BorderSide(color: Colors.black12),
                                ),
                              ),
                              child: Row(
                                children: [
                                  _TableCell("${order.orderNo}"),
                                  _TableCell(DateFormat('dd/MM/yyyy').format(order.createdAt)),
                                  _TableCell("${order.amount}"),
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

  Widget _buildCard(String label, double amount, IconData icon, Color color) {
    return Expanded(
      child: Card(
        margin: const EdgeInsets.symmetric(horizontal: 6),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        elevation: 1,
        child: Padding(
          padding: const EdgeInsets.all(14.0),
          child: Row(
            children: [
              // CircleAvatar(
              //   backgroundColor: color.withOpacity(0.1),
              //   child: Icon(icon, color: color),
              // ),
              // const SizedBox(width: 12),
              // Expanded(
              //   child: Text(label, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
              // ),
              Text(
                "₹ ${amount.toStringAsFixed(2)}",
                style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: color),
              ),
            ],
          ),
        ),
      ),
    );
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
        padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 4),
        decoration: const BoxDecoration(
          border: Border(right: BorderSide(color: Colors.black12)),
        ),
        child: Text(
          text,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 10,
            fontWeight: isHeader ? FontWeight.bold : FontWeight.normal,
          ),
        ),
      ),
    );
  }
}
