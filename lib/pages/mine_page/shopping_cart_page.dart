// lib/pages/mine_page/shopping_cart_page.dart
// ============================================

import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cached_network_image/cached_network_image.dart';

class ShoppingCartPage extends StatefulWidget {
  const ShoppingCartPage({Key? key}) : super(key: key);

  @override
  _ShoppingCartPageState createState() => _ShoppingCartPageState();
}

class _ShoppingCartPageState extends State<ShoppingCartPage> {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;
  
  List<Map<String, dynamic>> _cartItems = [];
  bool _isLoading = false;
  double _totalAmount = 0;
  Set<String> _selectedItems = {};

  @override
  void initState() {
    super.initState();
    _loadCartItems();
  }

  Future<void> _loadCartItems() async {
    setState(() => _isLoading = true);
    
    try {
      String uid = _auth.currentUser?.uid ?? '';
      QuerySnapshot snapshot = await _firestore
          .collection('users')
          .doc(uid)
          .collection('cart')
          .get();
      
      setState(() {
        _cartItems = snapshot.docs.map((doc) => {
          'id': doc.id,
          ...doc.data() as Map<String, dynamic>,
        }).toList();
        _calculateTotal();
      });
    } catch (e) {
      print('Error loading cart: $e');
    } finally {
      setState(() => _isLoading = false);
    }
  }

