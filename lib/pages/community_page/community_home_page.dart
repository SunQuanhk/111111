// lib/pages/community_page/community_home_page.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'dart:math' as math;
import 'dart:async';

import 'community_detail_page.dart';
import 'create_community_dialog.dart';
import 'providers.dart';
import 'community.dart';
import '../l10n/app_localizations.dart';

class CommunityHomePage extends ConsumerStatefulWidget {
  const CommunityHomePage({super.key});

  @override
  ConsumerState<CommunityHomePage> createState() => _CommunityHomePageState();
}

class _CommunityHomePageState extends ConsumerState<CommunityHomePage>
    with TickerProviderStateMixin {
  final TextEditingController _searchController = TextEditingController();
  Timer? _rotationTimer;
  List<Community> _allCommunities = [];
  List<Community> _filteredCommunities = [];
  List<Community> _floatingHeads = [];
  bool _isLoading = true;
  bool _showFloatingHeads = true;
  final Map<String, Offset> _headPositions = {};
  final Map<String, Offset> _headVelocities = {};
  late AnimationController _animationController;
  
  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 16), // 60 FPS
      vsync: this,
    )..repeat();
    
    _animationController.addListener(_updateHeadPositions);
    _loadCommunities();
    _startRotationTimer();
  }

  void _startRotationTimer() {
    _rotationTimer = Timer.periodic(const Duration(seconds: 60), (_) {
      if (mounted && !ref.read(adhdModeProvider)) {
        _rotateFloatingHeads();
      }
    });
  }

  void _rotateFloatingHeads() {
    if (_allCommunities.isEmpty) return;
    
    setState(() {
      final random = math.Random();
      final availableCommunities = _allCommunities.toList();
      _floatingHeads.clear();
      
      // Pick 6-8 random communities for floating heads
      final headCount = math.min(6 + random.nextInt(3), availableCommunities.length);
      for (int i = 0; i < headCount; i++) {
        final index = random.nextInt(availableCommunities.length);
        _floatingHeads.add(availableCommunities[index]);
        availableCommunities.removeAt(index);
      }
      
      _initializeHeadPositions();
    });
  }

  void _initializeHeadPositions() {
    final size = MediaQuery.of(context).size;
    final random = math.Random();
    
    for (final community in _floatingHeads) {
      if (!_headPositions.containsKey(community.id)) {
        _headPositions[community.id] = Offset(
          random.nextDouble() * (size.width - 80),
          random.nextDouble() * (size.height * 0.3 - 60),
        );
        _headVelocities[community.id] = Offset(
          (random.nextDouble() - 0.5) * 1.5,
          (random.nextDouble() - 0.5) * 1.5,
        );
      }
    }
  }

  void _updateHeadPositions() {
    if (ref.read(adhdModeProvider)) return;
    
    final size = MediaQuery.of(context).size;
    setState(() {
      _headPositions.forEach((id, position) {
        final velocity = _headVelocities[id]!;
        var newPosition = position + velocity;
        var newVelocity = velocity;
        
        // Bounce off walls
        if (newPosition.dx <= 0 || newPosition.dx >= size.width - 80) {
          newVelocity = Offset(-velocity.dx, velocity.dy);
        }
        if (newPosition.dy <= 0 || newPosition.dy >= size.height * 0.3 - 60) {
          newVelocity = Offset(velocity.dx, -velocity.dy);
        }
        
        // Update position and velocity
        _headPositions[id] = Offset(
          newPosition.dx.clamp(0, size.width - 80),
          newPosition.dy.clamp(0, size.height * 0.3 - 60),
        );
        _headVelocities[id] = newVelocity;
      });
    });
  }

  Future<void> _loadCommunities() async {
    try {
      setState(() => _isLoading = true);
      
      final snapshot = await FirebaseFirestore.instance
          .collection('communities')
          .where('isActive', isEqualTo: true)
          .orderBy('createdAt', descending: true)
          .get();
      
      if (mounted) {
        setState(() {
          _allCommunities = snapshot.docs
              .map((doc) => Community.fromFirestore(doc))
              .toList();
          _filteredCommunities = _allCommunities;
          
          // Initialize floating heads with first 6-8 communities
          final random = math.Random();
          final headCount = math.min(6 + random.nextInt(3), _allCommunities.length);
          _floatingHeads = _allCommunities.take(headCount).toList();
          _initializeHeadPositions();
          
          _isLoading = false;
        });
      }
    } catch (e) {
      print('Error loading communities: $e');
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  void _handleSearch(String query) {
    setState(() {
      if (query.isEmpty) {
        _filteredCommunities = _allCommunities;
        _showFloatingHeads = true;
      } else {
        _filteredCommunities = _allCommunities
            .where((c) => c.title.toLowerCase().contains(query.toLowerCase()))
            .toList();
        _showFloatingHeads = false;
      }
    });
  }

  Future<void> _deleteCommunity(Community community) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null || community.authorId != user.uid) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('You can only delete communities you created')),
      );
      return;
    }

    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Delete Community'),
        content: Text('Are you sure you want to delete "${community.title}"? This action cannot be undone.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
            ),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirm == true) {
      try {
        await FirebaseFirestore.instance
            .collection('communities')
            .doc(community.id)
            .delete();
        
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Community deleted successfully')),
        );
        
        _loadCommunities();
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error deleting community: $e')),
        );
      }
    }
  }

  void _showCreateCommunityDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => CreateCommunityDialog(
        onCreated: (Community newCommunity) {
          _loadCommunities();
          _navigateToCommunity(newCommunity);
        },
      ),
    );
  }

  void _navigateToCommunity(Community community) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => CommunityDetailPage(community: community),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isADHDMode = ref.watch(adhdModeProvider);
    final size = MediaQuery.of(context).size;
    final user = FirebaseAuth.instance.currentUser;
    
    return Scaffold(
      backgroundColor: isDark ? const Color(0xFF0E0E10) : const Color(0xFFF5F5F5),
      body: SafeArea(
        child: Column(
          children: [
            // Custom App Bar
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                color: isDark ? const Color(0xFF1B1B1F) : Colors.white,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 10,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Row(
                children: [
                  // Search Bar
                  Expanded(
                    child: Container(
                      height: 40,
                      decoration: BoxDecoration(
                        color: isDark ? Colors.grey[900] : Colors.grey[100],
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: TextField(
                        controller: _searchController,
                        onChanged: _handleSearch,
                        decoration: InputDecoration(
                          hintText: 'Search communities...',
                          hintStyle: TextStyle(
                            color: isDark ? Colors.grey[400] : Colors.grey[600],
                            fontSize: 14,
                          ),
                          prefixIcon: Icon(
                            Icons.search,
                            color: isDark ? Colors.grey[400] : Colors.grey[600],
                            size: 20,
                          ),
                          border: InputBorder.none,
                          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  // ADHD Toggle
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: isADHDMode 
                          ? Theme.of(context).colorScheme.primary.withOpacity(0.1)
                          : Colors.transparent,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: isADHDMode 
                            ? Theme.of(context).colorScheme.primary
                            : Colors.grey[300]!,
                      ),
                    ),
                    child: InkWell(
                      onTap: () => ref.read(adhdModeProvider.notifier).toggle(),
                      borderRadius: BorderRadius.circular(20),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            isADHDMode ? Icons.pause : Icons.play_arrow,
                            size: 16,
                            color: isADHDMode 
                                ? Theme.of(context).colorScheme.primary
                                : Colors.grey[600],
                          ),
                          const SizedBox(width: 4),
                          Text(
                            'ADHD',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: isADHDMode 
                                  ? Theme.of(context).colorScheme.primary
                                  : Colors.grey[600],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  // Create Button
                  IconButton(
                    onPressed: _showCreateCommunityDialog,
                    icon: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            Theme.of(context).colorScheme.primary,
                            Theme.of(context).colorScheme.primary.withOpacity(0.8),
                          ],
                        ),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(
                        Icons.add,
                        color: Colors.white,
                        size: 20,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            
            // Main Content
            Expanded(
              child: _isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : _allCommunities.isEmpty
                      ? _buildEmptyState()
                      : _buildMainContent(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    Theme.of(context).colorScheme.primary.withOpacity(0.1),
                    Theme.of(context).colorScheme.primary.withOpacity(0.05),
                  ],
                ),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.groups_rounded,
                size: 80,
                color: Theme.of(context).colorScheme.primary,
              ),
            ),
            const SizedBox(height: 24),
            Text(
              'Welcome to Communities',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              'Start by creating your first community\nor join existing ones',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.grey[600],
                fontSize: 16,
              ),
            ),
            const SizedBox(height: 32),
            ElevatedButton.icon(
              onPressed: _showCreateCommunityDialog,
              icon: const Icon(Icons.add_circle),
              label: const Text('Create Community'),
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(24),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMainContent() {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    return Stack(
      children: [
        // Communities List
        CustomScrollView(
          slivers: [
            // Floating Heads Section (if not searching)
            if (_showFloatingHeads && _floatingHeads.isNotEmpty)
              SliverToBoxAdapter(
                child: Container(
                  height: MediaQuery.of(context).size.height * 0.3,
                  margin: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Theme.of(context).colorScheme.primary.withOpacity(0.05),
                        Colors.transparent,
                      ],
                    ),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: Theme.of(context).colorScheme.primary.withOpacity(0.1),
                    ),
                  ),
                  child: Stack(
                    children: _floatingHeads.map((community) {
                      final position = _headPositions[community.id] ?? Offset.zero;
                      return AnimatedPositioned(
                        duration: const Duration(milliseconds: 16),
                        left: position.dx,
                        top: position.dy,
                        child: GestureDetector(
                          onTap: () => _navigateToCommunity(community),
                          child: Container(
                            width: 70,
                            height: 50,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(12),
                              boxShadow: [
                                BoxShadow(
                                  color: Theme.of(context).colorScheme.primary.withOpacity(0.3),
                                  blurRadius: 8,
                                  spreadRadius: 1,
                                ),
                              ],
                            ),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(12),
                              child: Image.network(
                                community.headImageUrl,
                                fit: BoxFit.cover,
                                errorBuilder: (context, error, stackTrace) => Container(
                                  color: Theme.of(context).colorScheme.primary,
                                  child: const Icon(Icons.group, color: Colors.white, size: 24),
                                ),
                              ),
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ),
              ),
            
            // Section Title
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                child: Row(
                  children: [
                    Text(
                      _showFloatingHeads ? 'All Communities' : 'Search Results',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: isDark ? Colors.white : Colors.black87,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                      decoration: BoxDecoration(
                        color: Theme.of(context).colorScheme.primary.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        '${_filteredCommunities.length}',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: Theme.of(context).colorScheme.primary,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            
            // Communities Grid
            SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              sliver: SliverGrid(
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  childAspectRatio: 0.85,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                ),
                delegate: SliverChildBuilderDelegate(
                  (context, index) {
                    final community = _filteredCommunities[index];
                    final isOwner = FirebaseAuth.instance.currentUser?.uid == community.authorId;
                    
                    return GestureDetector(
                      onTap: () => _navigateToCommunity(community),
                      onLongPress: isOwner ? () => _deleteCommunity(community) : null,
                      child: Container(
                        decoration: BoxDecoration(
                          color: isDark ? const Color(0xFF1B1B1F) : Colors.white,
                          borderRadius: BorderRadius.circular(16),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.05),
                              blurRadius: 10,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Community Image
                            Container(
                              height: 120,
                              decoration: BoxDecoration(
                                borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
                                image: DecorationImage(
                                  image: NetworkImage(community.headImageUrl),
                                  fit: BoxFit.cover,
                                ),
                              ),
                              child: Stack(
                                children: [
                                  // Gradient Overlay
                                  Container(
                                    decoration: BoxDecoration(
                                      borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
                                      gradient: LinearGradient(
                                        begin: Alignment.topCenter,
                                        end: Alignment.bottomCenter,
                                        colors: [
                                          Colors.transparent,
                                          Colors.black.withOpacity(0.5),
                                        ],
                                      ),
                                    ),
                                  ),
                                  // Owner Badge
                                  if (isOwner)
                                    Positioned(
                                      top: 8,
                                      right: 8,
                                      child: Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                        decoration: BoxDecoration(
                                          color: Colors.green,
                                          borderRadius: BorderRadius.circular(12),
                                        ),
                                        child: const Text(
                                          'Owner',
                                          style: TextStyle(
                                            color: Colors.white,
                                            fontSize: 10,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                            ),
                            // Community Info
                            Padding(
                              padding: const EdgeInsets.all(12),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    community.title,
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                      color: isDark ? Colors.white : Colors.black87,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  const SizedBox(height: 4),
                                  Row(
                                    children: [
                                      Icon(
                                        Icons.group,
                                        size: 16,
                                        color: Colors.grey[600],
                                      ),
                                      const SizedBox(width: 4),
                                      Text(
                                        '${community.members} members',
                                        style: TextStyle(
                                          fontSize: 12,
                                          color: Colors.grey[600],
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 8),
                                  if (isOwner)
                                    Row(
                                      children: [
                                        Expanded(
                                          child: ElevatedButton(
                                            onPressed: () => _navigateToCommunity(community),
                                            style: ElevatedButton.styleFrom(
                                              backgroundColor: Theme.of(context).colorScheme.primary,
                                              padding: const EdgeInsets.symmetric(vertical: 8),
                                              shape: RoundedRectangleBorder(
                                                borderRadius: BorderRadius.circular(8),
                                              ),
                                            ),
                                            child: const Text('Manage', style: TextStyle(fontSize: 12)),
                                          ),
                                        ),
                                        const SizedBox(width: 8),
                                        IconButton(
                                          onPressed: () => _deleteCommunity(community),
                                          icon: const Icon(Icons.delete_outline, size: 20),
                                          color: Colors.red,
                                          padding: EdgeInsets.zero,
                                          constraints: const BoxConstraints(),
                                        ),
                                      ],
                                    )
                                  else
                                    SizedBox(
                                      width: double.infinity,
                                      child: ElevatedButton(
                                        onPressed: () => _navigateToCommunity(community),
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor: Theme.of(context).colorScheme.primary,
                                          padding: const EdgeInsets.symmetric(vertical: 8),
                                          shape: RoundedRectangleBorder(
                                            borderRadius: BorderRadius.circular(8),
                                          ),
                                        ),
                                        child: const Text('Enter', style: TextStyle(fontSize: 12)),
                                      ),
                                    ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                  childCount: _filteredCommunities.length,
                ),
              ),
            ),
            
            const SliverPadding(padding: EdgeInsets.only(bottom: 16)),
          ],
        ),
      ],
    );
  }

  @override
  void dispose() {
    _searchController.dispose();
    _rotationTimer?.cancel();
    _animationController.dispose();
    super.dispose();
  }
}