import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';
import '../add_product_screen.dart';

class SaleInvoiceScreen extends StatefulWidget {
  const SaleInvoiceScreen({super.key});

  @override
  _SaleInvoiceScreenState createState() => _SaleInvoiceScreenState();
}

class _SaleInvoiceScreenState extends State<SaleInvoiceScreen> {
  int selectedIndex = 0;

  final List<String> categories = [
    'All',
    'Food',
    'Drink',
    'Cloth',
    'Sweets',
    'Flowers',
  ];

  final Map<String, List<Product>> allItems = {
    'All': [
      Product(
        name: 'Tomato',
        count: 0,
        mrp: 20,
        image: 'https://cdn.moglix.com/p/0m0AB951nIwtm-xxlarge.jpg',
      ),
      Product(
        name: 'Onion',
        count: 0,
        mrp: 38,
        image: 'https://cdn.moglix.com/p/0m0AB951nIwtm-xxlarge.jpg',
      ),
      Product(
        name: 'Bun',
        count: 0,
        mrp: 16,
        image: 'https://cdn.moglix.com/p/0m0AB951nIwtm-xxlarge.jpg',
      ),
      Product(
        name: 'Pot',
        count: 0,
        mrp: 41,
        image: 'https://cdn.moglix.com/p/0m0AB951nIwtm-xxlarge.jpg',
      ),
      Product(
        name: 'Pot',
        count: 0,
        mrp: 41,
        image: 'https://cdn.moglix.com/p/0m0AB951nIwtm-xxlarge.jpg',
      ),
    ],
    'Food': [],
    'Drink': [],
    'Cloth': [],
    'Sweets': [],
    'Flowers': [],
  };

