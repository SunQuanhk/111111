// lib/widgets/community_management_dialog.dart
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'community.dart';
import '../l10n/app_localizations.dart';

class CommunityManagementDialog extends StatefulWidget {
  final Community community;
  final String userRole;

  const CommunityManagementDialog({
    super.key,
    required this.community,
    required this.userRole,
  });

  @override
  State<CommunityManagementDialog> createState() => _CommunityManagementDialogState();
}

class _CommunityManagementDialogState extends State<CommunityManagementDialog> {
  final TextEditingController _userEmailController = TextEditingController();
  List<Map<String, dynamic>> _moderators = [];
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _loadModerators();
  }

  Future<void> _loadModerators() async {
    setState(() => _isLoading = true);
    
    final rolesSnapshot = await FirebaseFirestore.instance
        .collection('communities')
        .doc(widget.community.id)
        .collection('roles')
        .where('role', isEqualTo: 'mod')
        .get();

    final mods = <Map<String, dynamic>>[];
    for (final doc in rolesSnapshot.docs) {
      final userDoc = await FirebaseFirestore.instance
          .collection('users')
          .doc(doc.id)
          .get();
      
      if (userDoc.exists) {
        mods.add({
          'uid': doc.id,
          'displayName': userDoc.data()?['displayName'] ?? 'Unknown',
          'photoURL': userDoc.data()?['photoURL'],
          'email': userDoc.data()?['email'],
        });
      }
    }

    setState(() {
      _moderators = mods;
      _isLoading = false;
    });
  }

  Future<void> _addModerator() async {
    final email = _userEmailController.text.trim();
    if (email.isEmpty) return;

    setState(() => _isLoading = true);

    try {
      // Find user by email
      final usersSnapshot = await FirebaseFirestore.instance
          .collection('users')
          .where('email', isEqualTo: email)
          .limit(1)
          .get();

      if (usersSnapshot.docs.isEmpty) {
        throw Exception('User not found');
      }

      final userId = usersSnapshot.docs.first.id;
      
      // Check if already a moderator
      final roleDoc = await FirebaseFirestore.instance
          .collection('communities')
          .doc(widget.community.id)
          .collection('roles')
          .doc(userId)
          .get();

      if (roleDoc.exists) {
        throw Exception('User is already a moderator or owner');
      }

      // Add as moderator
      await FirebaseFirestore.instance
          .collection('communities')
          .doc(widget.community.id)
          .collection('roles')
          .doc(userId)
          .set({
        'role': 'mod',
        'addedAt': FieldValue.serverTimestamp(),
      });

      _userEmailController.clear();
      await _loadModerators();

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Moderator added successfully')),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e')),
      );
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _removeModerator(String userId) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Remove Moderator'),
        content: const Text('Are you sure you want to remove this moderator?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Remove', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    await FirebaseFirestore.instance
        .collection('communities')
        .doc(widget.community.id)
        .collection('roles')
        .doc(userId)
        .delete();

    await _loadModerators();

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Moderator removed')),
      );
    }
  }

  Future<void> _toggleCommunityStatus() async {
    final newStatus = !widget.community.isActive;
    
    await FirebaseFirestore.instance
        .collection('communities')
        .doc(widget.community.id)
        .update({'isActive': newStatus});

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(newStatus ? 'Community activated' : 'Community deactivated'),
        ),
      );
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isOwner = widget.userRole == 'owner';

    return Dialog(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
      ),
      child: Container(
        width: 500,
        constraints: const BoxConstraints(maxHeight: 600),
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Row(
              children: [
                Icon(
                  Icons.settings,
                  size: 32,
                  color: Theme.of(context).colorScheme.primary,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Manage Community',
                        style: Theme.of(context).textTheme.headlineSmall,
                      ),
                      Text(
                        widget.community.title,
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                    ],
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.close),
                  onPressed: () => Navigator.pop(context),
                ),
              ],
            ),
            const Divider(),
            
            // Community Info
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    Icon(
                      Icons.info_outline,
                      color: Theme.of(context).colorScheme.primary,
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Community Statistics',
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                          const SizedBox(height: 4),
                          Text('${widget.community.members} members'),
                          Text('Status: ${widget.community.isActive ? 'Active' : 'Inactive'}'),
                        ],
                      ),
                    ),
                    if (isOwner)
                      Switch(
                        value: widget.community.isActive,
                        onChanged: (_) => _toggleCommunityStatus(),
                      ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Add Moderator Section (Owner only)
            if (isOwner) ...[
              Text(
                'Add Moderator',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _userEmailController,
                      decoration: InputDecoration(
                        hintText: 'Enter user email',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        prefixIcon: const Icon(Icons.email),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  ElevatedButton(
                    onPressed: _isLoading ? null : _addModerator,
                    child: const Text('Add'),
                  ),
                ],
              ),
              const SizedBox(height: 16),
            ],

            // Moderators List
            Text(
              'Moderators',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            Expanded(
              child: _isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : _moderators.isEmpty
                      ? Center(
                          child: Text(
                            'No moderators added',
                            style: Theme.of(context).textTheme.bodyMedium,
                          ),
                        )
                      : ListView.builder(
                          itemCount: _moderators.length,
                          itemBuilder: (context, index) {
                            final mod = _moderators[index];
                            return ListTile(
                              leading: CircleAvatar(
                                backgroundImage: mod['photoURL'] != null
                                    ? NetworkImage(mod['photoURL'])
                                    : null,
                                child: mod['photoURL'] == null
                                    ? const Icon(Icons.person)
                                    : null,
                              ),
                              title: Text(mod['displayName']),
                              subtitle: Text(mod['email'] ?? ''),
                              trailing: isOwner
                                  ? IconButton(
                                      icon: const Icon(Icons.remove_circle,
                                          color: Colors.red),
                                      onPressed: () => _removeModerator(mod['uid']),
                                    )
                                  : null,
                            );
                          },
                        ),
            ),

            // Actions
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                if (isOwner) ...[
                  TextButton(
                    onPressed: () async {
                      final confirm = await showDialog<bool>(
                        context: context,
                        builder: (context) => AlertDialog(
                          title: const Text('Delete Community'),
                          content: const Text(
                            'Are you sure you want to delete this community? '
                            'This action cannot be undone.',
                          ),
                          actions: [
                            TextButton(
                              onPressed: () => Navigator.pop(context, false),
                              child: const Text('Cancel'),
                            ),
                            TextButton(
                              onPressed: () => Navigator.pop(context, true),
                              child: const Text('Delete',
                                  style: TextStyle(color: Colors.red)),
                            ),
                          ],
                        ),
                      );

                      if (confirm == true) {
                        await FirebaseFirestore.instance
                            .collection('communities')
                            .doc(widget.community.id)
                            .delete();
                        
                        if (mounted) {
                          Navigator.of(context).pop();
                          Navigator.of(context).pop(); // Go back to home
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Community deleted')),
                          );
                        }
                      }
                    },
                    child: const Text('Delete Community',
                        style: TextStyle(color: Colors.red)),
                  ),
                  const SizedBox(width: 8),
                ],
                ElevatedButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Close'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    _userEmailController.dispose();
    super.dispose();
  }
}

// Add this to the community detail page AppBar actions:
/*
if (isOwnerOrMod) ...[
  IconButton(
    icon: const Icon(Icons.settings),
    onPressed: () {
      showDialog(
        context: context,
        builder: (context) => CommunityManagementDialog(
          community: widget.community,
          userRole: _userRole!,
        ),
      );
    },
    tooltip: 'Manage Community',
  ),
],
*/