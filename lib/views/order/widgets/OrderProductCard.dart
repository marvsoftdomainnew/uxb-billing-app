import 'dart:async';

import 'package:auto_size_text/auto_size_text.dart';
import 'package:billing_app/widgets/custom_button.dart';
import 'package:flutter/material.dart';
import 'package:get/get_rx/src/rx_workers/rx_workers.dart';
import '../../../constants/api_constants.dart';
import '../../../constants/app_colors.dart';
import 'package:get/get.dart';

import '../../../viewmodels/update_item_quantity_cont.dart';

class OrderProductCard extends StatelessWidget {
  final String name;
  final String amount;
  final RxInt quantity;
  final RxDouble total;
  final String itemId;
  final String image;

  OrderProductCard({
    super.key,
    required this.name,
    required this.amount,
    required this.quantity,
    required this.total,
    required this.itemId,
    required this.image,
  }) {
    _updateCont.setQuantity(itemId, quantity); // Debounce is set here
  }

  final UpdateItemQuantityCont _updateCont = Get.put(UpdateItemQuantityCont());

  @override
  Widget build(BuildContext context) {
    final price = double.tryParse(amount) ?? 0;

    return Card(
      shape: RoundedRectangleBorder(
        side: BorderSide(color: AppColors.borderGrey),
        borderRadius: BorderRadius.circular(8),
      ),
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(width: 8),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 5),
            child: Container(
              width: 60,
              height: 70,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.all(Radius.circular(10)),
                image: DecorationImage(
                  image: NetworkImage(
                    '${ApiConstants.ImageBaseUrl}/${image}',
                  ),
                  fit: BoxFit.cover,
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  AutoSizeText(
                    name,
                    style: const TextStyle(
                      fontSize: 16,
                    ),
                    maxLines: 1, // You can increase if needed
                    minFontSize: 8, // Minimum font size to shrink down to
                    stepGranularity: 0.5, // Smooth font size steps
                    wrapWords: true, // Allows wrapping mid-word if needed
                  ),
                  // Text(
                  //   name,
                  //   style: const TextStyle(fontSize: 16),
                  //   maxLines: 1,
                  //   overflow: TextOverflow.ellipsis,
                  // ),
                  const SizedBox(height: 2),
                  Obx(()=> AutoSizeText(
                      '$amount × ${quantity.value} = ₹${total.value.toStringAsFixed(1)}',
                      style: const TextStyle(
                        fontSize: 14,color: AppColors.primary,
                      ),
                      maxLines: 1, // You can increase if needed
                      minFontSize: 8, // Minimum font size to shrink down to
                      stepGranularity: 0.5, // Smooth font size steps
                      wrapWords: true, // Allows wrapping mid-word if needed
                    ),
                  ),
                  // Obx(() => Text(
                  //   '$amount × ${quantity.value} = ₹${total.value.toStringAsFixed(1)}',
                  //   style: const TextStyle(
                  //     fontSize: 14,
                  //     color: AppColors.primary,
                  //   ),
                  // )),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(right: 12, top: 40),
            child: Obx(() {
              return Container(
                height: 32,
                padding: const EdgeInsets.symmetric(horizontal: 5),
                decoration: BoxDecoration(
                  border: Border.all(color: AppColors.lightestPrimary),
                  borderRadius: BorderRadius.circular(10),
                  color: Colors.white,
                ),
                child: Row(
                  children: [
                    InkWell(
                      onTap: quantity.value > 1 ?() {
                        if (quantity.value > 1) {
                          quantity.value--;
                          total.value = price * quantity.value;
                        } else {
                          quantity.value = 0;
                          total.value = 0;
                        }
                      } : null,
                      child: const Icon(Icons.remove, size: 18),
                    ),
                    const SizedBox(width: 12),
                    Text(
                      quantity.value.toString(),
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(width: 12),
                    InkWell(
                      onTap: () {
                        quantity.value++;
                        total.value = price * quantity.value;
                      },
                      child: const Icon(Icons.add, size: 18),
                    ),
                  ],
                ),
              );
            }),
          ),
        ],
      ),
    );
  }
}
