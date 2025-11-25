import 'package:cloud_firestore/cloud_firestore.dart';

class Product {
  final String id;
  final String supplierId;
  final String name;
  final String description;
  final String category;
  final double unitPrice;
  final int stockQty;
  final String imageUrl;
  final double discount; // percent or amount; pick one

  Product({
    required this.id,
    required this.supplierId,
    required this.name,
    required this.description,
    required this.category,
    required this.unitPrice,
    required this.stockQty,
    required this.imageUrl,
    this.discount = 0,
  });

  Map<String, dynamic> toMap() => {
        'supplierId': supplierId,
        'name': name,
        'description': description,
        'category': category,
        'unitPrice': unitPrice,
        'stockQty': stockQty,
        'imageUrl': imageUrl,
        'discount': discount,
        'updatedAt': FieldValue.serverTimestamp(),
      };

  factory Product.fromMap(Map<String, dynamic> map, {String id = ''}) {
    return Product(
      id: id,
      supplierId: map['supplierId'] ?? '',
      name: map['name'] ?? '',
      description: map['description'] ?? '',
      category: map['category'] ?? '',
      unitPrice: (map['unitPrice'] ?? 0).toDouble(),
      stockQty: (map['stockQty'] ?? 0).toInt(),
      imageUrl: map['imageUrl'] ?? '',
      discount: (map['discount'] ?? 0).toDouble(),
    );
  }

  factory Product.fromDoc(DocumentSnapshot doc) {
    final d = doc.data() as Map<String, dynamic>;
    return Product(
      id: doc.id,
      supplierId: d['supplierId'] ?? '',
      name: d['name'] ?? '',
      description: d['description'] ?? '',
      category: d['category'] ?? '',
      unitPrice: (d['unitPrice'] ?? 0).toDouble(),
      stockQty: (d['stockQty'] ?? 0).toInt(),
      imageUrl: d['imageUrl'] ?? '',
      discount: (d['discount'] ?? 0).toDouble(),
    );
  }
}
