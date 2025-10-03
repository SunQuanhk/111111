// lib/pages/music_page/search_music_page.dart

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_staggered_animations/flutter_staggered_animations.dart';
import 'dart:async';

class EnhancedSearchMusicPage extends ConsumerStatefulWidget {
  const EnhancedSearchMusicPage({super.key});
  
  @override
  ConsumerState<EnhancedSearchMusicPage> createState() => _EnhancedSearchMusicPageState();
}

class _EnhancedSearchMusicPageState extends ConsumerState<EnhancedSearchMusicPage> 
    with TickerProviderStateMixin {
  final TextEditingController _searchController = TextEditingController();
  final FocusNode _focusNode = FocusNode();
  late TabController _tabController;
  
  String _searchQuery = '';
  Timer? _debounceTimer;
  List<String> _recentSearches = [];
  List<String> _trendingSearches = [];
  
  SearchFilter _currentFilter = SearchFilter.all;
  final List<String> _selectedGenres = [];
  RangeValues _yearRange = const RangeValues(2000, 2024);
  
  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 5, vsync: this);
    _loadRecentSearches();
    _loadTrendingSearches();
    _focusNode.requestFocus();
  }
  
  @override
  void dispose() {
    _searchController.dispose();
    _focusNode.dispose();
    _tabController.dispose();
    _debounceTimer?.cancel();
    super.dispose();
  }
  
  void _loadRecentSearches() {
    // Load from local storage
    setState(() {
      _recentSearches = [
        'Taylor Swift',
        'Chill vibes',
        'Workout playlist',
        '80s hits',
        'Jazz classics',
      ];
    });
  }
  
  void _loadTrendingSearches() {
    setState(() {
      _trendingSearches = [
        'New releases 2024',
        'Top 100',
        'Viral TikTok',
        'Summer hits',
        'Lo-fi beats',
        'K-pop',
        'Latin music',
        'EDM festival',
      ];
    });
  }
  
  void _onSearchChanged(String value) {
    _debounceTimer?.cancel();
    _debounceTimer = Timer(const Duration(milliseconds: 300), () {
      setState(() {
        _searchQuery = value;
      });
    });
  }
  
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            // Search Header
            _buildSearchHeader(),
            
            // Filter Chips
            if (_searchQuery.isNotEmpty)
              _buildFilterChips(),
            
            // Content
            Expanded(
              child: _searchQuery.isEmpty
                ? _buildSearchSuggestions()
                : _buildSearchResults(),
            ),
          ],
        ),
      ),
    );
  }
  
  Widget _buildSearchHeader() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).scaffoldBackgroundColor,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            children: [
              IconButton(
                icon: const Icon(Icons.arrow_back),
                onPressed: () => Navigator.pop(context),
              ),
              Expanded(
                child: Container(
                  height: 48,
                  decoration: BoxDecoration(
                    color: Colors.grey[200],
                    borderRadius: BorderRadius.circular(24),
                  ),
                  child: TextField(
                    controller: _searchController,
                    focusNode: _focusNode,
                    onChanged: _onSearchChanged,
                    decoration: InputDecoration(
                      hintText: 'Search songs, artists, albums...',
                      border: InputBorder.none,
                      prefixIcon: const Icon(Icons.search),
                      suffixIcon: _searchController.text.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.clear),
                            onPressed: () {
                              _searchController.clear();
                              setState(() {
                                _searchQuery = '';
                              });
                            },
                          )
                        : IconButton(
                            icon: const Icon(Icons.mic),
                            onPressed: _startVoiceSearch,
                          ),
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 14,
                      ),
                    ),
                  ),
                ),
              ),
              IconButton(
                icon: const Icon(Icons.tune),
                onPressed: _showAdvancedFilters,
              ),
            ],
          ),
        ],
      ),
    );
  }
  
  Widget _buildFilterChips() {
    return Container(
      height: 50,
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        children: [
          _buildFilterChip('All', SearchFilter.all),
          _buildFilterChip('Songs', SearchFilter.songs),
          _buildFilterChip('Artists', SearchFilter.artists),
          _buildFilterChip('Albums', SearchFilter.albums),
          _buildFilterChip('Playlists', SearchFilter.playlists),
          _buildFilterChip('Podcasts', SearchFilter.podcasts),
        ],
      ),
    );
  }
  
  Widget _buildFilterChip(String label, SearchFilter filter) {
    final isSelected = _currentFilter == filter;
    
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: FilterChip(
        label: Text(label),
        selected: isSelected,
        onSelected: (selected) {
          setState(() {
            _currentFilter = filter;
          });
        },
        selectedColor: Colors.purple,
        labelStyle: TextStyle(
          color: isSelected ? Colors.white : null,
        ),
      ),
    );
  }
  
  Widget _buildSearchSuggestions() {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        // Recent Searches
        if (_recentSearches.isNotEmpty) ...[
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Recent Searches',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              TextButton(
                onPressed: _clearRecentSearches,
                child: const Text('Clear'),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: _recentSearches.map((search) {
              return GestureDetector(
                onTap: () {
                  _searchController.text = search;
                  _onSearchChanged(search);
                },
                child: Chip(
                  label: Text(search),
                  deleteIcon: const Icon(Icons.close, size: 18),
                  onDeleted: () => _removeRecentSearch(search),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 24),
        ],
        
        // Trending Searches
        const Text(
          'Trending',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 12),
        ...AnimationConfiguration.toStaggeredList(
          duration: const Duration(milliseconds: 375),
          childAnimationBuilder: (widget) => SlideAnimation(
            verticalOffset: 50.0,
            child: FadeInAnimation(child: widget),
          ),
          children: _trendingSearches.map((search) {
            final index = _trendingSearches.indexOf(search);
            return ListTile(
              leading: Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      Colors.primaries[index % Colors.primaries.length],
                      Colors.primaries[(index + 1) % Colors.primaries.length],
                    ],
                  ),
                  shape: BoxShape.circle,
                ),
                child: Center(
                  child: Text(
                    '#${index + 1}',
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
              title: Text(search),
              trailing: const Icon(Icons.trending_up),
              onTap: () {
                _searchController.text = search;
                _onSearchChanged(search);
              },
            );
          }).toList(),
        ),
        
        // Browse Categories
        const SizedBox(height: 24),
        const Text(
          'Browse Categories',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 12),
        GridView.count(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisCount: 2,
          mainAxisSpacing: 16,
          crossAxisSpacing: 16,
          childAspectRatio: 16 / 9,
          children: [
            _buildCategoryCard('Pop', Colors.pink, Icons.star),
            _buildCategoryCard('Rock', Colors.red, Icons.electric_bolt),
            _buildCategoryCard('Hip Hop', Colors.purple, Icons.mic),
            _buildCategoryCard('Electronic', Colors.blue, Icons.computer),
            _buildCategoryCard('Jazz', Colors.orange, Icons.piano),
            _buildCategoryCard('Classical', Colors.brown, Icons.music_note),
          ],
        ),
      ],
    );
  }
  
  Widget _buildCategoryCard(String title, Color color, IconData icon) {
    return GestureDetector(
      onTap: () {
        _searchController.text = title;
        _onSearchChanged(title);
      },
      child: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [color.withOpacity(0.8), color],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, color: Colors.white, size: 32),
              const SizedBox(height: 8),
              Text(
                title,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
  
  Widget _buildSearchResults() {
    return Column(
      children: [
        // Tab Bar
        TabBar(
          controller: _tabController,
          isScrollable: true,
          tabs: const [
            Tab(text: 'Top'),
            Tab(text: 'Songs'),
            Tab(text: 'Artists'),
            Tab(text: 'Albums'),
            Tab(text: 'Playlists'),
          ],
        ),
        
        // Tab Content
        Expanded(
          child: TabBarView(
            controller: _tabController,
            children: [
              _buildTopResults(),
              _buildSongResults(),
              _buildArtistResults(),
              _buildAlbumResults(),
              _buildPlaylistResults(),
            ],
          ),
        ),
      ],
    );
  }
  
  Widget _buildTopResults() {
    return StreamBuilder<QuerySnapshot>(
      stream: _getSearchQuery(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }
        
        final results = snapshot.data!.docs;
        
        if (results.isEmpty) {
          return _buildNoResults();
        }
        
        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: results.length,
          itemBuilder: (context, index) {
            final data = results[index].data() as Map<String, dynamic>;
            return SearchResultItem(data: data);
          },
        );
      },
    );
  }
  
  Widget _buildSongResults() {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
        .collection('songs')
        .where('searchTerms', arrayContains: _searchQuery.toLowerCase())
        .limit(50)
        .snapshots(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }
        
        final songs = snapshot.data!.docs;
        
        if (songs.isEmpty) {
          return _buildNoResults();
        }
        
        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: songs.length,
          itemBuilder: (context, index) {
            final song = songs[index].data() as Map<String, dynamic>;
            return ListTile(
              leading: Container(
                width: 50,
                height: 50,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(8),
                  image: DecorationImage(
                    image: NetworkImage(song['albumArt'] ?? ''),
                    fit: BoxFit.cover,
                  ),
                ),
              ),
              title: Text(
                song['title'] ?? '',
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
              subtitle: Text(song['artist'] ?? ''),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    _formatDuration(song['duration'] ?? 0),
                    style: TextStyle(
                      color: Colors.grey[600],
                      fontSize: 12,
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton(
                    icon: const Icon(Icons.more_vert),
                    onPressed: () {},
                  ),
                ],
              ),
              onTap: () {
                // Play song
              },
            );
          },
        );
      },
    );
  }
  
  Widget _buildArtistResults() {
    return GridView.builder(
      padding: const EdgeInsets.all(16),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 16,
        mainAxisSpacing: 16,
        childAspectRatio: 0.8,
      ),
      itemCount: 20,
      itemBuilder: (context, index) {
        return Column(
          children: [
            Expanded(
              child: Container(
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  image: DecorationImage(
                    image: NetworkImage('https://picsum.photos/200'),
                    fit: BoxFit.cover,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Artist ${index + 1}',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            Text(
              '${index * 123}K followers',
              style: TextStyle(
                color: Colors.grey[600],
                fontSize: 12,
              ),
            ),
          ],
        );
      },
    );
  }
  
  Widget _buildAlbumResults() {
    return GridView.builder(
      padding: const EdgeInsets.all(16),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 16,
        mainAxisSpacing: 16,
      ),
      itemCount: 20,
      itemBuilder: (context, index) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  image: const DecorationImage(
                    image: NetworkImage('https://picsum.photos/200'),
                    fit: BoxFit.cover,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Album ${index + 1}',
              style: const TextStyle(fontWeight: FontWeight.bold),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            Text(
              'Artist Name',
              style: TextStyle(
                color: Colors.grey[600],
                fontSize: 12,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        );
      },
    );
  }
  
  Widget _buildPlaylistResults() {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: 15,
      itemBuilder: (context, index) {
        return Card(
          margin: const EdgeInsets.only(bottom: 12),
          child: ListTile(
            leading: Container(
              width: 60,
              height: 60,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(8),
                gradient: LinearGradient(
                  colors: [
                    Colors.primaries[index % Colors.primaries.length],
                    Colors.primaries[(index + 1) % Colors.primaries.length],
                  ],
                ),
              ),
              child: const Icon(Icons.playlist_play, color: Colors.white),
            ),
            title: Text('Playlist ${index + 1}'),
            subtitle: Text('${20 + index} songs • By User'),
            trailing: IconButton(
              icon: const Icon(Icons.play_arrow),
              onPressed: () {},
            ),
          ),
        );
      },
    );
  }
  
  Widget _buildNoResults() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.search_off,
            size: 80,
            color: Colors.grey[400],
          ),
          const SizedBox(height: 16),
          Text(
            'No results for "$_searchQuery"',
            style: TextStyle(
              fontSize: 18,
              color: Colors.grey[600],
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Try searching for something else',
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey[500],
            ),
          ),
        ],
      ),
    );
  }
  
  Stream<QuerySnapshot> _getSearchQuery() {
    switch (_currentFilter) {
      case SearchFilter.songs:
        return FirebaseFirestore.instance
          .collection('songs')
          .where('searchTerms', arrayContains: _searchQuery.toLowerCase())
          .limit(50)
          .snapshots();
      case SearchFilter.artists:
        return FirebaseFirestore.instance
          .collection('artists')
          .where('searchTerms', arrayContains: _searchQuery.toLowerCase())
          .limit(50)
          .snapshots();
      case SearchFilter.albums:
        return FirebaseFirestore.instance
          .collection('albums')
          .where('searchTerms', arrayContains: _searchQuery.toLowerCase())
          .limit(50)
          .snapshots();
      case SearchFilter.playlists:
        return FirebaseFirestore.instance
          .collection('playlists')
          .where('searchTerms', arrayContains: _searchQuery.toLowerCase())
          .limit(50)
          .snapshots();
      case SearchFilter.podcasts:
        return FirebaseFirestore.instance
          .collection('podcasts')
          .where('searchTerms', arrayContains: _searchQuery.toLowerCase())
          .limit(50)
          .snapshots();
      case SearchFilter.all:
      default:
        return FirebaseFirestore.instance
          .collectionGroup('searchable')
          .where('searchTerms', arrayContains: _searchQuery.toLowerCase())
          .limit(50)
          .snapshots();
    }
  }
  
  void _startVoiceSearch() {
    // Implement voice search
  }
  
  void _showAdvancedFilters() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => AdvancedFiltersSheet(
        selectedGenres: _selectedGenres,
        yearRange: _yearRange,
        onApply: (genres, years) {
          setState(() {
            _selectedGenres.clear();
            _selectedGenres.addAll(genres);
            _yearRange = years;
          });
        },
      ),
    );
  }
  
  void _clearRecentSearches() {
    setState(() {
      _recentSearches.clear();
    });
  }
  
  void _removeRecentSearch(String search) {
    setState(() {
      _recentSearches.remove(search);
    });
  }
  
  String _formatDuration(int seconds) {
    final minutes = seconds ~/ 60;
    final remainingSeconds = seconds % 60;
    return '$minutes:${remainingSeconds.toString().padLeft(2, '0')}';
  }
}

