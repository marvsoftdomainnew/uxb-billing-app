import 'package:audioplayers/audioplayers.dart';
import 'package:auto_size_text/auto_size_text.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../constants/api_constants.dart';
import '../../../constants/app_colors.dart';
import '../../../models/responses/get_product_response.dart';

class ProductCard extends StatefulWidget {
  final Product product;
  final ValueChanged<double> onPriceChanged;

  const ProductCard({super.key, required this.product, required this.onPriceChanged,});

  @override
  State<ProductCard> createState() => _ProductCardState();
}

class _ProductCardState extends State<ProductCard> {
  final AudioPlayer _audioPlayer = AudioPlayer();

  int count = 0;
  @override
  void initState() {
    super.initState();
    AudioPlayer().setSource(AssetSource('sound/tap.mp3'));
  }

  Future<void> _playSound() async {
    try {
      final player = AudioPlayer();
      await player.play(AssetSource('sound/tap.mp3'));
      Future.delayed(const Duration(milliseconds: 300), () {
        player.dispose();
      });
    } catch (e) {
      debugPrint("Audio play error: $e");
    }
  }


  void _playSystemTapFeedback() {
    HapticFeedback.lightImpact();
  }

  Future<void> _incrementCount() async {
    await _playSound();
    setState(() => count++);
    _notifyTotalChange();
    _playSystemTapFeedback();
  }

  void _resetCount() {
    setState(() => count = 0);
    _notifyTotalChange();
  }

  void _notifyTotalChange() {
    final price = double.tryParse(widget.product.price ?? '0') ?? 0;
    widget.onPriceChanged(count * price);
  }



  @override
  void dispose() {
    _audioPlayer.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;
    final bool showCross = count > 0;

    return GestureDetector(
      onTap: _incrementCount,
      child: Stack(
        children: [
          Container(
            decoration: BoxDecoration(
              color: count > 0 ? AppColors.accentGreen : AppColors.lightGrey,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Padding(
              padding: const EdgeInsets.all(5),
              child: Column(
                children: [
                  Container(
                    width: screenWidth * 0.21,
                    height: screenWidth * 0.18,
                    clipBehavior: Clip.hardEdge,
                    decoration: BoxDecoration(
                      borderRadius: const BorderRadius.all(Radius.circular(10)),
                      border: Border.all(color: AppColors.borderGrey),
                    ),
                    child: widget.product.image != null
                        ? FadeInImage.assetNetwork(
                      placeholder: 'lib/assets/images/placeholder.png', // Make sure this asset exists
                      image: '${ApiConstants.ImageBaseUrl}/${widget.product.image}',
                      fit: BoxFit.cover,
                      imageErrorBuilder: (context, error, stackTrace) {
                        return Image.asset(
                          'lib/assets/images/placeholder.png',
                          fit: BoxFit.cover,
                        );
                      },
                    )
                        : Image.asset(
                      'lib/assets/images/placeholder.png',
                      fit: BoxFit.cover,
                    ),
                  ),
                  SizedBox(height: screenHeight * 0.0010),
                  AutoSizeText(
                    widget.product.unit != null && widget.product.unit!.isNotEmpty
                        ? '${widget.product.name ?? 'N/A'} (${widget.product.unit})'
                        : widget.product.name ?? 'N/A',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                    ),
                    maxLines: 4, // You can increase if needed
                    minFontSize: 6, // Minimum font size to shrink down to
                    stepGranularity: 0.5, // Smooth font size steps
                    wrapWords: true, // Allows wrapping mid-word if needed
                  ),
                  const Spacer(),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [_buildCountBox(), _buildPriceBox()],
                  ),
                ],
              ),
            ),
          ),
          if (showCross) _buildCrossButton(),
          if (showCross) _buildDecrementButton(),
        ],
      ),
    );
  }

  Widget _buildCountBox() {
    final screenWidth = MediaQuery.of(context).size.width;
    final fontSize = screenWidth * 0.025;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 3, vertical: 2),
      alignment: Alignment.center,
      decoration: _boxDecoration(),
      constraints: const BoxConstraints(minHeight: 20, minWidth: 20),
      child: Text(
        _splitValue('$count'),
        style: TextStyle(fontSize: fontSize),
        textAlign: TextAlign.center,
      ),
    );
  }

  String _splitValue(String value) {
    if (value.length <= 6) return value;
    return '${value.substring(0, 6)}\n${value.substring(6)}';
  }

  Widget _buildPriceBox() {
    final screenWidth = MediaQuery.of(context).size.width;
    final fontSize = screenWidth * 0.025;
    // Format price: one digit after decimal
    String priceText = widget.product.price ?? 'N/A';
    final parsedPrice = double.tryParse(priceText);
    if (parsedPrice != null) {
      priceText = parsedPrice.toStringAsFixed(1);
    } else {
      priceText = 'N/A';
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 3, vertical: 2),
      alignment: Alignment.center,
      decoration: _boxDecoration(),
      constraints: const BoxConstraints(minHeight: 20,minWidth: 20),
      child: Text(
        _splitValue(priceText), // Custom logic to wrap if more than 6 digits
        style: TextStyle(fontSize: fontSize, color: AppColors.black),
        textAlign: TextAlign.center,
      ),
    );
  }

  Widget _buildCrossButton() => Positioned(
    top: 0,
    right: 0,
    child: Material(
      elevation: 3,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
      color: AppColors.alertRed,
      child: InkWell(
        borderRadius: BorderRadius.circular(6),
        onTap: _resetCount,
        child: const SizedBox(
          height: 25,
          width: 25,
          child: Icon(Icons.close, size: 14, color: AppColors.white),
        ),
      ),
    ),
  );

  Widget _buildDecrementButton() => Positioned(
    top: 0,
    left: 0,
    child: Material(
      elevation: 3,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
      color: AppColors.primary,
      child: InkWell(
        borderRadius: BorderRadius.circular(6),
        onTap: () {
          if (count > 0) {
            setState(() => count--);
            _notifyTotalChange();
          }
        },
        child: const SizedBox(
          height: 25,
          width: 25,
          child: Icon(Icons.remove, size: 14, color: AppColors.white),
        ),
      ),
    ),
  );

  BoxDecoration _boxDecoration() => BoxDecoration(
    color: AppColors.white,
    border: Border.all(color: AppColors.borderGrey),
    borderRadius: BorderRadius.circular(4),
  );
}
