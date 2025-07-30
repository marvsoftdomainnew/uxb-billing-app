import 'package:get/get.dart';

class PaymentMethodController extends GetxController {
  final RxString selectedPaymentMethod = 'Cash'.obs;

  void selectMethod(String method) {
    selectedPaymentMethod.value = method;
  }

  void clear() {
    selectedPaymentMethod.value = '';
  }

  bool get hasSelected => selectedPaymentMethod.value.isNotEmpty;
}
