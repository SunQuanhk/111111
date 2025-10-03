// lib/pages/music_page/carousel_section.dart

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'dart:ui';
import 'audio_provider.dart';
import 'song_model.dart';

class CarouselSection extends ConsumerStatefulWidget {
  final String title;
  final Query query;
  final bool showPlayCount;
  final bool isPlaylist;
  final CarouselType type;
  final Widget? headerAction;
  
  const CarouselSection({
    super.key,
    required this.title,
    required this.query,
    this.showPlayCount = false,
    this.isPlaylist = false,
    this.type = CarouselType.standard,
    this.headerAction,
  });
  
  @override
  ConsumerState<CarouselSection> createState() => _CarouselSectionState();
}

class _CarouselSectionState extends ConsumerState<CarouselSection> 
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  final PageController _pageController = PageController(viewportFraction: 0.85);
  int _currentPage = 0;
  
  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 500),
      vsync: this,
    )..forward();
    
    _pageController.addListener(() {
      setState(() {
        _currentPage = _pageController.page?.round() ?? 0;
      });
    });
  }
  
  @override
  void dispose() {
    _animationController.dispose();
    _pageController.dispose();
    super.dispose();
  }
  
  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _animationController,
      builder: (context, child) {
        return Opacity(
          opacity: _animationController.value,
          child: Transform.translate(
            offset: Offset(0, 20 * (1 - _animationController.value)),
            child: Container(
              height: _getHeightForType(),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Header
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          widget.title,
                          style: const TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        widget.headerAction ??
                        TextButton(
                          onPressed: () => _viewAll(),
                          child: const Text('View All'),
                        ),
                      ],
                    ),
                  ),
                  
                  // Content
                  Expanded(
                    child: StreamBuilder<QuerySnapshot>(
                      stream: widget.query.snapshots(),
                      builder: (context, snapshot) {
                        if (snapshot.hasError) {
                          return _buildErrorWidget();
                        }
                        
                        if (!snapshot.hasData) {
                          return _buildLoadingWidget();
                        }
                        
                        final items = snapshot.data!.docs;
                        
                        if (items.isEmpty) {
                          return _buildEmptyWidget();
                        }
                        
                        return _buildCarouselByType(items);
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
  
  Widget _buildCarouselByType(List<QueryDocumentSnapshot> items) {
    switch (widget.type) {
      case CarouselType.hero:
        return _buildHeroCarousel(items);
      case CarouselType.card:
        return _buildCardCarousel(items);
      case CarouselType.circle:
        return _buildCircleCarousel(items);
      case CarouselType.standard:
      default:
        return _buildStandardCarousel(items);
    }
  }
  
  Widget _buildHeroCarousel(List<QueryDocumentSnapshot> items) {
    return PageView.builder(
      controller: _pageController,
      itemCount: items.length,
      itemBuilder: (context, index) {
        final item = items[index];
        final isCurrentPage = index == _currentPage;
        
        return AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          margin: EdgeInsets.symmetric(
            horizontal: 8,
            vertical: isCurrentPage ? 0 : 20,
          ),
          child: HeroCarouselItem(
            data: item.data() as Map<String, dynamic>,
            isActive: isCurrentPage,
            onTap: () => _handleItemTap(item),
          ),
        );
      },
    );
  }
  
  Widget _buildCardCarousel(List<QueryDocumentSnapshot> items) {
    return ListView.builder(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      itemCount: items.length,
      itemBuilder: (context, index) {
        final item = items[index];
        
        return CardCarouselItem(
          data: item.data() as Map<String, dynamic>,
          onTap: () => _handleItemTap(item),
          onPlay: () => _playItem(item),
          onAddToQueue: () => _addToQueue(item),
        );
      },
    );
  }
  
  Widget _buildCircleCarousel(List<QueryDocumentSnapshot> items) {
    return ListView.builder(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      itemCount: items.length,
      itemBuilder: (context, index) {
        final item = items[index];
        
        return CircleCarouselItem(
          data: item.data() as Map<String, dynamic>,
          onTap: () => _handleItemTap(item),
        );
      },
    );
  }
  
  Widget _buildStandardCarousel(List<QueryDocumentSnapshot> items) {
    return ListView.builder(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      itemCount: items.length,
      itemBuilder: (context, index) {
        final item = items[index];
        final data = item.data() as Map<String, dynamic>;
        
        return GestureDetector(
          onTap: () => _handleItemTap(item),
          child: Container(
            width: 150,
            margin: const EdgeInsets.only(right: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Album art with effects
                Expanded(
                  child: Stack(
                    children: [
                      Hero(
                        tag: 'album_${item.id}',
                        child: Container(
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(12),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.2),
                                blurRadius: 10,
                                offset: const Offset(0, 5),
                              ),
                            ],
                          ),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(12),
                            child: CachedNetworkImage(
                              imageUrl: data['albumArt'] ?? data['imageUrl'] ?? '',
                              fit: BoxFit.cover,
                              placeholder: (context, url) => Container(
                                color: Colors.grey[800],
                                child: const Center(
                                  child: CircularProgressIndicator(),
                                ),
                              ),
                              errorWidget: (context, url, error) => Container(
                                color: Colors.grey[800],
                                child: const Icon(
                                  Icons.music_note,
                                  color: Colors.white,
                                  size: 50,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                      
                      // Play button overlay
                      Positioned(
                        bottom: 8,
                        right: 8,
                        child: _buildPlayButton(item),
                      ),
                      
                      // New badge
                      if (_isNew(data))
                        Positioned(
                          top: 8,
                          left: 8,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.green,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: const Text(
                              'NEW',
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
                
                const SizedBox(height: 8),
                
                // Title
                Text(
                  data['title'] ?? data['name'] ?? 'Unknown',
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 14,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                
                // Subtitle
                Text(
                  data['artist'] ?? data['description'] ?? '',
                  style: TextStyle(
                    color: Colors.grey[600],
                    fontSize: 12,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                
                // Play count
                if (widget.showPlayCount)
                  Text(
                    '${_formatPlayCount(data['playCount'] ?? 0)} plays',
                    style: TextStyle(
                      color: Colors.grey[500],
                      fontSize: 11,
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
  
  Widget _buildPlayButton(QueryDocumentSnapshot item) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () {
          HapticFeedback.lightImpact();
          _playItem(item);
        },
        borderRadius: BorderRadius.circular(20),
        child: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: Colors.purple.withOpacity(0.9),
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: Colors.purple.withOpacity(0.5),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: const Icon(
            Icons.play_arrow,
            color: Colors.white,
            size: 20,
          ),
        ),
      ),
    );
  }
  
  Widget _buildLoadingWidget() {
    return ListView.builder(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      itemCount: 5,
      itemBuilder: (context, index) {
        return Container(
          width: 150,
          margin: const EdgeInsets.only(right: 16),
          child: Column(
            children: [
              Expanded(
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.grey[800],
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Container(
                height: 14,
                color: Colors.grey[800],
              ),
              const SizedBox(height: 4),
              Container(
                height: 12,
                width: 100,
                color: Colors.grey[800],
              ),
            ],
          ),
        );
      },
    );
  }
  
  Widget _buildErrorWidget() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.error_outline,
            size: 48,
            color: Colors.red[400],
          ),
          const SizedBox(height: 8),
          const Text('Failed to load content'),
          TextButton(
            onPressed: () {
              setState(() {});
            },
            child: const Text('Retry'),
          ),
        ],
      ),
    );
  }
  
  Widget _buildEmptyWidget() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.library_music,
            size: 48,
            color: Colors.grey[400],
          ),
          const SizedBox(height: 8),
          Text(
            'No ${widget.title.toLowerCase()} yet',
            style: TextStyle(
              color: Colors.grey[600],
            ),
          ),
        ],
      ),
    );
  }
  
  double _getHeightForType() {
    switch (widget.type) {
      case CarouselType.hero:
        return 350;
      case CarouselType.card:
        return 280;
      case CarouselType.circle:
        return 180;
      case CarouselType.standard:
      default:
        return 230;
    }
  }
  
  bool _isNew(Map<String, dynamic> data) {
    if (data['releaseDate'] == null) return false;
    
    try {
      final releaseDate = (data['releaseDate'] as Timestamp).toDate();
      final daysSinceRelease = DateTime.now().difference(releaseDate).inDays;
      return daysSinceRelease <= 7;
    } catch (e) {
      return false;
    }
  }
  
  String _formatPlayCount(int count) {
    if (count >= 1000000) {
      return '${(count / 1000000).toStringAsFixed(1)}M';
    } else if (count >= 1000) {
      return '${(count / 1000).toStringAsFixed(1)}K';
    }
    return count.toString();
  }
  
  void _handleItemTap(QueryDocumentSnapshot item) {
    HapticFeedback.lightImpact();
    if (widget.isPlaylist) {
      _openPlaylist(item);
    } else {
      _playItem(item);
    }
  }
  
  void _playItem(QueryDocumentSnapshot item) {
    final song = Song.fromFirestore(item);
    ref.read(audioControllerProvider.notifier).playSong(song);
  }
  
  void _addToQueue(QueryDocumentSnapshot item) {
    final song = Song.fromFirestore(item);
    ref.read(audioControllerProvider.notifier).addToQueue(song);
    
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Added "${song.title}" to queue'),
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 2),
      ),
    );
  }
  
  void _openPlaylist(QueryDocumentSnapshot item) {
    // Navigate to playlist detail
  }
  
  void _viewAll() {
    // Navigate to view all page
  }
}

enum CarouselType { standard, hero, card, circle }

// Hero Carousel Item
class HeroCarouselItem extends StatelessWidget {
  final Map<String, dynamic> data;
  final bool isActive;
  final VoidCallback onTap;
  
  const HeroCarouselItem({
    super.key,
    required this.data,
    required this.isActive,
    required this.onTap,
  });
  
  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(isActive ? 0.4 : 0.2),
              blurRadius: isActive ? 20 : 10,
              offset: Offset(0, isActive ? 10 : 5),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(20),
          child: Stack(
            fit: StackFit.expand,
            children: [
              // Background image
              CachedNetworkImage(
                imageUrl: data['albumArt'] ?? data['imageUrl'] ?? '',
                fit: BoxFit.cover,
              ),
              
              // Gradient overlay
              Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.transparent,
                      Colors.black.withOpacity(0.8),
                    ],
                    stops: const [0.5, 1.0],
                  ),
                ),
              ),
              
              // Content
              Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.end,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.purple,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        data['genre'] ?? 'Featured',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      data['title'] ?? data['name'] ?? '',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      data['artist'] ?? data['description'] ?? '',
                      style: const TextStyle(
                        color: Colors.white70,
                        fontSize: 16,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              
              // Play button
              Positioned(
                bottom: 20,
                right: 20,
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.3),
                        blurRadius: 10,
                      ),
                    ],
                  ),
                  child: const Icon(
                    Icons.play_arrow,
                    color: Colors.purple,
                    size: 32,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// Card Carousel Item
class CardCarouselItem extends StatelessWidget {
  final Map<String, dynamic> data;
  final VoidCallback onTap;
  final VoidCallback onPlay;
  final VoidCallback onAddToQueue;
  
  const CardCarouselItem({
    super.key,
    required this.data,
    required this.onTap,
    required this.onPlay,
    required this.onAddToQueue,
  });
  
  @override
  Widget build(BuildContext context) {
    return Container(
      width: 200,
      margin: const EdgeInsets.only(right: 16),
      child: Card(
        elevation: 8,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Album art
              Expanded(
                flex: 3,
                child: Container(
                  decoration: BoxDecoration(
                    borderRadius: const BorderRadius.vertical(
                      top: Radius.circular(16),
                    ),
                    image: DecorationImage(
                      image: CachedNetworkImageProvider(
                        data['albumArt'] ?? data['imageUrl'] ?? '',
                      ),
                      fit: BoxFit.cover,
                    ),
                  ),
                ),
              ),
              
              // Info
              Expanded(
                flex: 2,
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        data['title'] ?? data['name'] ?? '',
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        data['artist'] ?? '',
                        style: TextStyle(
                          color: Colors.grey[600],
                          fontSize: 14,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const Spacer(),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          IconButton(
                            icon: const Icon(Icons.play_circle_filled),
                            color: Colors.purple,
                            onPressed: onPlay,
                            padding: EdgeInsets.zero,
                            constraints: const BoxConstraints(),
                          ),
                          IconButton(
                            icon: const Icon(Icons.add_circle_outline),
                            onPressed: onAddToQueue,
                            padding: EdgeInsets.zero,
                            constraints: const BoxConstraints(),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// Circle Carousel Item
class CircleCarouselItem extends StatelessWidget {
  final Map<String, dynamic> data;
  final VoidCallback onTap;
  
  const CircleCarouselItem({
    super.key,
    required this.data,
    required this.onTap,
  });
  
  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 120,
        margin: const EdgeInsets.only(right: 16),
        child: Column(
          children: [
            Container(
              width: 100,
              height: 100,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.2),
                    blurRadius: 10,
                    offset: const Offset(0, 5),
                  ),
                ],
                image: DecorationImage(
                  image: CachedNetworkImageProvider(
                    data['profileImage'] ?? data['imageUrl'] ?? '',
                  ),
                  fit: BoxFit.cover,
                ),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              data['name'] ?? '',
              style: const TextStyle(
                fontWeight: FontWeight.w600,
                fontSize: 14,
              ),
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}