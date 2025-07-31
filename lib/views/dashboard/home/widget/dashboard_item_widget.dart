import 'package:flutter/material.dart';
import 'package:get/get_state_manager/src/rx_flutter/rx_obx_widget.dart';
import '../model/dashboard_item.dart';

class DashboardCard extends StatelessWidget {
  final DashboardItem item;
  final double width;
  final double height;

  const DashboardCard({
    super.key,
    required this.item,
    required this.width,
    required this.height,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width,
      height: height,
      child: Material(
        borderRadius: BorderRadius.circular(16),
        elevation: 4,
        shadowColor: item.color.withOpacity(0.3),
        child: InkWell(
          onTap: item.onTap,
          borderRadius: BorderRadius.circular(16),
          child: Ink(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              color: item.color,
            ),
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  // Value section
                  _buildValue(item),
                  // const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(item.icon, size: 20, color: Colors.white),
                      const SizedBox(width: 8),
                      Flexible(
                        child: Text(
                          item.label,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 13,
                            color: Colors.white,
                            fontWeight: FontWeight.w500,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildValue(DashboardItem item) {
    // Decide if this item should show rupee prefix
    final labelsNeedingRupee = [
      'Today Sales',
      'Cash Amount',
      'UPI Amount',
      'Card Amount',
    ];

    final needsRupee = labelsNeedingRupee.contains(item.label);

    // If it does not need rupee icon, return as is
    if (!needsRupee) {
      return DefaultTextStyle(
        style: const TextStyle(
          fontSize: 22,
          fontWeight: FontWeight.bold,
          color: Colors.white,
        ),
        child: item.value,
      );
    }

    // Otherwise, wrap in a Row with rupee symbol
    return DefaultTextStyle(
      style: const TextStyle(
        fontSize: 22,
        fontWeight: FontWeight.bold,
        color: Colors.white,
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(
            Icons.currency_rupee,
            color: Colors.white,
            size: 18,
          ),
          Flexible(child: _formatValue(item.value)),
        ],
      ),
    );
  }

  Widget _formatValue(Widget valueWidget) {
    // Handle the case where value is Obx(() => Text(...))
    if (valueWidget is Obx) {
      return Obx(() {
        final innerWidget = (valueWidget.builder as dynamic)();

        if (innerWidget is Text) {
          final text = innerWidget.data ?? '';
          final formatted = _formatAmountString(text);
          return Text(formatted, style: innerWidget.style);
        }
        return innerWidget;
      });
    }

    if (valueWidget is Text) {
      final text = valueWidget.data ?? '';
      final formatted = _formatAmountString(text);
      return Text(formatted, style: valueWidget.style);
    }

    return valueWidget;
  }

  String _formatAmountString(String raw) {
    if (raw.isEmpty) return raw;

    // Try to parse it as double
    final value = double.tryParse(raw.replaceAll(',', ''));
    if (value == null) return raw;

    if (value % 1 == 0) {
      return value.toInt().toString();
    } else {
      return value.toStringAsFixed(2);
    }
  }
}


