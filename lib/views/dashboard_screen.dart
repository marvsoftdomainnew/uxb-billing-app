import 'package:billing_app/views/home_screen.dart';
import 'package:billing_app/views/inventory_screen.dart';
import 'package:billing_app/views/sale%20and%20invoice/sale_invoice_screen.dart';
import 'package:billing_app/views/setting_screen.dart';
import 'package:flutter/material.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  int _selectedIndex = 0;
  String _title = "Dashboard";
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  final List<String> _titles = ["Home", "Party", "Inventory", "Settings"];

  final List<Widget> _pages = [
    HomeScreen(),
    Center(child: Text("Party Page", style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold))),
    InventoryScreen(),
    SettingsScreen(), // Your custom settings screen
  ];

  // Expansion states
  bool _saleExpanded = false;
  bool _purchaseExpanded = false;
  bool _ratingExpanded = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: _scaffoldKey,
      drawer: _selectedIndex == 0 ? _buildDrawer() : null,

      appBar: AppBar(
        backgroundColor: Colors.deepPurple,
        leading: _selectedIndex == 0 ? IconButton(
          icon: const Icon(Icons.menu,color: Colors.white,),
          onPressed: () => _scaffoldKey.currentState!.openDrawer(),
        ): null,
        centerTitle: true,
        title: Text(_titles[_selectedIndex],style: TextStyle(color: Colors.white ),),
      ),
      body:Stack(
        children: [
          _pages[_selectedIndex],
          if (_selectedIndex == 0)
            Positioned(
              bottom: 10,
              right: 100,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: Colors.deepPurpleAccent,
                  borderRadius: BorderRadius.circular(30),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.deepPurpleAccent,
                      blurRadius: 6,
                      offset: Offset(0, 3),
                    ),
                  ],
                ),
                child: InkWell(
                  borderRadius: BorderRadius.circular(30),
                  onTap: () {
                    Navigator.push(context, MaterialPageRoute(builder: (context) => const SaleInvoiceScreen()));
                  },
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: const [
                      Icon(Icons.add, color: Colors.white),
                      SizedBox(width: 2),
                      Text(
                        "Sale | Invoice",
                        style: TextStyle(
                          fontSize: 18,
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

      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        selectedItemColor: Colors.deepPurple,
        unselectedItemColor: Colors.grey,
        onTap: (index) {
          if (index == 2) {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const InventoryScreen()),
            );
          } else {
            setState(() {
              _selectedIndex = index;
            });
          }
        },
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: "Home"),
          BottomNavigationBarItem(icon: Icon(Icons.people), label: "Party"),
          BottomNavigationBarItem(
            icon: Icon(Icons.inventory),
            label: "Inventory",
          ),
          BottomNavigationBarItem(icon: Icon(Icons.settings), label: "Setting"),
        ],
      ),
    );
  }
  Drawer _buildDrawer() {
    return Drawer(
      width: 270,
      child: Column(
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            color: Colors.deepPurple,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: const [
                SizedBox(height: 20),
                CircleAvatar(
                  radius: 40,
                  backgroundColor: Colors.white,
                  child: Icon(Icons.person, size: 40, color: Colors.deepPurple),
                ),
                SizedBox(height: 10),
                Text("Menu", style: TextStyle(fontSize: 20, color: Colors.white)),
              ],
            ),
          ),
          Expanded(
            child: ListView(
              padding: EdgeInsets.zero,
              children: [
                _buildDrawerTile(Icons.dashboard, "Dashboard"),
                _buildDrawerTile(Icons.bar_chart, "Reports"),
                _buildExpansionTile(Icons.people, "Sale List", _saleExpanded, (val) {
                  setState(() => _saleExpanded = val);
                }),
                _buildExpansionTile(Icons.inventory, "Purchase List", _purchaseExpanded, (val) {
                  setState(() => _purchaseExpanded = val);
                }),
                _buildDrawerTile(Icons.inventory_2, "Estimate List"),
                _buildDrawerTile(Icons.currency_rupee, "Money List"),
                _buildDrawerTile(Icons.notifications_active, "Money Out List"),
                _buildExpansionTile(Icons.feedback, "Ratings & Feedback", _ratingExpanded, (val) {
                  setState(() => _ratingExpanded = val);
                }),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDrawerTile(IconData icon, String label) {
    return ListTile(leading: Icon(icon), title: Text(label), onTap: () {});
  }

  Widget _buildExpansionTile(
    IconData icon,
    String label,
    bool expanded,
    ValueChanged<bool> onExpansionChanged,
  ) {
    return ExpansionTile(
      leading: Icon(icon),
      title: Text(label),
      trailing: Icon(
        expanded ? Icons.keyboard_arrow_up : Icons.keyboard_arrow_down,
      ),
      children: const [
        ListTile(title: Text("Sub Item 1")),
        ListTile(title: Text("Sub Item 2")),
      ],
      onExpansionChanged: onExpansionChanged,
    );
  }
}
