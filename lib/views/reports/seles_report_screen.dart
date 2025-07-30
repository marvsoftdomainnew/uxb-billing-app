import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

import '../../constants/app_colors.dart';
import '../../viewmodels/get_order_controller.dart';

class SalesReportScreenNew extends StatefulWidget {
  const SalesReportScreenNew({super.key});

  @override
  State<SalesReportScreenNew> createState() => _SalesReportScreenNewState();
}

class _SalesReportScreenNewState extends State<SalesReportScreenNew> {
  final GetOrderController _orderController = Get.put(GetOrderController());

  DateTime? fromDate;
  DateTime? toDate;

  @override
  void initState() {
    super.initState();
    _orderController.getOrders();
  }

  String _formatDate(DateTime date) => DateFormat('dd/MM/yyyy').format(date);

  List get filteredOrders {
    return _orderController.orderList.where((order) {
      if (order.status.toLowerCase() != 'completed') return false;

      final created = order.createdAt.toLocal();
      if (fromDate != null &&
          created.isBefore(DateTime(fromDate!.year, fromDate!.month, fromDate!.day))) {
        return false;
      }
      if (toDate != null &&
          created.isAfter(DateTime(toDate!.year, toDate!.month, toDate!.day, 23, 59, 59))) {
        return false;
      }

      return true;
    }).toList();
  }

  Future<void> _pickFromDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: fromDate ?? DateTime.now(),
      firstDate: DateTime(2020),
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

  Future<void> _generatePdf() async {
    final pdf = pw.Document();
    final orders = filteredOrders;

    pdf.addPage(
      pw.Page(
        build: (pw.Context context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Text("Sales Report", style: pw.TextStyle(fontSize: 20, fontWeight: pw.FontWeight.bold)),
              pw.SizedBox(height: 12),
              pw.Table.fromTextArray(
                headers: ['Invoice', 'Date', 'Amount', 'Total'],
                cellStyle: pw.TextStyle(fontSize: 9),
                headerStyle: pw.TextStyle(fontSize: 10, fontWeight: pw.FontWeight.bold),
                data: orders.map((order) {
                  return [
                    "${order.orderNo}",
                    DateFormat('dd/MM/yyyy').format(order.createdAt),
                    "${order.amount}",
                    "${order.totalAmount}",
                  ];
                }).toList(),
              ),
              pw.SizedBox(height: 16),
              pw.Text(
                "Total Sales: ${orders.fold<double>(0, (sum, order) => sum + (double.tryParse(order.amount) ?? 0)).toStringAsFixed(2)}",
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
        title: const Text("Sales Report", style: TextStyle(color: Colors.white)),
        backgroundColor: AppColors.primary,
        iconTheme: const IconThemeData(color: Colors.white),
        actions: [
          IconButton(
            icon: const Icon(Icons.download, color: Colors.white),
            onPressed: _generatePdf,
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            /// 🔎 Date Filter
            Padding(
              padding: EdgeInsetsGeometry.fromLTRB(12,12,12,0),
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
        
            /// 📊 Summary Row
            Obx(() {
              if (_orderController.isLoading.value) {
                return const Center(child: CircularProgressIndicator());
              }
        
              final orders = filteredOrders;
              final totalSales = orders.length;
              final totalAmount = orders.fold<double>(
                0,
                    (sum, order) => sum + (double.tryParse(order.amount) ?? 0),
              );
        
              return Padding(
                padding: EdgeInsetsGeometry.symmetric(horizontal: 12),
                child: Row(
                  children: [
                    _buildSummaryCard("Total Sales", "$totalSales"),
                    _buildSummaryCard("Total Amount", "₹ ${totalAmount.toStringAsFixed(2)}"),
                  ],
                ),
              );
            }),
        
            const SizedBox(height: 16),
        
            /// 📋 Table of Orders
            Expanded(
              child: Obx(() {
                if (_orderController.isLoading.value) {
                  return const Center(child: CircularProgressIndicator());
                }
        
                final orders = filteredOrders;
                if (orders.isEmpty) return const Center(child: Text("No records found."));
        
                return SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: SizedBox(
                    width: MediaQuery.of(context).size.width,
                    child: Column(
                      children: [
                        // Header
                        Container(
                          decoration: BoxDecoration(
                            color: Colors.grey.shade300,
                            border: Border.all(color: Colors.black26),
                          ),
                          child: Row(
                            children: const [
                              _TableCell("Invoice", flex: 1, isHeader: true),
                              _TableCell("Date", flex: 1, isHeader: true),
                              _TableCell("Amount", flex: 1, isHeader: true),
                              _TableCell("Total", flex: 1, isHeader: true),
                            ],
                          ),
                        ),
                        // Rows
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
                                    _TableCell("${order.orderNo}", flex: 1),
                                    _TableCell(_formatDate(order.createdAt), flex: 1),
                                    _TableCell("₹ ${order.amount}", flex: 1),
                                    _TableCell("₹ ${order.totalAmount}", flex: 1),
                                  ],
                                ),
                              );
                            },
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSummaryCard(String title, String value) {
    return Expanded(
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 4),
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          border: Border.all(color: Colors.deepPurple),
          borderRadius: BorderRadius.circular(6),
        ),
        child: Column(
          children: [
            Text(title, textAlign: TextAlign.center),
            const SizedBox(height: 4),
            Text(value, style: const TextStyle(fontWeight: FontWeight.bold)),
          ],
        ),
      ),
    );
  }
}

class _TableCell extends StatelessWidget {
  final String text;
  final int flex;
  final bool isHeader;

  const _TableCell(this.text, {this.flex = 1, this.isHeader = false, super.key});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      flex: flex,
      child: Container(
        alignment: Alignment.center,
        padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 2),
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
