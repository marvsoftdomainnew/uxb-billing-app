import 'package:uxb/widgets/custom_appBar.dart';
import 'package:uxb/widgets/custom_button.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import '../../constants/app_colors.dart';
import '../../constants/app_keys.dart';
import '../../viewmodels/app_state_controller.dart';
import '../../viewmodels/create_order_controller.dart';

class CustomerDetailsScreen extends StatefulWidget {
  const CustomerDetailsScreen({super.key});

  @override
  State<CustomerDetailsScreen> createState() => _CustomerDetailsScreenState();
}

class _CustomerDetailsScreenState extends State<CustomerDetailsScreen> {
  final CreateOrderController _createOrderController = Get.put(CreateOrderController());
  List<Map<String, dynamic>>? selectedProductData;
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _mobileController = TextEditingController();
  final TextEditingController _servicechargeController = TextEditingController();
  final TextEditingController _sgstController = TextEditingController();
  final TextEditingController _cgstController = TextEditingController();
  final TextEditingController _discountController = TextEditingController();

  final RxString nameError = ''.obs;
  final RxString mobileError = ''.obs;
  final RxString servicechargeError = ''.obs;
  final RxString sgstError = ''.obs;
  final RxString cgstError = ''.obs;
  final RxString discountError = ''.obs;

  @override
  void initState() {
    super.initState();
    final appState = Get.find<AppStateController>();
    selectedProductData = Get.arguments;

    final gstEnabled = appState.prefsService.getBool(AppKeys.gstKey) ?? false;

    if (gstEnabled) {
      _sgstController.text = appState.prefsService.getString(AppKeys.sgstKey) ?? '';
      _cgstController.text = appState.prefsService.getString(AppKeys.cgstKey) ?? '';
    }

  }


  void handleSubmit() {
    if (selectedProductData != null) {
      _createOrderController.createOrderCont(
        context: context,
        selectedItems: selectedProductData!,
        customerName: _nameController.text.trim(),
        customerMobile: _mobileController.text.trim(),
        serviceCharge: _servicechargeController.text.trim(),
        sgst: _sgstController.text.trim(),
        cgst: _cgstController.text.trim(),
        discount: _discountController.text.trim(),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBar(
        title: "Customer Details",
        onBack: () => Navigator.of(context).pop(),
        showBack: true,
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: EdgeInsets.all(16),
                child: Column(
                  children: [
                    _buildTextField("Customer Name", "Enter name", _nameController, nameError),
                    const SizedBox(height: 16),
                    _buildTextField(
                      "Mobile Number",
                      "Enter 10-digit number",
                      _mobileController,
                      mobileError,
                      isNumber: true,
                      inputFormatters: [
                        FilteringTextInputFormatter.digitsOnly,
                        LengthLimitingTextInputFormatter(10),
                      ],
                    ),
                    const SizedBox(height: 16),
                    _buildTextField("Service charge", "Service charge", _servicechargeController, servicechargeError, isNumber: true),
                    const SizedBox(height: 16),
                    // _buildTextField("SGST (%)", "Enter SGST", _sgstController, sgstError, isNumber: true),
                    // const SizedBox(height: 16),
                    // _buildTextField("CGST (%)", "Enter CGST", _cgstController, cgstError, isNumber: true),
                    // const SizedBox(height: 16),
                    _buildTextField("Discount (%)", "Enter discount", _discountController, discountError, isNumber: true),
                    const SizedBox(height: 100),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: CustomButton(text: "Save Details",isLoading: _createOrderController.isLoading.value,onTap: () => handleSubmit(),)
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTextField (
      String label,
      String hint,
      TextEditingController controller,
      RxString error, {
        bool isNumber = false,
        List<TextInputFormatter>? inputFormatters,
      }) {
    return Obx(
          () => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: const TextStyle(fontSize: 16)),
          const SizedBox(height: 5),
          TextField(
            controller: controller,
            keyboardType: isNumber ? TextInputType.number : TextInputType.text,
            inputFormatters: inputFormatters,
            decoration: InputDecoration(
              hintText: hint,
              hintStyle: const TextStyle(color: AppColors.hintTextGrey),
              contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: const BorderSide(color: AppColors.lightGrey),
              ),
            ),
          ),
          if (error.value.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 4, left: 8),
              child: Text(
                error.value,
                style: const TextStyle(color: AppColors.alertRed, fontSize: 12),
              ),
            ),
        ],
      ),
    );
  }

}
