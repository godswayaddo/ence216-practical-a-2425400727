import 'package:flutter/material.dart';

void main() => runApp(const CampusCafeApp());

class CampusCafeApp extends StatelessWidget {
  const CampusCafeApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'CampusCafé',
      theme: ThemeData(
        colorSchemeSeed: const Color(0xFF002060),
        useMaterial3: true,
      ),
      home: const OrderPage(),
    );
  }
}

// Step 3 — Menu Model
class MenuItem {
  final String name;
  final double price; // in GHS
  const MenuItem(this.name, this.price);
}

const menu = [
  MenuItem('Jollof Rice & Chicken', 35.00),
  MenuItem('Waakye Special', 30.00),
  MenuItem('Banku & Tilapia', 45.00),
  MenuItem('Meat Pie', 12.00),
  MenuItem('Sobolo (500 ml)', 8.00),
];

// Step 4 & 5 — Stateful Order Page
class OrderPage extends StatefulWidget {
  const OrderPage({super.key});

  @override
  State<OrderPage> createState() => _OrderPageState();
}

class _OrderPageState extends State<OrderPage> {
  // THE STATE: quantity ordered for each menu index
  final Map<int, int> _qty = {};
  
  // Challenge: Search filter state
  late TextEditingController _searchController;
  String _searchQuery = "";

  @override
  void initState() {
    super.initState();
    debugPrint('OrderPage: initState() — runs ONCE');
    _searchController = TextEditingController();
    _searchController.addListener(() {
      setState(() {
        _searchQuery = _searchController.text.toLowerCase();
      });
    });
  }

  @override
  void dispose() {
    debugPrint('OrderPage: dispose() — cleaning up');
    _searchController.dispose();
    super.dispose();
  }

  // Derived state: Total Price
  double get _total {
    var sum = 0.0;
    _qty.forEach((i, q) => sum += menu[i].price * q);
    return sum;
  }

  // Challenge: Derived state for total number of items (Badge)
  int get _totalItemCount {
    var totalCount = 0;
    _qty.forEach((_, q) => totalCount += q);
    return totalCount;
  }

  void _change(int index, int delta) {
    setState(() {
      final next = (_qty[index] ?? 0) + delta;
      if (next <= 0) {
        _qty.remove(index); // never below zero
      } else {
        _qty[index] = next;
      }
    });
  }

  // Step 6 — Clear order with confirmation
  Future<void> _clearOrder() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Clear order?'),
        content: const Text('All quantities will reset to zero.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Cancel')),
          FilledButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Clear')),
        ],
      ),
    );

    if (confirmed == true && mounted) {
      setState(() => _qty.clear());
      
      // Challenge: SnackBar feedback
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Order cleared'),
          duration: Duration(seconds: 2),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    debugPrint('OrderPage: build() — drawing UI');

    return Scaffold(
      appBar: AppBar(
        title: const Text('CampusCafé — New Order'),
        actions: [
          // Challenge: Order Badge
          Padding(
            padding: const EdgeInsets.only(right: 8.0),
            child: Badge(
              label: Text('$_totalItemCount'),
              isLabelVisible: _totalItemCount > 0,
              child: const Icon(Icons.shopping_cart),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.delete_sweep),
            tooltip: 'Clear order',
            onPressed: _qty.isEmpty ? null : _clearOrder,
          ),
        ],
      ),
      body: Column(
        children: [
          // Challenge: Search Filter TextField
          Padding(
            padding: const EdgeInsets.all(12.0),
            child: TextField(
              controller: _searchController,
              decoration: const InputDecoration(
                labelText: 'Search menu...',
                prefixIcon: Icon(Icons.search),
                border: OutlineInputBorder(),
              ),
            ),
          ),
          Expanded(
            child: ListView.separated(
              itemCount: menu.length,
              separatorBuilder: (_, __) => const Divider(height: 1),
              itemBuilder: (context, i) {
                final item = menu[i];
                
                // Challenge: Filter logic
                if (_searchQuery.isNotEmpty && !item.name.toLowerCase().contains(_searchQuery)) {
                  return const SizedBox.shrink(); 
                }

                final q = _qty[i] ?? 0;
                return ListTile(
                  title: Text(item.name),
                  subtitle: Text('GHS ${item.price.toStringAsFixed(2)}'),
                  // Challenge: Refactored Extracted Stepper Widget
                  trailing: QuantityStepper(
                    quantity: q,
                    onIncrement: () => _change(i, 1),
                    onDecrement: () => _change(i, -1),
                  ),
                );
              },
            ),
          ),
        ],
      ),
      bottomNavigationBar: BottomAppBar(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('TOTAL', style: TextStyle(fontWeight: FontWeight.bold)),
              Text('GHS ${_total.toStringAsFixed(2)}',
                  style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            ],
          ),
        ),
      ),
    );
  }
}

// Challenge: Refactored Quantity Stepper Widget
// Note: This widget can be completely stateless because it does not manage or persist 
// its own internal state; instead, it purely displays data passed down by its parent (quantity)
// and forwards interaction events upward through callbacks (onIncrement, onDecrement).
class QuantityStepper extends StatelessWidget {
  final int quantity;
  final VoidCallback onIncrement;
  final VoidCallback onDecrement;

  const QuantityStepper({
    super.key,
    required this.quantity,
    required this.onIncrement,
    required this.onDecrement,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        IconButton(
          icon: const Icon(Icons.remove_circle_outline),
          onPressed: quantity == 0 ? null : onDecrement,
        ),
        SizedBox(
          width: 28,
          child: Text(
            '$quantity',
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
        ),
        IconButton(
          icon: const Icon(Icons.add_circle_outline),
          onPressed: onIncrement,
        ),
      ],
    );
  }
}