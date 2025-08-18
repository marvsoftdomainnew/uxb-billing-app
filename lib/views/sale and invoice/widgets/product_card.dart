import 'package:audioplayers/audioplayers.dart';
import 'package:auto_size_text/auto_size_text.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../constants/api_constants.dart';
import '../../../constants/app_colors.dart';
import '../../../models/responses/get_product_response.dart';

import 'package:auto_size_text/auto_size_text.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../constants/api_constants.dart';
import '../../../constants/app_colors.dart';
import '../../../models/responses/get_product_response.dart';

// class ProductCard extends StatelessWidget {
//   final Product product;
//   final int count; // ✅ count comes from parent
//   final ValueChanged<int> onCountChanged;
//
//   const ProductCard({
//     super.key,
//     required this.product,
//     required this.count,
//     required this.onCountChanged,
//   });
//
//   void _increment() {
//     HapticFeedback.lightImpact();
//     onCountChanged(count + 1);
//   }
//
//   void _decrement() {
//     if (count > 0) {
//       HapticFeedback.lightImpact();
//       onCountChanged(count - 1);
//     }
//   }
//
//   void _reset() {
//     HapticFeedback.mediumImpact();
//     onCountChanged(0);
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     final screenWidth = MediaQuery.of(context).size.width;
//     final screenHeight = MediaQuery.of(context).size.height;
//     final bool showCross = count > 0;
//
//     return GestureDetector(
//       onTap: _increment,
//       child: Stack(
//         children: [
//           Container(
//             decoration: BoxDecoration(
//               color: count > 0 ? AppColors.accentGreen : AppColors.lightGrey,
//               borderRadius: BorderRadius.circular(8),
//             ),
//             child: Padding(
//               padding: const EdgeInsets.all(5),
//               child: Column(
//                 children: [
//                   Container(
//                     width: screenWidth * 0.21,
//                     height: screenWidth * 0.18,
//                     clipBehavior: Clip.hardEdge,
//                     decoration: BoxDecoration(
//                       borderRadius: const BorderRadius.all(Radius.circular(10)),
//                       border: Border.all(color: AppColors.borderGrey),
//                     ),
//                     child: product.image != null
//                         ? FadeInImage.assetNetwork(
//                       placeholder: 'lib/assets/images/placeholder.png',
//                       image: '${ApiConstants.ImageBaseUrl}/${product.image}',
//                       fit: BoxFit.cover,
//                       imageErrorBuilder: (context, error, stackTrace) {
//                         return Image.asset(
//                           'lib/assets/images/placeholder.png',
//                           fit: BoxFit.cover,
//                         );
//                       },
//                     )
//                         : Image.asset(
//                       'lib/assets/images/placeholder.png',
//                       fit: BoxFit.cover,
//                     ),
//                   ),
//                   SizedBox(height: screenHeight * 0.0010),
//                   AutoSizeText(
//                     product.unit != null && product.unit!.isNotEmpty
//                         ? '${product.name ?? 'N/A'} (${product.unit})'
//                         : product.name ?? 'N/A',
//                     textAlign: TextAlign.center,
//                     style: const TextStyle(
//                       fontSize: 10,
//                       fontWeight: FontWeight.bold,
//                     ),
//                     maxLines: 4,
//                     minFontSize: 6,
//                     stepGranularity: 0.5,
//                     wrapWords: true,
//                   ),
//                   const Spacer(),
//                   Row(
//                     mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                     children: [_buildCountBox(context), _buildPriceBox(context)],
//                   ),
//                 ],
//               ),
//             ),
//           ),
//           if (showCross) _buildCrossButton(),
//           if (showCross) _buildDecrementButton(),
//         ],
//       ),
//     );
//   }
//
//   Widget _buildCountBox(BuildContext context) {
//     final screenWidth = MediaQuery.of(context).size.width;
//     final fontSize = screenWidth * 0.025;
//     return Container(
//       padding: const EdgeInsets.symmetric(horizontal: 3, vertical: 2),
//       alignment: Alignment.center,
//       decoration: _boxDecoration(),
//       constraints: const BoxConstraints(minHeight: 20, minWidth: 20),
//       child: Text(
//         _splitValue('$count'),
//         style: TextStyle(fontSize: fontSize),
//         textAlign: TextAlign.center,
//       ),
//     );
//   }
//
//   String _splitValue(String value) {
//     if (value.length <= 6) return value;
//     return '${value.substring(0, 6)}\n${value.substring(6)}';
//   }
//
//   Widget _buildPriceBox(BuildContext context) {
//     final screenWidth = MediaQuery.of(context).size.width;
//     final fontSize = screenWidth * 0.025;
//     String priceText = product.price ?? 'N/A';
//     final parsedPrice = double.tryParse(priceText);
//     if (parsedPrice != null) {
//       priceText = parsedPrice.toStringAsFixed(1);
//     }
//
//     return Container(
//       padding: const EdgeInsets.symmetric(horizontal: 3, vertical: 2),
//       alignment: Alignment.center,
//       decoration: _boxDecoration(),
//       constraints: const BoxConstraints(minHeight: 20, minWidth: 20),
//       child: Text(
//         _splitValue(priceText),
//         style: TextStyle(fontSize: fontSize, color: AppColors.black),
//         textAlign: TextAlign.center,
//       ),
//     );
//   }
//
//   Widget _buildCrossButton() => Positioned(
//     top: 0,
//     right: 0,
//     child: Material(
//       elevation: 3,
//       shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
//       color: AppColors.alertRed,
//       child: InkWell(
//         borderRadius: BorderRadius.circular(6),
//         onTap: _reset,
//         child: const SizedBox(
//           height: 25,
//           width: 25,
//           child: Icon(Icons.close, size: 14, color: AppColors.white),
//         ),
//       ),
//     ),
//   );
//
//   Widget _buildDecrementButton() => Positioned(
//     top: 0,
//     left: 0,
//     child: Material(
//       elevation: 3,
//       shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
//       color: AppColors.primary,
//       child: InkWell(
//         borderRadius: BorderRadius.circular(6),
//         onTap: _decrement,
//         child: const SizedBox(
//           height: 25,
//           width: 25,
//           child: Icon(Icons.remove, size: 14, color: AppColors.white),
//         ),
//       ),
//     ),
//   );
//
//   BoxDecoration _boxDecoration() => BoxDecoration(
//     color: AppColors.white,
//     border: Border.all(color: AppColors.borderGrey),
//     borderRadius: BorderRadius.circular(4),
//   );
// }

