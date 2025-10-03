import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'community.dart';
import '../l10n/app_localizations.dart';

void showCommunityPopup({
  required BuildContext context,
  required Community community,
  required Offset position,
  required Size size,
  required VoidCallback onEnter,
}) {
  late OverlayEntry overlayEntry;
  
  overlayEntry = OverlayEntry(
    builder: (context) => CommunityPopupOverlay(
      community: community,
      position: position,
      size: size,
      onEnter: () {
        overlayEntry.remove();
        onEnter();
      },
      onClose: () => overlayEntry.remove(),
    ),
  );

  Overlay.of(context).insert(overlayEntry);
}

class CommunityPopupOverlay extends StatefulWidget {
  final Community community;
  final Offset position;
  final Size size;
  final VoidCallback onEnter;
  final VoidCallback onClose;

  const CommunityPopupOverlay({
    super.key,
    required this.community,
    required this.position,
    required this.size,
    required this.onEnter,
    required this.onClose,
  });

  @override
  State<CommunityPopupOverlay> createState() => _CommunityPopupOverlayState();
}

class _CommunityPopupOverlayState extends State<CommunityPopupOverlay>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;
  late Animation<double> _fadeAnimation;
  Map<String, dynamic>? _authorData;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );
    _scaleAnimation = CurvedAnimation(
      parent: _controller,
      curve: Curves.elasticOut,
    );
    _fadeAnimation = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeIn,
    );
    _controller.forward();
    _loadAuthorData();
  }

  Future<void> _loadAuthorData() async {
    final doc = await FirebaseFirestore.instance
        .collection('users')
        .doc(widget.community.authorId)
        .get();
    if (mounted) {
      setState(() {
        _authorData = doc.data();
      });
    }
  }

  Future<void> _starAuthor() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    await FirebaseFirestore.instance
        .collection('users')
        .doc(widget.community.authorId)
        .update({
      'stars': FieldValue.increment(1),
    });

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Author starred!')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final screenSize = MediaQuery.of(context).size;
    
    // Calculate popup position (centered but respecting screen bounds)
    final popupWidth = 320.0;
    final popupHeight = 240.0;
    double left = widget.position.dx + widget.size.width / 2 - popupWidth / 2;
    double top = widget.position.dy + widget.size.height + 10;
    
    // Keep within screen bounds
    left = left.clamp(10, screenSize.width - popupWidth - 10);
    top = top.clamp(10, screenSize.height - popupHeight - 10);

    return Stack(
      children: [
        // Backdrop
        GestureDetector(
          onTap: widget.onClose,
          child: Container(
            color: Colors.black.withOpacity(0.3),
          ),
        ),
        // Popup
        Positioned(
          left: left,
          top: top,
          child: FadeTransition(
            opacity: _fadeAnimation,
            child: ScaleTransition(
              scale: _scaleAnimation,
              child: Material(
                elevation: 8,
                borderRadius: BorderRadius.circular(20),
                color: Theme.of(context).colorScheme.surface,
                child: Container(
                  width: popupWidth,
                  height: popupHeight,
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Title
                      Text(
                        widget.community.title,
                        style: Theme.of(context).textTheme.headlineSmall,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 12),
                      // Author info
                      if (_authorData != null)
                        Row(
                          children: [
                            CircleAvatar(
                              radius: 20,
                              backgroundImage: _authorData!['photoURL'] != null
                                  ? CachedNetworkImageProvider(_authorData!['photoURL'])
                                  : null,
                              child: _authorData!['photoURL'] == null
                                  ? const Icon(Icons.person)
                                  : null,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    _authorData!['displayName'] ?? 'Unknown',
                                    style: Theme.of(context).textTheme.bodyLarge,
                                  ),
                                  Text(
                                    '${_authorData!['stars'] ?? 0} stars',
                                    style: Theme.of(context).textTheme.bodySmall,
                                  ),
                                ],
                              ),
                            ),
                            IconButton(
                              icon: const Icon(Icons.star_border),
                              onPressed: _starAuthor,
                              tooltip: l10n.starAuthor,
                            ),
                          ],
                        ),
                      const SizedBox(height: 12),
                      // Member count
                      Row(
                        children: [
                          const Icon(Icons.group, size: 20),
                          const SizedBox(width: 4),
                          Text('${widget.community.members} ${l10n.members}'),
                        ],
                      ),
                      const Spacer(),
                      // Actions
                      Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          TextButton(
                            onPressed: widget.onClose,
                            child: Text(l10n.cancel),
                          ),
                          const SizedBox(width: 8),
                          ElevatedButton(
                            onPressed: widget.onEnter,
                            child: Text(l10n.enter),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }
}
