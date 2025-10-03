import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:timeago/timeago.dart' as timeago;
import 'providers.dart';
import '../l10n/app_localizations.dart';

class NotificationBell extends ConsumerWidget {
  const NotificationBell({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notifications = ref.watch(notificationsProvider);
    
    return notifications.when(
      data: (items) {
        final unreadCount = items.length;
        
        return Stack(
          children: [
            IconButton(
              icon: const Icon(Icons.notifications),
              onPressed: () => _showNotifications(context, items),
            ),
            if (unreadCount > 0)
              Positioned(
                right: 8,
                top: 8,
                child: Container(
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: Colors.red,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  constraints: const BoxConstraints(
                    minWidth: 20,
                    minHeight: 20,
                  ),
                  child: Text(
                    unreadCount > 99 ? '99+' : unreadCount.toString(),
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
              ),
          ],
        );
      },
      loading: () => const IconButton(
        icon: Icon(Icons.notifications),
        onPressed: null,
      ),
      error: (_, __) => const IconButton(
        icon: Icon(Icons.notifications),
        onPressed: null,
      ),
    );
  }

  void _showNotifications(BuildContext context, List<NotificationItem> items) {
    showModalBottomSheet(
      context: context,
      builder: (context) => NotificationsList(notifications: items),
    );
  }
}

class NotificationsList extends StatelessWidget {
  final List<NotificationItem> notifications;

  const NotificationsList({super.key, required this.notifications});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    
    return Container(
      padding: const EdgeInsets.only(top: 16),
      child: Column(
        children: [
          Text(
            l10n.notifications,
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          const Divider(),
          Expanded(
            child: notifications.isEmpty
                ? Center(child: Text(l10n.noNotifications))
                : ListView.builder(
                    itemCount: notifications.length,
                    itemBuilder: (context, index) {
                      final notification = notifications[index];
                      return ListTile(
                        leading: _getNotificationIcon(notification.type),
                        title: Text(notification.message),
                        subtitle: Text(timeago.format(notification.createdAt)),
                        onTap: () => _markAsRead(notification.id),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Widget _getNotificationIcon(String type) {
    switch (type) {
      case 'like':
        return const Icon(Icons.favorite, color: Colors.red);
      case 'comment':
        return const Icon(Icons.comment, color: Colors.blue);
      case 'star':
        return const Icon(Icons.star, color: Colors.amber);
      default:
        return const Icon(Icons.notifications);
    }
  }

  Future<void> _markAsRead(String notificationId) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    await FirebaseFirestore.instance
        .collection('notifications')
        .doc(user.uid)
        .collection('items')
        .doc(notificationId)
        .update({'read': true});
  }
}
