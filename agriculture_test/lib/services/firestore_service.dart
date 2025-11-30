import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/product_model.dart';
import '../models/cart_model.dart';
import '../models/order_model.dart' as order_model;
import '../models/message_model.dart';

class FirestoreService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // ========== USER METHODS ==========

  // Get user data
  Future<Map<String, dynamic>?> getUserData(String userId) async {
    try {
      final doc = await _firestore.collection('users').doc(userId).get();
      return doc.data();
    } catch (e) {
      return null;
    }
  }

  // Update user data
  Future<void> updateUserData(String userId, Map<String, dynamic> data) async {
    await _firestore.collection('users').doc(userId).update(data);
  }

  // ========== PRODUCT METHODS ==========

  // Get all available products
  Stream<List<Product>> getProducts() {
    return _firestore
        .collection('products')
        .where('isAvailable', isEqualTo: true)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => Product.fromMap({...doc.data(), 'id': doc.id}))
            .toList());
  }

  // Get products by category
  Stream<List<Product>> getProductsByCategory(String category) {
    return _firestore
        .collection('products')
        .where('category', isEqualTo: category)
        .where('isAvailable', isEqualTo: true)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => Product.fromMap({...doc.data(), 'id': doc.id}))
            .toList());
  }

  // Get single product
  Future<Product?> getProduct(String productId) async {
    try {
      final doc = await _firestore.collection('products').doc(productId).get();
      if (doc.exists) {
        return Product.fromMap({...doc.data()!, 'id': doc.id});
      }
      return null;
    } catch (e) {
      return null;
    }
  }

  // Add new product
  Future<void> addProduct(Product product) async {
    await _firestore
        .collection('products')
        .doc(product.id)
        .set(product.toMap());
  }

  // Update product
  Future<void> updateProduct(Product product) async {
    await _firestore
        .collection('products')
        .doc(product.id)
        .update(product.toMap());
  }

  // Delete product
  Future<void> deleteProduct(String productId) async {
    await _firestore.collection('products').doc(productId).delete();
  }

  // ========== CART METHODS ==========

  // Get user cart
  Future<Cart?> getUserCart(String userId) async {
    try {
      final doc = await _firestore.collection('carts').doc(userId).get();
      if (doc.exists && doc.data() != null) {
        return Cart.fromMap({'userId': userId, ...doc.data()!});
      }
      return null;
    } catch (e) {
      return null;
    }
  }

  // Update user cart
  Future<void> updateUserCart(Cart cart) async {
    await _firestore.collection('carts').doc(cart.userId).set(cart.toMap());
  }

  // Delete user cart
  Future<void> deleteUserCart(String userId) async {
    await _firestore.collection('carts').doc(userId).delete();
  }

  // ========== ORDER METHODS ==========

  // Create new order
  Future<void> createOrder(order_model.Order order) async {
    await _firestore.collection('orders').doc(order.id).set(order.toMap());
  }

  // Get user orders
  Stream<List<order_model.Order>> getUserOrders(String userId) {
    return _firestore
        .collection('orders')
        .where('userId', isEqualTo: userId)
        .orderBy('orderDate', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) =>
                order_model.Order.fromMap({...doc.data(), 'id': doc.id}))
            .toList());
  }

  // Get all orders (for admin)
  Stream<List<order_model.Order>> getAllOrders() {
    return _firestore
        .collection('orders')
        .orderBy('orderDate', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) =>
                order_model.Order.fromMap({...doc.data(), 'id': doc.id}))
            .toList());
  }

  // Get orders by status
  Stream<List<order_model.Order>> getOrdersByStatus(String status) {
    return _firestore
        .collection('orders')
        .where('status', isEqualTo: status)
        .orderBy('orderDate', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) =>
                order_model.Order.fromMap({...doc.data(), 'id': doc.id}))
            .toList());
  }

  // Update order status
  Future<void> updateOrderStatus(String orderId, String status) async {
    await _firestore.collection('orders').doc(orderId).update({
      'status': status,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  // Get single order
  Future<order_model.Order?> getOrder(String orderId) async {
    try {
      final doc = await _firestore.collection('orders').doc(orderId).get();
      if (doc.exists) {
        return order_model.Order.fromMap({...doc.data()!, 'id': doc.id});
      }
      return null;
    } catch (e) {
      return null;
    }
  }

  // ========== MESSAGE/CHAT METHODS ==========

  // Get chat messages for a user
  Stream<List<Message>> getChatMessages(String userId) {
    return _firestore
        .collection('chats')
        .doc(userId)
        .collection('messages')
        .orderBy('timestamp', descending: false)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => Message.fromMap({...doc.data(), 'id': doc.id}))
            .toList());
  }

  // Send message
  Future<void> sendMessage(Message message) async {
    await _firestore
        .collection('chats')
        .doc(message.userId)
        .collection('messages')
        .doc(message.id)
        .set(message.toMap());

    // Update last message timestamp in chat document
    await _firestore.collection('chats').doc(message.userId).set({
      'lastMessage': message.message,
      'lastMessageTime': message.timestamp.millisecondsSinceEpoch,
      'lastMessageBy': message.isAdmin ? 'admin' : 'user',
      'userName': message.userName,
    }, SetOptions(merge: true));
  }

  // Get all chats (for admin)
  Stream<List<Map<String, dynamic>>> getChatList() {
    return _firestore
        .collection('chats')
        .orderBy('lastMessageTime', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs.map((doc) {
              final data = doc.data();
              return {
                'userId': doc.id,
                'userName': data['userName'] ?? 'Unknown User',
                'lastMessage': data['lastMessage'] ?? '',
                'lastMessageTime': data['lastMessageTime'] ?? 0,
                'lastMessageBy': data['lastMessageBy'] ?? 'user',
                'unreadCount': data['unreadCount'] ?? 0,
              };
            }).toList());
  }

  // Mark messages as read
  Future<void> markMessagesAsRead(String userId) async {
    final messages = await _firestore
        .collection('chats')
        .doc(userId)
        .collection('messages')
        .where('isAdmin', isEqualTo: false)
        .where('isRead', isEqualTo: false)
        .get();

    final batch = _firestore.batch();
    for (final doc in messages.docs) {
      batch.update(doc.reference, {'isRead': true});
    }
    await batch.commit();
  }

  // ========== CATEGORY METHODS ==========

  // Get all categories
  Stream<List<String>> getCategories() {
    return _firestore
        .collection('products')
        .where('isAvailable', isEqualTo: true)
        .snapshots()
        .map((snapshot) {
      final categories = <String>{};
      for (final doc in snapshot.docs) {
        final category = doc.data()['category'] as String?;
        if (category != null && category.isNotEmpty) {
          categories.add(category);
        }
      }
      return categories.toList()..sort();
    });
  }

  // ========== FAVORITE METHODS ==========

  // Get user favorites
  Future<List<String>> getUserFavorites(String userId) async {
    try {
      final doc = await _firestore.collection('favorites').doc(userId).get();
      if (doc.exists) {
        final data = doc.data();
        return List<String>.from(data?['productIds'] ?? []);
      }
      return [];
    } catch (e) {
      return [];
    }
  }

  // Add to favorites
  Future<void> addToFavorites(String userId, String productId) async {
    await _firestore.collection('favorites').doc(userId).set({
      'productIds': FieldValue.arrayUnion([productId]),
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  // Remove from favorites
  Future<void> removeFromFavorites(String userId, String productId) async {
    await _firestore.collection('favorites').doc(userId).set({
      'productIds': FieldValue.arrayRemove([productId]),
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  // Check if product is favorite
  Future<bool> isProductFavorite(String userId, String productId) async {
    final favorites = await getUserFavorites(userId);
    return favorites.contains(productId);
  }

  // ========== ANALYTICS METHODS ==========

  // Get product statistics
  Future<Map<String, dynamic>> getProductStats() async {
    final products = await _firestore
        .collection('products')
        .where('isAvailable', isEqualTo: true)
        .get();

    int totalProducts = products.size;
    int outOfStock = 0;
    int lowStock = 0;

    for (final doc in products.docs) {
      final stock = doc.data()['stock'] as int? ?? 0;
      if (stock == 0)
        outOfStock++;
      else if (stock <= 10) lowStock++;
    }

    return {
      'totalProducts': totalProducts,
      'outOfStock': outOfStock,
      'lowStock': lowStock,
      'inStock': totalProducts - outOfStock,
    };
  }

  // Get order statistics
  Future<Map<String, dynamic>> getOrderStats() async {
    final orders = await _firestore.collection('orders').get();

    int totalOrders = orders.size;
    int pending = 0;
    int confirmed = 0;
    int shipped = 0;
    int delivered = 0;
    double totalRevenue = 0;

    for (final doc in orders.docs) {
      final data = doc.data();
      final status = data['status'] as String? ?? 'pending';
      final amount = (data['totalAmount'] as num? ?? 0).toDouble();

      switch (status) {
        case 'pending':
          pending++;
          break;
        case 'confirmed':
          confirmed++;
          break;
        case 'shipped':
          shipped++;
          totalRevenue += amount;
          break;
        case 'delivered':
          delivered++;
          totalRevenue += amount;
          break;
      }
    }

    return {
      'totalOrders': totalOrders,
      'pending': pending,
      'confirmed': confirmed,
      'shipped': shipped,
      'delivered': delivered,
      'totalRevenue': totalRevenue,
    };
  }
}