class ProductCard extends StatelessWidget {
  final Product product;
  final int count; // ✅ count from parent
  final ValueChanged<int> onCountChanged;

  const ProductCard({
    super.key,
    required this.product,
    required this.count,
    required this.onCountChanged,
  });

  /// --- helpers ---
  Future<void> _playTapSound() async {
    try {
      final player = AudioPlayer();
      await player.play(AssetSource('sound/tap.mp3'));
      Future.delayed(const Duration(milliseconds: 300), () {
        player.dispose();
      });
    } catch (e) {
      debugPrint("Tap sound error: $e");
    }
  }

  void _increment() {
    _playTapSound();
    HapticFeedback.lightImpact();
    onCountChanged(count + 1);
  }

  void _decrement() {
    if (count > 0) {
      _playTapSound();
      HapticFeedback.lightImpact();
      onCountChanged(count - 1);
    }
  }

  void _reset() {
    _playTapSound();
    HapticFeedback.mediumImpact();
    onCountChanged(0);
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;
    final bool showCross = count > 0;

    return GestureDetector(
      onTap: _increment,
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
                    child: product.image != null
                        ? FadeInImage.assetNetwork(
                      placeholder: 'lib/assets/images/placeholder.png',
                      image: '${ApiConstants.ImageBaseUrl}/${product.image}',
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
                    product.unit != null && product.unit!.isNotEmpty
                        ? '${product.name ?? 'N/A'} (${product.unit})'
                        : product.name ?? 'N/A',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                    ),
                    maxLines: 4,
                    minFontSize: 6,
                    stepGranularity: 0.5,
                    wrapWords: true,
                  ),
                  const Spacer(),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [_buildCountBox(context), _buildPriceBox(context)],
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

  Widget _buildCountBox(BuildContext context) {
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

  Widget _buildPriceBox(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final fontSize = screenWidth * 0.025;
    String priceText = product.price ?? 'N/A';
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
        _splitValue(priceText),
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
        onTap: _reset,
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
        onTap: _decrement,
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