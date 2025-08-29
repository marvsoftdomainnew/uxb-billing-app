import 'package:audioplayers/audioplayers.dart';
import 'package:auto_size_text/auto_size_text.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../constants/api_constants.dart';
import '../../../constants/app_colors.dart';
import '../../../models/responses/get_product_response.dart';

class ProductCard extends StatefulWidget {
  final Product product;
  final int count;
  final ValueChanged<int> onCountChanged;

  const ProductCard({
    super.key,
    required this.product,
    required this.count,
    required this.onCountChanged,
  });

  @override
  State<ProductCard> createState() => _ProductCardState();
}

class _ProductCardState extends State<ProductCard> {
  // ✅ Single AudioPlayer instance - reused across taps
  static AudioPlayer? _sharedPlayer;
  bool _isPlaying = false;

  @override
  void initState() {
    super.initState();
    // Initialize shared player if not already done
    _sharedPlayer ??= AudioPlayer();
  }

  @override
  void dispose() {
    // Don't dispose the shared player here - let it be managed globally
    super.dispose();
  }

  /// ✅ Optimized sound playing - no repeated initialization
  Future<void> _playTapSound() async {
    if (_isPlaying || _sharedPlayer == null) return;

    try {
      _isPlaying = true;
      await _sharedPlayer!.stop(); // Stop any current sound
      await _sharedPlayer!.play(AssetSource('sound/tap.mp3'));

      // Reset flag after a short delay
      Future.delayed(const Duration(milliseconds: 100), () {
        if (mounted) {
          _isPlaying = false;
        }
      });
    } catch (e) {
      debugPrint("Tap sound error: $e");
      _isPlaying = false;
    }
  }

  void _increment() {
    _playTapSound();
    HapticFeedback.lightImpact();
    widget.onCountChanged(widget.count + 1);
  }

  void _decrement() {
    if (widget.count > 0) {
      // _playTapSound();
      // HapticFeedback.lightImpact();
      widget.onCountChanged(widget.count - 1);
    }
  }

  void _reset() {
    // _playTapSound();
    // HapticFeedback.mediumImpact();
    widget.onCountChanged(0);
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;
    final bool showControls = widget.count > 0;

    return GestureDetector(
      onTap: _increment,
      child: Stack(
        children: [
          Container(
            decoration: BoxDecoration(
              color: widget.count > 0 ? AppColors.accentGreen : AppColors.lightGrey,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Padding(
              padding: const EdgeInsets.all(5),
              child: Column(
                children: [
                  // ✅ Product Image Container
                  Container(
                    width: screenWidth * 0.21,
                    height: screenWidth * 0.18,
                    clipBehavior: Clip.hardEdge,
                    decoration: BoxDecoration(
                      borderRadius: const BorderRadius.all(Radius.circular(10)),
                      border: Border.all(color: AppColors.borderGrey),
                    ),
                    child: _buildProductImage(),
                  ),

                  SizedBox(height: screenHeight * 0.001),

                  // ✅ Product Name with Unit
                  Expanded(
                    child: AutoSizeText(
                      widget.product.unit != null && widget.product.unit!.isNotEmpty
                          ? '${widget.product.name ?? 'N/A'} (${widget.product.unit})'
                          : widget.product.name ?? 'N/A',
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                      ),
                      maxLines: 3,
                      minFontSize: 7,
                      stepGranularity: 0.5,
                      wrapWords: true,
                    ),
                  ),

                  // ✅ Count and Price Row
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      _buildCountBox(context),
                      _buildPriceBox(context),
                    ],
                  ),
                ],
              ),
            ),
          ),
          // ✅ Control Buttons (only show when count > 0)
          if (showControls) _buildCrossButton(),
          if (showControls) _buildDecrementButton(),
        ],
      ),
    );
  }

  /// ✅ Optimized image loading with better error handling
  Widget _buildProductImage() {
    if (widget.product.image != null && widget.product.image!.isNotEmpty) {
      return FadeInImage.assetNetwork(
        placeholder: 'lib/assets/images/placeholder.png',
        image: '${ApiConstants.ImageBaseUrl}/${widget.product.image}',
        fit: BoxFit.cover,
        fadeInDuration: const Duration(milliseconds: 300),
        fadeOutDuration: const Duration(milliseconds: 100),
        imageErrorBuilder: (context, error, stackTrace) {
          return Image.asset(
            'lib/assets/images/placeholder.png',
            fit: BoxFit.cover,
          );
        },
      );
    } else {
      return Image.asset(
        'lib/assets/images/placeholder.png',
        fit: BoxFit.cover,
      );
    }
  }

  Widget _buildCountBox(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final fontSize = screenWidth * 0.025;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 3, vertical: 2),
      alignment: Alignment.center,
      decoration: _boxDecoration(),
      constraints: const BoxConstraints(minHeight: 20, minWidth: 20),
      child: Text(
        '${widget.count}',
        style: TextStyle(
          fontSize: fontSize,
          fontWeight: FontWeight.w600,
        ),
        textAlign: TextAlign.center,
      ),
    );
  }

  Widget _buildPriceBox(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final fontSize = screenWidth * 0.025;

    // ✅ Optimized price parsing
    String priceText = widget.product.price ?? 'N/A';
    final parsedPrice = double.tryParse(priceText);
    if (parsedPrice != null) {
      priceText = parsedPrice.toStringAsFixed(1);
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 3, vertical: 2),
      alignment: Alignment.center,
      decoration: _boxDecoration(),
      constraints: const BoxConstraints(minHeight: 20, minWidth: 20),
      child: Text(
        priceText,
        style: TextStyle(
          fontSize: fontSize,
          color: AppColors.black,
          fontWeight: FontWeight.w500,
        ),
        textAlign: TextAlign.center,
      ),
    );
  }

  Widget _buildCrossButton() => Positioned(
    top: 2,
    right: 2,
    child: Material(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
      color: AppColors.alertRed,
      child: InkWell(
        borderRadius: BorderRadius.circular(6),
        onTap: _reset,
        child: const SizedBox(
          height: 22,
          width: 22,
          child: Icon(Icons.close, size: 12, color: AppColors.white),
        ),
      ),
    ),
  );

  Widget _buildDecrementButton() => Positioned(
    top: 2,
    left: 2,
    child: Material(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
      color: AppColors.primary,
      child: InkWell(
        borderRadius: BorderRadius.circular(6),
        onTap: _decrement,
        child: const SizedBox(
          height: 22,
          width: 22,
          child: Icon(Icons.remove, size: 12, color: AppColors.white),
        ),
      ),
    ),
  );

  BoxDecoration _boxDecoration() => BoxDecoration(
    color: AppColors.white,
    border: Border.all(color: AppColors.borderGrey),
    borderRadius: BorderRadius.circular(4),
  );

  // ✅ Global cleanup method (call this from main app disposal)
  static void disposeSharedPlayer() {
    _sharedPlayer?.dispose();
    _sharedPlayer = null;
  }
}