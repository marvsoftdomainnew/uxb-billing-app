import 'package:billing_app/constants/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart'; // Assuming Get is used for RxString/RxnString

class CustomDropdownField extends StatefulWidget {
  final String hintText;
  final RxnString selectedValue;
  final List<String> items;
  final RxString errorText;
  final void Function(String) onChanged;

  const CustomDropdownField({
    super.key,
    required this.hintText,
    required this.selectedValue,
    required this.items,
    required this.errorText,
    required this.onChanged,
  });

  @override
  State<CustomDropdownField> createState() => _CustomDropdownFieldState();
}

class _CustomDropdownFieldState extends State<CustomDropdownField> {
  OverlayEntry? _overlayEntry;
  ModalRoute? _observedModalRoute; // To store the ModalRoute when overlay is shown

  void _showDropdownOverlay(BuildContext context) {
    final RenderBox renderBox = context.findRenderObject() as RenderBox;
    final Offset offset = renderBox.localToGlobal(Offset.zero);
    final overlay = Overlay.of(context);

    _overlayEntry = OverlayEntry(
      builder: (_) => GestureDetector(
        behavior: HitTestBehavior.translucent,
        onTap: () => _removeDropdownOverlay(),
        child: Stack(
          children: [
            Positioned(
              left: offset.dx,
              top: offset.dy + renderBox.size.height + 5,
              width: renderBox.size.width,
              child: Material(
                elevation: 2,
                color: AppColors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                  side: const BorderSide(color: AppColors.black), // Black border
                ),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxHeight: 300),
                  child: ListView(
                    padding: EdgeInsets.zero,
                    shrinkWrap: true,
                    children: widget.items.map((item) {
                      return Padding(
                        padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 8),
                        child: Container(
                          height: 40,
                          decoration: BoxDecoration(
                            color: AppColors.extraLightGrey,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: InkWell(
                            borderRadius: BorderRadius.circular(8),
                            onTap: () {
                              widget.selectedValue.value = item;
                              widget.errorText.value = '';
                              widget.onChanged(item);
                              _removeDropdownOverlay();
                            },
                            child: Align(
                              alignment: Alignment.centerLeft,
                              child: Padding(
                                padding: const EdgeInsets.symmetric(horizontal: 16),
                                child: Text(
                                  item,
                                  style: const TextStyle(fontSize: 16),
                                ),
                              ),
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );

    overlay.insert(_overlayEntry!);

    // Store the ModalRoute and add the callback
    _observedModalRoute = ModalRoute.of(context);
    _observedModalRoute?.addScopedWillPopCallback(_onWillPop);
  }

  Future<bool> _onWillPop() async {
    if (_overlayEntry != null) { // Check if overlay is currently shown
      _removeDropdownOverlay(); // This will now use the stored _observedModalRoute
      return false; // Prevent the route from popping
    }
    return true; // Allow the route to pop if dropdown isn't open
  }

  void _removeDropdownOverlay() {
    if (_overlayEntry != null) { // Check if an overlay was actually shown
      if (_overlayEntry!.mounted) { // Ensure it's still in the tree before removing
        _overlayEntry!.remove();
      }
      _overlayEntry = null;

      // Use the stored _observedModalRoute to remove the callback
      _observedModalRoute?.removeScopedWillPopCallback(_onWillPop);
      _observedModalRoute = null; // Clear the stored route
    }
  }

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          GestureDetector(
            onTap: () {
              if (widget.items.isEmpty) return; // Don't show dropdown if no items
              if (_overlayEntry == null) {
                _showDropdownOverlay(context);
              } else {
                _removeDropdownOverlay();
              }
            },
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
              decoration: BoxDecoration(
                border: Border.all(color: AppColors.black),
                borderRadius: BorderRadius.circular(8),
                color: widget.items.isEmpty ? AppColors.lightGrey.withOpacity(0.5) : null, // Indicate disabled state
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded( // Added Expanded to prevent overflow with long text
                    child: Text(
                      widget.items.isEmpty
                          ? "No items" // Or a more appropriate message
                          : widget.selectedValue.value?.isNotEmpty == true
                          ? widget.selectedValue.value!
                          : widget.hintText,
                      style: TextStyle(
                        color: widget.items.isEmpty || widget.selectedValue.value?.isNotEmpty == true
                            ? AppColors.black
                            : AppColors.hintTextGrey,
                        fontSize: 16,
                      ),
                      overflow: TextOverflow.ellipsis, // Handle long text
                    ),
                  ),
                  Icon(
                    Icons.arrow_drop_down,
                    color: widget.items.isEmpty ? AppColors.hintTextGrey : AppColors.black, // Dim icon if disabled
                  ),
                ],
              ),
            ),
          ),
          if (widget.errorText.value.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 4, left: 8),
              child: Text(
                widget.errorText.value,
                style: const TextStyle(color: AppColors.alertRed, fontSize: 12),
              ),
            ),
        ],
      );
    });
  }

  @override
  void dispose() {
    // _removeDropdownOverlay will be called here.
    // It's now safe because it uses _observedModalRoute (if set)
    // rather than calling ModalRoute.of(context) directly.
    _removeDropdownOverlay();
    super.dispose();
  }
}
