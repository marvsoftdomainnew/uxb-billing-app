import 'package:flutter/material.dart';

import 'add_product_screen.dart';

class InventoryScreen extends StatefulWidget {
  const InventoryScreen({super.key});

  @override
  State<InventoryScreen> createState() => _InventoryScreenState();
}

class _InventoryScreenState extends State<InventoryScreen> with SingleTickerProviderStateMixin {
  bool _showSearch = false;
  final TextEditingController _searchController = TextEditingController();
  late TabController _tabController;
  int _selectedTabIndex = 0;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _tabController.addListener(() {
      if (_tabController.indexIsChanging == false) {
        setState(() {
          _selectedTabIndex = _tabController.index;
        });
      }
    });
  }
  @override
  void dispose() {
    _tabController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          leading: const BackButton(),
          title: _showSearch
              ? Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(8),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: TextField(
              controller: _searchController,
              decoration: const InputDecoration(
                hintText: 'Search...',
                hintStyle: TextStyle(color: Colors.black54),
                border: InputBorder.none,
              ),
              style: const TextStyle(color: Colors.black, fontSize: 18),
            ),
          )
              : const Text("Inventory"),
          actions: [
            IconButton(
              icon: const Icon(Icons.search),
              onPressed: () {
                setState(() {
                  _showSearch = !_showSearch;
                });
              },
            ),
            const SizedBox(width: 16),
          ],
          bottom: TabBar(
            controller: _tabController,
            indicatorSize: TabBarIndicatorSize.tab,
            indicatorPadding: EdgeInsets.symmetric(vertical: 2),
            tabs: const [
              Tab(text: "INVENTORY (5)"),
              Tab(text: "CATEGORIES"),
            ],
            indicator: BoxDecoration(
              color: Colors.deepPurple,
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(8),
                topRight: Radius.circular(8),
                // bottomLeft: Radius.circular(8),
                // bottomRight: Radius.circular(8)
              ),
            ),
            labelColor: Colors.white,
            unselectedLabelColor: Colors.deepPurple,
            unselectedLabelStyle: const TextStyle(fontWeight: FontWeight.w600),
            labelStyle: const TextStyle(fontWeight: FontWeight.bold),
          ),
          backgroundColor: Colors.white,
          foregroundColor: Colors.deepPurple,
        ),
        body: Stack(
          children: [
            TabBarView(
              controller: _tabController,
              children: [
                InventoryTab(),
                CategoryTab(),
              ],
            ),
            Positioned(
              bottom: 20,
              right: 16,
              child: Container(
                padding:
                const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                decoration: BoxDecoration(
                  color: Colors.deepPurpleAccent,
                  borderRadius: BorderRadius.circular(10),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.deepPurpleAccent.withOpacity(0.5),
                      blurRadius: 6,
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),
                child: InkWell(
                  borderRadius: BorderRadius.circular(30),
                  onTap: () {
                    if (_selectedTabIndex == 0) {
                      // Navigate to AddProductScreen
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => const AddProductScreen()),
                      );
                    } else {
                      // Show AddCategory bottom sheet
                      showModalBottomSheet(
                        context: context,
                        isScrollControlled: true,
                        shape: const RoundedRectangleBorder(
                          borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
                        ),
                        builder: (_) => const AddCategoryBottomSheet(),
                      );
                    }
                  },
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.add, color: Colors.white),
                      const SizedBox(width: 6),
                      Text(
                        _selectedTabIndex == 0 ? "NEW ITEM" : "NEW CATEGORY",
                        style: const TextStyle(
                          fontSize: 16,
                          color: Colors.white,
                          fontWeight: FontWeight.normal,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
class AddCategoryBottomSheet extends StatelessWidget {
  const AddCategoryBottomSheet({super.key});

  @override
  Widget build(BuildContext context) {
    final TextEditingController _controller = TextEditingController();

    return Padding(
      padding: EdgeInsets.only(
        left: 0,
        right: 0,
        bottom: MediaQuery.of(context).viewInsets.bottom + 16,
        top: 16,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text(
            'Add New Item Category',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 10),
          Container(height: 1,color: Colors.grey,width: double.infinity,),
          const SizedBox(height: 50),
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(left: 25),
                  child: TextField(
                    controller: _controller,
                    decoration: InputDecoration(
                      hintText: "Category name",
                      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 20),
              const Icon(Icons.mic, color: Colors.deepPurple),
              const SizedBox(width: 25),
            ],
          ),
          const SizedBox(height: 80),
          Padding(
            padding: const EdgeInsets.only(right: 35),
            child: Align(
              alignment: Alignment.bottomRight,
              child: SizedBox(
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 10,horizontal: 20),
                    backgroundColor: Colors.deepPurple,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(100),
                    ),
                  ),
                  onPressed: () {
                    Navigator.pop(context);
                    // Save logic here
                  },
                  child: const Text(
                    "SAVE",
                    style: TextStyle(color: Colors.white, fontSize: 14),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class InventoryTab extends StatelessWidget {
  const InventoryTab({super.key});

  @override
  Widget build(BuildContext context) {
    final List<Map<String, dynamic>> items = [
      {
        'name': 'Eû',
        'price': '₹12594655',
        'stock': 0,
        'images': 'https://cdn.moglix.com/p/0m0AB951nIwtm-xxlarge.jpg',
      },
      {
        'name': 'Ghh',
        'price': '₹88',
        'stock': 0,
        'images': 'https://cdn.moglix.com/p/0m0AB951nIwtm-xxlarge.jpg',
      },
      {
        'name': 'Samosa',
        'price': '₹15',
        'stock': -23,
        'images': 'https://cdn.moglix.com/p/0m0AB951nIwtm-xxlarge.jpg',
      },
      {
        'name': 'St',
        'price': '₹12',
        'stock': 0,
        'images': 'https://cdn.moglix.com/p/0m0AB951nIwtm-xxlarge.jpg',
      },
      {
        'name': 'Ud',
        'price': '₹16',
        'stock': 0,
        'images': 'https://cdn.moglix.com/p/0m0AB951nIwtm-xxlarge.jpg',
      },
    ];

    return ListView.builder(
      itemCount: items.length,
      padding: const EdgeInsets.only(bottom: 80),
      itemBuilder: (context, index) {
        final item = items[index];
        return Card(
          shape: RoundedRectangleBorder(
            side: BorderSide(color: Colors.black.withOpacity(0.3)),
            borderRadius: BorderRadius.circular(8),
          ),
          margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 80,
                height: 100,
                decoration: BoxDecoration(
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(8),
                    bottomLeft: Radius.circular(8),
                  ),
                  image: DecorationImage(
                    image: NetworkImage(item['images']),
                    fit: BoxFit.cover,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 12.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item['name'],
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      // const SizedBox(height: 4),
                      Text(
                        item['price'],
                        style: const TextStyle(
                          fontSize: 12,
                          color: Colors.blue,
                        ),
                      ),
                      // const SizedBox(height: 4),
                      Text(
                        'Current Stock: ${item['stock']}',
                        style: const TextStyle(
                          color: Colors.red,
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      // const SizedBox(height: 8),
                      Align(
                        alignment: Alignment.centerRight,
                        child: Container(
                          margin: EdgeInsets.only(right: 16),
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 3),
                          decoration: BoxDecoration(
                            // color: Colors.deepPurpleAccent.shade100,
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(color: Colors.deepPurpleAccent, width: 1),
                          ),
                          child: const Text(
                            'Adjust Stock',
                            style: TextStyle(color: Colors.black, fontSize: 12),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
class CategoryTab extends StatelessWidget {
  final List<Map<String, dynamic>> categories = [
    {"name": "Drink", "count": 4},
    {"name": "Food", "count": 0},
    {"name": "Veg", "count": 0},
  ];

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      padding: const EdgeInsets.all(12),
      itemCount: categories.length,
      itemBuilder: (context, index) {
        final category = categories[index];
        return Container(
          height: 30,
          margin: const EdgeInsets.symmetric(vertical: 3),
          padding: const EdgeInsets.symmetric(horizontal: 12,),
          decoration: BoxDecoration(
            border: Border.all(color: Colors.black),
            borderRadius: BorderRadius.circular(4),
          ),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  "${category['name']} (${category['count']})",
                  style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500),
                ),
              ),
              IconButton(
                icon: const Icon(Icons.edit, color: Colors.grey,size: 16,),
                onPressed: () {
                },
              ),
              IconButton(
                icon: const Icon(Icons.delete, color: Colors.red,size: 16,),
                onPressed: () {
                },
              ),
              IconButton(
                icon: const Icon(Icons.check, color: Colors.green,size: 16,),
                onPressed: () {
                },
              ),
            ],
          ),
        );
      },
    );
  }
}
