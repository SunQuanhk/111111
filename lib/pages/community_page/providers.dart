import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';


final authStateProvider = StreamProvider<User?>((ref) {
  return FirebaseAuth.instance.authStateChanges();
});

final themeProvider = StateNotifierProvider<ThemeNotifier, bool>((ref) {
  return ThemeNotifier();
});

class ThemeNotifier extends StateNotifier<bool> {
  ThemeNotifier() : super(true); // Default to dark theme

  void toggle() {
    state = !state;
  }
}

final adhdModeProvider = StateNotifierProvider<ADHDModeNotifier, bool>((ref) {
  return ADHDModeNotifier();
});

class ADHDModeNotifier extends StateNotifier<bool> {
  ADHDModeNotifier() : super(false); // Animations enabled by default

  void toggle() {
    state = !state;
  }
}

final notificationsProvider = StreamProvider<List<NotificationItem>>((ref) {
  final user = FirebaseAuth.instance.currentUser;
  if (user == null) return Stream.value([]);

  return FirebaseFirestore.instance
      .collection('notifications')
      .doc(user.uid)
      .collection('items')
      .where('read', isEqualTo: false)
      .orderBy('createdAt', descending: true)
      .limit(10)
      .snapshots()
      .map((snapshot) {
    return snapshot.docs
        .map((doc) => NotificationItem.fromFirestore(doc))
        .toList();
  });
});

class NotificationItem {
  final String id;
  final String type;
  final String message;
  final String? ref;
  final bool read;
  final DateTime createdAt;

  NotificationItem({
    required this.id,
    required this.type,
    required this.message,
    this.ref,
    required this.read,
    required this.createdAt,
  });

  factory NotificationItem.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return NotificationItem(
      id: doc.id,
      type: data['type'] ?? '',
      message: data['message'] ?? '',
      ref: data['ref'],
      read: data['read'] ?? false,
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }
}