enum SearchFilter { all, songs, artists, albums, playlists, podcasts }

class SearchResultItem extends StatelessWidget {
  final Map<String, dynamic> data;
  
  const SearchResultItem({super.key, required this.data});
  
  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        leading: Container(
          width: 60,
          height: 60,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(8),
            image: DecorationImage(
              image: NetworkImage(data['imageUrl'] ?? ''),
              fit: BoxFit.cover,
            ),
          ),
        ),
        title: Text(
          data['title'] ?? data['name'] ?? '',
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
        subtitle: Text(data['type'] ?? ''),
        trailing: IconButton(
          icon: const Icon(Icons.play_arrow),
          onPressed: () {},
        ),
      ),
    );
  }
}

class AdvancedFiltersSheet extends StatefulWidget {
  final List<String> selectedGenres;
  final RangeValues yearRange;
  final Function(List<String>, RangeValues) onApply;
  
  const AdvancedFiltersSheet({
    super.key,
    required this.selectedGenres,
    required this.yearRange,
    required this.onApply,
  });
  
  @override
  State<AdvancedFiltersSheet> createState() => _AdvancedFiltersSheetState();
}

class _AdvancedFiltersSheetState extends State<AdvancedFiltersSheet> {
  late List<String> _selectedGenres;
  late RangeValues _yearRange;
  
