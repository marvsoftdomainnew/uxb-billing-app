import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import '../../constants/app_colors.dart';
import '../../viewmodels/get_order_controller.dart';

class GSTReportScreen extends StatefulWidget {
  const GSTReportScreen({super.key});

  @override
  State<GSTReportScreen> createState() => _GSTReportScreenState();
}

class _GSTReportScreenState extends State<GSTReportScreen> {
  DateTime startDate = DateTime.now();
  DateTime endDate = DateTime.now();
  DateTime? fromDate;
  DateTime? toDate;

  final GetOrderController _orderController = Get.put(GetOrderController());

  String _formatDate(DateTime date) => DateFormat('dd/MM/yyyy').format(date);
  @override
  void initState() {
    super.initState();
    _fetchOrders();
  }

  void _fetchOrders() async {
    await _orderController.getOrders();
  }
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


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("GST Report", style: TextStyle(color: Colors.white)),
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
            /// Date Filter
            Padding(
              padding: const EdgeInsets.fromLTRB(12,12,12,0),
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

            /// Scrollable Header + Table with vertical borders
            Expanded(
              child: Obx(() {
                if (_orderController.isLoading.value) {
                  return const Center(child: CircularProgressIndicator());
                }

                final orders = filteredOrders;
                if (orders.isEmpty) return const Center(child: Text("No GST records found."));

                return SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: SizedBox(
                    width: 600,
                    child: Column(
                      children: [
                        // Table Header
                        // Table Header
                        Container(
                          decoration: BoxDecoration(
                            color: Colors.grey.shade300,
                            border: Border.all(color: Colors.black26),
                          ),
                          child: Row(
                            children: const [
                              _TableCell("Invoice No", flex: 1, isHeader: true),
                              _TableCell("Date", flex: 1, isHeader: true),
                              _TableCell("Name", flex: 1, isHeader: true),
                              _TableCell("Mobile No", flex: 2, isHeader: true),
                              _TableCell("Amount", flex: 1, isHeader: true),
                              _TableCell("Service Charge", flex: 1, isHeader: true),
                              _TableCell("CGST", flex: 1, isHeader: true),
                              _TableCell("SGST", flex: 1, isHeader: true),
                              _TableCell("Total Amount", flex: 1, isHeader: true),
                              _TableCell("Mode of payment", flex: 1, isHeader: true),
                            ],
                          ),
                        ),


                        // Table Rows
                        Expanded(
                          child: Column(
                            children: [
                              Expanded(
                                child: ListView.builder(
                                  itemCount: orders.length,
                                  itemBuilder: (context, index) {
                                    final order = orders[index];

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
                                          _TableCell(order.orderNo, flex: 1),
                                          _TableCell(_formatDate(order.createdAt), flex: 1),
                                          _TableCell(order.customerName ?? '-', flex: 1),
                                          _TableCell(order.customerMobile ?? '-', flex: 2),
                                          _TableCell(order.amount, flex: 1),
                                          _TableCell(order.serviceCharge, flex: 1),
                                          _TableCell(order.cgst, flex: 1),
                                          _TableCell(order.sgst, flex: 1),
                                          _TableCell(order.totalAmount, flex: 1),
                                          _TableCell(order.paymentMode, flex: 1),
                                        ],
                                      ),
                                    );
                                  },
                                ),
                              ),

                              // ⬇️ TOTAL FOOTER ROW
                              Container(
                                color: Colors.grey.shade200,
                                child: Row(
                                  children: [
                                    const _TableCell("Total", flex: 5, isHeader: true),
                                    _TableCell(
                                      filteredOrders.fold<double>(0, (sum, o) => sum + double.tryParse(o.amount)!).toStringAsFixed(2),
                                      flex: 1,
                                      isHeader: true,
                                    ),
                                    _TableCell(
                                      filteredOrders.fold<double>(0, (sum, o) => sum + double.tryParse(o.serviceCharge)!).toStringAsFixed(2),
                                      flex: 1,
                                      isHeader: true,
                                    ),
                                    _TableCell(
                                      filteredOrders.fold<double>(0, (sum, o) => sum + double.tryParse(o.cgst)!).toStringAsFixed(2),
                                      flex: 1,
                                      isHeader: true,
                                    ),
                                    _TableCell(
                                      filteredOrders.fold<double>(0, (sum, o) => sum + double.tryParse(o.sgst)!).toStringAsFixed(2),
                                      flex: 1,
                                      isHeader: true,
                                    ),
                                    _TableCell(
                                      filteredOrders.fold<double>(0, (sum, o) => sum + double.tryParse(o.totalAmount)!).toStringAsFixed(2),
                                      flex: 1,
                                      isHeader: true,
                                    ),
                                    const _TableCell("", flex: 1), // Empty for Payment Mode
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),

                      ],
                    ),
                  ),
                );
              }),
            ),


            /// Footer
            const Divider(),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.deepPurple.shade50,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text("Total GST Collected", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                  Obx(() {
                    final totalGst = filteredOrders.fold<double>(0, (sum, order) {
                      return sum + (double.tryParse(order.sgst) ?? 0) + (double.tryParse(order.cgst) ?? 0);
                    });
                    return Text(
                      "₹ ${totalGst.toStringAsFixed(2)}",
                      style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.green),
                    );
                  }),
                ],
              ),
            ),
          ],
        ),
      ),
    );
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
        toDate = null; // Reset toDate when fromDate changes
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
              pw.Text("GST Report", style: pw.TextStyle(fontSize: 20, fontWeight: pw.FontWeight.bold)),
              pw.SizedBox(height: 12),
              pw.Table.fromTextArray(
                headers: [
                  'Invoice No', 'Date', 'Name', 'Mobile', 'Amount',
                  'Service Charge', 'CGST', 'SGST', 'Total', 'Payment Mode'
                ],
                cellStyle: pw.TextStyle(fontSize: 9),
                headerStyle: pw.TextStyle(fontSize: 10, fontWeight: pw.FontWeight.bold),
                data: orders.map((order) {
                  return [
                    order.orderNo,
                    DateFormat('dd/MM/yyyy').format(order.createdAt),
                    order.customerName ?? '-',
                    order.customerMobile ?? '-',
                    order.amount,
                    order.serviceCharge,
                    order.cgst,
                    order.sgst,
                    order.totalAmount,
                    order.paymentMode,
                  ];
                }).toList(),
              ),
              pw.SizedBox(height: 16),
              pw.Text(
                "Total GST: ${orders.fold<double>(0, (sum, order) => sum + (double.tryParse(order.sgst) ?? 0) + (double.tryParse(order.cgst) ?? 0)).toStringAsFixed(2)}",
                style: pw.TextStyle(fontSize: 12, fontWeight: pw.FontWeight.bold),
              ),
            ],
          );
        },
      ),
    );

    await Printing.layoutPdf(onLayout: (format) async => pdf.save());
  }
}
class _TableCell extends StatelessWidget {
  final String text;
  final int flex;
  final bool isHeader;

  const _TableCell(
      this.text, {
        this.flex = 1,
        this.isHeader = false,
        super.key,
      });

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
