import 'package:flutter/material.dart';
import '../models/product_model.dart';
import '../services/product_service.dart';

class BuyerDashboard extends StatefulWidget {
  const BuyerDashboard({super.key});

  @override
  State<BuyerDashboard> createState() => _BuyerDashboardState();
}

class _BuyerDashboardState extends State<BuyerDashboard> {
  final ProductService _service = ProductService();
  String _search = '';
  String? _categoryFilter;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Buyer Dashboard 🛒'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () => setState(() {}),
          ),
        ],
      ),
      body: Column(
        children: [
          // 🔍 Search bar
          Padding(
            padding: const EdgeInsets.all(10),
            child: TextField(
              decoration: const InputDecoration(
                prefixIcon: Icon(Icons.search),
                labelText: 'Search product...',
                border: OutlineInputBorder(),
              ),
              onChanged: (v) => setState(() => _search = v.toLowerCase()),
            ),
          ),

          // 🏷️ Category filter dropdown
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10),
            child: DropdownButtonFormField<String>(
              value: _categoryFilter,
              decoration: const InputDecoration(
                labelText: 'Filter by Category',
                border: OutlineInputBorder(),
              ),
              items: const [
                DropdownMenuItem(value: null, child: Text('All')),
                DropdownMenuItem(
                    value: 'Vegetables', child: Text('Vegetables')),
                DropdownMenuItem(value: 'Fruits', child: Text('Fruits')),
                DropdownMenuItem(value: 'Livestock', child: Text('Livestock')),
              ],
              onChanged: (v) => setState(() => _categoryFilter = v),
            ),
          ),
          const SizedBox(height: 10),

          // 🌾 Product Grid
          Expanded(
            child: StreamBuilder<List<Product>>(
              stream: _service.streamProducts(category: _categoryFilter),
              builder: (context, snapshot) {
                if (!snapshot.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }

                final products = snapshot.data!
                    .where((p) =>
                        p.name.toLowerCase().contains(_search) ||
                        p.description.toLowerCase().contains(_search))
                    .toList();

                if (products.isEmpty) {
                  return const Center(child: Text('No products found.'));
                }

                return GridView.builder(
                  padding: const EdgeInsets.all(10),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    childAspectRatio: 0.8,
                    crossAxisSpacing: 8,
                    mainAxisSpacing: 8,
                  ),
                  itemCount: products.length,
                  itemBuilder: (context, i) {
                    final p = products[i];
                    return GestureDetector(
                      onTap: () => _showProductDialog(p),
                      child: Card(
                        elevation: 3,
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12)),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Expanded(
                              child: ClipRRect(
                                borderRadius: const BorderRadius.vertical(
                                    top: Radius.circular(12)),
                                child: Image.network(
                                  p.imageUrl,
                                  fit: BoxFit.cover,
                                  errorBuilder: (c, e, s) => const Icon(
                                    Icons.image_not_supported,
                                    size: 80,
                                  ),
                                ),
                              ),
                            ),
                            Padding(
                              padding: const EdgeInsets.all(8.0),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    p.name,
                                    style: const TextStyle(
                                        fontWeight: FontWeight.bold),
                                  ),
                                  Text('₱${p.unitPrice.toStringAsFixed(2)}'),
                                  Text(p.category,
                                      style: const TextStyle(
                                          color: Colors.grey, fontSize: 12)),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  // 💬 Show details and inquire
  void _showProductDialog(Product p) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(p.name),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Image.network(p.imageUrl, height: 150, fit: BoxFit.cover),
            const SizedBox(height: 10),
            Text(p.description),
            const SizedBox(height: 10),
            Text('Price: ₱${p.unitPrice.toStringAsFixed(2)}'),
            Text('Available: ${p.stockQty} units'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
          ElevatedButton.icon(
            icon: const Icon(Icons.chat),
            onPressed: () {
              Navigator.pop(context);
              _showInquiryForm(p);
            },
            label: const Text('Inquire'),
          ),
        ],
      ),
    );
  }

  // 📩 Simple inquiry form popup
  void _showInquiryForm(Product p) {
    final ctrl = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Inquire about ${p.name}'),
        content: TextField(
          controller: ctrl,
          decoration:
              const InputDecoration(labelText: 'Your message to supplier'),
          maxLines: 3,
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () {
              // You can later save to Firestore: 'inquiries' collection
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Inquiry sent successfully!')),
              );
              Navigator.pop(context);
            },
            child: const Text('Send Inquiry'),
          ),
        ],
      ),
    );
  }
}