  @override
  Widget build(BuildContext context) {
    final selectedCategory = categories[selectedIndex];
    final List<Product> items = selectedCategory == 'All'
        ? allItems['All']!
        : allItems[selectedCategory]!;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.deepPurple,
        title: const Text(
          'Sale | Invoice',
          style: TextStyle(color: Colors.white),
        ),
        leading: const BackButton(color: Colors.white),
        centerTitle: true,
      ),
      body: Column(
        children: [
          const SizedBox(height: 10),
          Align(
            alignment: Alignment.centerRight,
            child: InkWell(
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => AddProductScreen()),
                );
              },
              child: Container(
                margin: const EdgeInsets.only(right: 16),
                padding:
                const EdgeInsets.symmetric(horizontal: 16, vertical: 3),
                decoration: BoxDecoration(
                  color: Colors.deepPurpleAccent.shade100,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: Colors.deepPurpleAccent,
                    width: 1.5,
                  ),
                ),
                child: const Text(
                  '+ Item',
                  style: TextStyle(color: Colors.white, fontSize: 14),
                ),
              ),
            ),
          ),
          Expanded(
            child: Row(
              children: [
                Container(
                  width: 70,
                  color: Colors.grey[200],
                  child: ListView.builder(
                    itemCount: categories.length,
                    itemBuilder: (context, index) {
                      return GestureDetector(
                        onTap: () => setState(() => selectedIndex = index),
                        child: Container(
                          height: 20,
                          color: selectedIndex == index
                              ? Colors.green[100]
                              : Colors.transparent,
                          padding: const EdgeInsets.symmetric(vertical:0),
                          child: Center(
                            child: Text(
                              categories[index],
                              textAlign: TextAlign.center,
                              style: TextStyle(fontSize: 10,color: Colors.black),
                              maxLines: 1,
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 6),
                    child: GridView.builder(
                      itemCount: items.length,
                      gridDelegate:
                      const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 3,
                        crossAxisSpacing: 5,
                        mainAxisSpacing: 10,
                        childAspectRatio: 0.55, // Adjust the aspect ratio to make the cards smaller
                      ),
                      itemBuilder: (context, index) {
                        return ProductCard(product: items[index]);
                      },
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class Product {
  final String name;
  final double count;
  final double mrp;
  final String image;

  Product({
    required this.name,
    required this.count,
    required this.mrp,
    required this.image,
  });
}

// class ProductCard extends StatelessWidget {
//   final Product product;
//
//   const ProductCard({super.key, required this.product});
//
//   @override
//   Widget build(BuildContext context) {
//     final screenWidth = MediaQuery.of(context).size.width;
//
//     return SizedBox(
//       child: Stack(
//         children: [
//           Container(
//             color: Colors.grey.shade100,
//             child: Padding(
//               padding: const EdgeInsets.all(5),
//               child: Column(
//                 children: [
//                   Image.network(
//                     product.image,
//                     width: screenWidth * 0.22,
//                     height: screenWidth * 0.20,
//                     fit: BoxFit.cover,
//                   ),
//                   const SizedBox(height: 4),
//                   Text(
//                     product.name,
//                     textAlign: TextAlign.center,
//                     style: const TextStyle(fontSize: 12,fontWeight: FontWeight.bold),
//                   ),
//                   const Spacer(),
//                   Row(
//                     mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                     children: [
//                       Container(
//                         height: 20,
//                         width: 20,
//                         alignment: Alignment.center,
//                         decoration: BoxDecoration(
//                           border: Border.all(color: Colors.black),
//                           borderRadius: BorderRadius.circular(4),
//                         ),
//                         child: Text(
//                           "${product.count}",
//                           style: const TextStyle(fontSize: 10),
//                         ),
//                       ),
//                       Container(
//                         height: 20,
//                         width: 20,
//                         padding: const EdgeInsets.symmetric(horizontal: 6),
//                         alignment: Alignment.center,
//                         decoration: BoxDecoration(
//                           border: Border.all(color: Colors.black),
//                           borderRadius: BorderRadius.circular(4),
//                           // Simulate dotted border using a dashed decoration
//                         ),
//                         child: Text(
//                           "${product.mrp}",
//                           style: const TextStyle(
//                             fontSize: 10,
//                             color: Colors.grey,
//                           ),
//                         ),
//                       ),
//                     ],
//                   ),
//                 ],
//               ),
//             ),
//           ),
//           Positioned(
//             top: 0,
//             right: 0,
//             child: Material(
//               elevation: 3,
//               shape: RoundedRectangleBorder(
//                 borderRadius: BorderRadius.circular(6),
//               ),
//               color: Colors.red,
//               child: InkWell(
//                 borderRadius: BorderRadius.circular(6),
//                 onTap: () {
//                   // Add delete/remove action here if needed
//                 },
//                 child: const SizedBox(
//                   height: 20,
//                   width: 20,
//                   child: Icon(
//                     Icons.close,
//                     size: 14,
//                     color: Colors.white,
//                   ),
//                 ),
//               ),
//             ),
//           ),
//         ]
//       ),
//     );
//   }
// }
class ProductCard extends StatefulWidget {
  final Product product;

  const ProductCard({super.key, required this.product});

  @override
  State<ProductCard> createState() => _ProductCardState();
}

class _ProductCardState extends State<ProductCard> {
  int count = 0;
  final AudioPlayer _player = AudioPlayer();

  Future<void> _incrementCount() async {
    await _playTapSound();
    setState(() {
      count++;
    });
  }

  void _resetCount() {
    setState(() {
      count = 0;
    });
  }
  Future<void> _playTapSound() async {
    try {
      await _player.play(AssetSource('lib/assets/tape.aac'));
    } catch (e) {
      debugPrint("Error playing sound: $e");
    }
  }
  @override
  void dispose() {
    _player.dispose();
    super.dispose();
  }


  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final bool showCross = count > 0;

    return GestureDetector(
      onTap: _incrementCount,
      child: Stack(
        children: [
          Container(
            decoration: BoxDecoration(
              color: count > 0 ? Colors.green.shade400 : Colors.grey.shade100,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Padding(
              padding: const EdgeInsets.all(5),
              child: Column(
                children: [
                  SizedBox(
                    width: screenWidth * 0.22,
                    height: screenWidth * 0.20,
                    child: Image.network(
                      widget.product.image,
                      fit: BoxFit.cover,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    widget.product.name,
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                  ),
                  const Spacer(),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Container(
                        height: 20,
                        width: 20,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          border: Border.all(color: Colors.black),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          "$count",
                          style: const TextStyle(fontSize: 10),
                        ),
                      ),
                      Container(
                        height: 20,
                        padding: const EdgeInsets.symmetric(horizontal: 6),
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          border: Border.all(color: Colors.black,),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          "${widget.product.mrp}",
                          style: const TextStyle(
                            fontSize: 10,
                            color: Colors.grey,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          if (showCross)
          Positioned(
            top: 0,
            right: 0,
            child: Material(
              elevation: 3,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(6),
              ),
              color: Colors.red,
              child: InkWell(
                borderRadius: BorderRadius.circular(6),
                onTap: _resetCount,
                child: const SizedBox(
                  height: 20,
                  width: 20,
                  child: Icon(
                    Icons.close,
                    size: 14,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          ),
//             Positioned(
//               top: 4,
//               right: 4,
//               child: Material(
//                 color: Colors.transparent,
//                 elevation: 2,
//                 child: InkWell(
//                   onTap: _resetCount,
//                   borderRadius: BorderRadius.circular(10),
//                   child: Container(
//                     decoration: BoxDecoration(
//                       color: Colors.red,
//                       borderRadius: BorderRadius.circular(10),
//                     ),
//                     padding: const EdgeInsets.all(2),
//                     child: const Icon(
//                       Icons.close,
//                       size: 12,
//                       color: Colors.white,
//                     ),
//                   ),
//                 ),
//               ),
//             ),
        ],
      ),
    );
  }
}