  final List<String> _genres = [
    'Pop', 'Rock', 'Hip Hop', 'Electronic', 'Jazz', 'Classical',
    'Country', 'R&B', 'Latin', 'Metal', 'Indie', 'K-Pop',
  ];
  
  @override
  void initState() {
    super.initState();
    _selectedGenres = List.from(widget.selectedGenres);
    _yearRange = widget.yearRange;
  }
  
  @override
  Widget build(BuildContext context) {
    return Container(
      height: MediaQuery.of(context).size.height * 0.7,
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.grey[400],
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: 20),
          const Text(
            'Advanced Filters',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 24),
          
          // Genres
          const Text(
            'Genres',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: _genres.map((genre) {
              final isSelected = _selectedGenres.contains(genre);
              return FilterChip(
                label: Text(genre),
                selected: isSelected,
                onSelected: (selected) {
                  setState(() {
                    if (selected) {
                      _selectedGenres.add(genre);
                    } else {
                      _selectedGenres.remove(genre);
                    }
                  });
                },
              );
            }).toList(),
          ),
          
          const SizedBox(height: 24),
          
          // Year Range
          const Text(
            'Release Year',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('${_yearRange.start.round()}'),
              Text('${_yearRange.end.round()}'),
            ],
          ),
          RangeSlider(
            values: _yearRange,
            min: 1950,
            max: 2024,
            divisions: 74,
            labels: RangeLabels(
              _yearRange.start.round().toString(),
              _yearRange.end.round().toString(),
            ),
            onChanged: (values) {
              setState(() {
                _yearRange = values;
              });
            },
          ),
          
          const Spacer(),
          
          // Buttons
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () {
                    setState(() {
                      _selectedGenres.clear();
                      _yearRange = const RangeValues(2000, 2024);
                    });
                  },
                  child: const Text('Reset'),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: ElevatedButton(
                  onPressed: () {
                    widget.onApply(_selectedGenres, _yearRange);
                    Navigator.pop(context);
                  },
                  child: const Text('Apply Filters'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}