  void _calculateTotal() {
    double total = 0;
    for (var item in _cartItems) {
      if (_selectedItems.contains(item['id'])) {
        total += (item['price'] ?? 0) * (item['quantity'] ?? 1);
      }
    }
    setState(() => _totalAmount = total);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xFF0A0B14),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios_new_rounded),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text('购物车'),
        centerTitle: true,
        actions: [
          TextButton(
            onPressed: _cartItems.isEmpty ? null : () {
              setState(() {
                if (_selectedItems.length == _cartItems.length) {
                  _selectedItems.clear();
                } else {
                  _selectedItems = _cartItems.map((e) => e['id'] as String).toSet();
                }
                _calculateTotal();
              });
            },
            child: Text(
              _selectedItems.length == _cartItems.length ? '取消全选' : '全选',
              style: TextStyle(color: Color(0xFF00D4FF)),
            ),
          ),
        ],
      ),
      body: _isLoading
          ? Center(child: CircularProgressIndicator())
          : _cartItems.isEmpty
              ? _buildEmptyState()
              : _buildCartList(),
      bottomNavigationBar: _cartItems.isNotEmpty ? _buildBottomBar() : null,
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            CupertinoIcons.cart,
            size: 64,
            color: Colors.white30,
          ),
          SizedBox(height: 16),
          Text(
            '购物车是空的',
            style: TextStyle(
              color: Colors.white54,
              fontSize: 16,
            ),
          ),
          SizedBox(height: 24),
          ElevatedButton(
            onPressed: () => Navigator.pop(context),
            style: ElevatedButton.styleFrom(
              backgroundColor: Color(0xFF00D4FF),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(25),
              ),
            ),
            child: Text('去逛逛'),
          ),
        ],
      ),
    );
  }

  Widget _buildCartList() {
    return ListView.builder(
      padding: EdgeInsets.all(20),
      itemCount: _cartItems.length,
      itemBuilder: (context, index) {
        final item = _cartItems[index];
        final isSelected = _selectedItems.contains(item['id']);
        
        return Container(
          margin: EdgeInsets.only(bottom: 16),
          padding: EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.05),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: isSelected 
                  ? Color(0xFF00D4FF).withOpacity(0.5)
                  : Colors.white.withOpacity(0.1),
              width: 1,
            ),
          ),
          child: Row(
            children: [
              // Checkbox
              GestureDetector(
                onTap: () {
                  setState(() {
                    if (isSelected) {
                      _selectedItems.remove(item['id']);
                    } else {
                      _selectedItems.add(item['id']);
                    }
                    _calculateTotal();
                  });
                },
                child: Container(
                  width: 24,
                  height: 24,
                  decoration: BoxDecoration(
                    color: isSelected ? Color(0xFF00D4FF) : Colors.transparent,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: isSelected ? Color(0xFF00D4FF) : Colors.white30,
                      width: 2,
                    ),
                  ),
                  child: isSelected
                      ? Icon(Icons.check, color: Colors.white, size: 16)
                      : null,
                ),
              ),
              SizedBox(width: 12),
              
              // Product Image
              Container(
                width: 80,
                height: 80,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(8),
                  image: item['imageUrl'] != null
                      ? DecorationImage(
                          image: CachedNetworkImageProvider(item['imageUrl']),
                          fit: BoxFit.cover,
                        )
                      : null,
                  color: Colors.white.withOpacity(0.1),
                ),
                child: item['imageUrl'] == null
                    ? Icon(CupertinoIcons.photo, color: Colors.white30)
                    : null,
              ),
              SizedBox(width: 12),
              
              // Product Info
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item['name'] ?? '商品',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          '¥${item['price'] ?? 0}',
                          style: TextStyle(
                            color: Color(0xFFFF4B7D),
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Row(
                          children: [
                            GestureDetector(
                              onTap: () => _updateQuantity(item, -1),
                              child: Container(
                                padding: EdgeInsets.all(4),
                                decoration: BoxDecoration(
                                  color: Colors.white.withOpacity(0.1),
                                  shape: BoxShape.circle,
                                ),
                                child: Icon(Icons.remove, size: 16, color: Colors.white),
                              ),
                            ),
                            Padding(
                              padding: EdgeInsets.symmetric(horizontal: 12),
                              child: Text(
                                '${item['quantity'] ?? 1}',
                                style: TextStyle(color: Colors.white),
                              ),
                            ),
                            GestureDetector(
                              onTap: () => _updateQuantity(item, 1),
                              child: Container(
                                padding: EdgeInsets.all(4),
                                decoration: BoxDecoration(
                                  color: Color(0xFF00D4FF),
                                  shape: BoxShape.circle,
                                ),
                                child: Icon(Icons.add, size: 16, color: Colors.white),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildBottomBar() {
    return Container(
      padding: EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Color(0xFF1A1B2E),
        border: Border(
          top: BorderSide(
            color: Colors.white.withOpacity(0.1),
            width: 0.5,
          ),
        ),
      ),
      child: SafeArea(
        child: Row(
          children: [
            Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '合计',
                  style: TextStyle(
                    color: Colors.white54,
                    fontSize: 12,
                  ),
                ),
                Row(
                  children: [
                    Text(
                      '¥',
                      style: TextStyle(
                        color: Color(0xFFFF4B7D),
                        fontSize: 14,
                      ),
                    ),
                    Text(
                      _totalAmount.toStringAsFixed(2),
                      style: TextStyle(
                        color: Color(0xFFFF4B7D),
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ],
            ),
            Spacer(),
            ElevatedButton(
              onPressed: _selectedItems.isEmpty ? null : _checkout,
              style: ElevatedButton.styleFrom(
                backgroundColor: Color(0xFFFF4B7D),
                padding: EdgeInsets.symmetric(horizontal: 32, vertical: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(25),
                ),
              ),
              child: Text(
                '结算 (${_selectedItems.length})',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _updateQuantity(Map<String, dynamic> item, int change) {
    int newQuantity = (item['quantity'] ?? 1) + change;
    if (newQuantity < 1) newQuantity = 1;
    
    setState(() {
      item['quantity'] = newQuantity;
      _calculateTotal();
    });
    
    // Update in Firebase
    String uid = _auth.currentUser?.uid ?? '';
    _firestore
        .collection('users')
        .doc(uid)
        .collection('cart')
        .doc(item['id'])
        .update({'quantity': newQuantity});
  }

  void _checkout() {
    // Implement checkout process
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Go to checkout...'),
        backgroundColor: Colors.green[600],
      ),
    );
  }
}