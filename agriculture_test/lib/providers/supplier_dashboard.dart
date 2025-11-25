import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../models/product_model.dart';
import '../services/product_service.dart';

class SupplierDashboard extends StatefulWidget {
  final String supplierId; // 👈 pass supplier id when navigating

  const SupplierDashboard({super.key, required this.supplierId});

  @override
  State<SupplierDashboard> createState() => _SupplierDashboardState();
}

class _SupplierDashboardState extends State<SupplierDashboard> {
  final ProductService _service = ProductService();

  // form controllers
  final _nameCtrl = TextEditingController();
  final _descCtrl = TextEditingController();
  final _catCtrl = TextEditingController();
  final _priceCtrl = TextEditingController();
  final _qtyCtrl = TextEditingController();
  final _discountCtrl = TextEditingController();

  File? _imageFile;
  String? _editProductId;

  Future<void> _pickImage() async {
    final picked = await ImagePicker().pickImage(source: ImageSource.gallery);
    if (picked != null) setState(() => _imageFile = File(picked.path));
  }

  void _clearForm() {
    _nameCtrl.clear();
    _descCtrl.clear();
    _catCtrl.clear();
    _priceCtrl.clear();
    _qtyCtrl.clear();
    _discountCtrl.clear();
    setState(() {
      _imageFile = null;
      _editProductId = null;
    });
  }

  Future<void> _saveProduct() async {
    if (_nameCtrl.text.isEmpty || _priceCtrl.text.isEmpty) return;

    String imageUrl = '';
    if (_imageFile != null) {
      imageUrl = await _service.uploadImage(_imageFile!, widget.supplierId);
    }

    final product = Product(
      id: '', // Firestore will generate ID when adding
      supplierId: widget.supplierId,
      name: _nameCtrl.text.trim(),
      description: _descCtrl.text.trim(),
      category: _catCtrl.text.trim(),
      unitPrice: double.tryParse(_priceCtrl.text) ?? 0,
      stockQty: int.tryParse(_qtyCtrl.text) ?? 0,
      imageUrl: imageUrl,
      discount: double.tryParse(_discountCtrl.text) ?? 0,
    );

    if (_editProductId == null) {
      // new product
      await _service.addProduct(product);
    } else {
      // update - build update map to avoid overwriting fields you didn't change
      final updateData = {
        'name': product.name,
        'description': product.description,
        'category': product.category,
        'unitPrice': product.unitPrice,
        'stockQty': product.stockQty,
        'discount': product.discount,
        if (product.imageUrl.isNotEmpty) 'imageUrl': product.imageUrl,
        'updatedAt': FieldValue.serverTimestamp(),
      };
      await _service.updateProduct(_editProductId!, updateData);
    }

    _clearForm();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Supplier Dashboard'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () => setState(() {}),
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: StreamBuilder(
              stream: _service.streamProducts(supplierId: widget.supplierId),
              builder: (context, snapshot) {
                if (!snapshot.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }
                final products = snapshot.data!;
                if (products.isEmpty) {
                  return const Center(child: Text('No products yet.'));
                }

                return ListView.builder(
                  itemCount: products.length,
                  itemBuilder: (context, i) {
                    final p = products[i];
                    return Card(
                      margin: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 6),
                      child: ListTile(
                        leading: Image.network(p.imageUrl,
                            width: 60, height: 60, fit: BoxFit.cover),
                        title: Text(p.name),
                        subtitle: Text(
                            '${p.category} • ₱${p.unitPrice.toStringAsFixed(2)}'),
                        trailing: Wrap(
                          spacing: 8,
                          children: [
                            IconButton(
                              icon: const Icon(Icons.edit, color: Colors.blue),
                              onPressed: () {
                                setState(() {
                                  _editProductId = p.id;
                                  _nameCtrl.text = p.name;
                                  _descCtrl.text = p.description;
                                  _catCtrl.text = p.category;
                                  _priceCtrl.text = p.unitPrice.toString();
                                  _qtyCtrl.text = p.stockQty.toString();
                                  _discountCtrl.text = p.discount.toString();
                                });
                              },
                            ),
                            IconButton(
                              icon: const Icon(Icons.delete, color: Colors.red),
                              onPressed: () => _service.deleteProduct(p.id),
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
          const Divider(),
          Padding(
            padding: const EdgeInsets.all(12),
            child: SingleChildScrollView(
              child: Column(
                children: [
                  TextField(
                      controller: _nameCtrl,
                      decoration:
                          const InputDecoration(labelText: 'Product Name')),
                  TextField(
                      controller: _descCtrl,
                      decoration:
                          const InputDecoration(labelText: 'Description')),
                  TextField(
                      controller: _catCtrl,
                      decoration: const InputDecoration(labelText: 'Category')),
                  TextField(
                      controller: _priceCtrl,
                      keyboardType: TextInputType.number,
                      decoration:
                          const InputDecoration(labelText: 'Unit Price')),
                  TextField(
                      controller: _qtyCtrl,
                      keyboardType: TextInputType.number,
                      decoration:
                          const InputDecoration(labelText: 'Stock Quantity')),
                  TextField(
                      controller: _discountCtrl,
                      keyboardType: TextInputType.number,
                      decoration:
                          const InputDecoration(labelText: 'Discount %')),
                  const SizedBox(height: 8),
                  _imageFile != null
                      ? Image.file(_imageFile!, width: 100, height: 100)
                      : TextButton.icon(
                          onPressed: _pickImage,
                          icon: const Icon(Icons.image),
                          label: const Text('Upload Image')),
                  const SizedBox(height: 8),
                  ElevatedButton.icon(
                    onPressed: _saveProduct,
                    icon: const Icon(Icons.save),
                    label: Text(_editProductId == null
                        ? 'Add Product'
                        : 'Update Product'),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
