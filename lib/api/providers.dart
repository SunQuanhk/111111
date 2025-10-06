import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'local_auth_service.dart';
import 'local_storage_service.dart';

// Auth state provider using local auth
final authStateProvider = StreamProvider<LocalUser?>((ref) {
  return LocalAuthService().authStateChanges;
});

// Theme provider
final themeProvider = StateNotifierProvider<ThemeNotifier, bool>((ref) {
  return ThemeNotifier();
});

class ThemeNotifier extends StateNotifier<bool> {
  ThemeNotifier() : super(true); // Default to dark theme

  void toggle() {
    state = !state;
  }
}

// ADHD mode provider
final adhdModeProvider = StateNotifierProvider<ADHDModeNotifier, bool>((ref) {
  return ADHDModeNotifier();
});

class ADHDModeNotifier extends StateNotifier<bool> {
  ADHDModeNotifier() : super(false); // Animations enabled by default

  void toggle() {
    state = !state;
  }
}

// Notifications provider using local storage
final notificationsProvider = StreamProvider<List<NotificationItem>>((ref) {
  final user = LocalAuthService().currentUser;
  if (user == null) return Stream.value([]);

  // Create a stream that updates when notifications change
  return Stream.periodic(const Duration(seconds: 5), (count) async {
    final storage = LocalStorageService();
    final notifications = await storage.getNotifications(user.uid);
    return notifications.map((n) => NotificationItem.fromMap(n)).toList();
  }).asyncMap((event) => event);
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

  factory NotificationItem.fromMap(Map<String, dynamic> data) {
    return NotificationItem(
      id: data['id'] ?? '',
      type: data['type'] ?? '',
      message: data['message'] ?? '',
      ref: data['ref'],
      read: data['read'] ?? false,
      createdAt: data['createdAt'] != null 
          ? DateTime.fromMillisecondsSinceEpoch(data['createdAt'] as int)
          : DateTime.now(),
    );
  }
}