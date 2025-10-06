import 'local_storage_service.dart';
import 'local_auth_service.dart';

class MockDataService {
  static Future<void> initializeMockData() async {
    final storage = LocalStorageService();
    await storage.init();

    // Check if data already exists
    final communities = await storage.getCommunities();
    if (communities.isNotEmpty) {
      return; // Data already initialized
    }

    // Create mock users
    final users = await _createMockUsers(storage);
    
    // Create mock communities
    final communityIds = await _createMockCommunities(storage, users);
    
    // Create mock posts for each community
    for (final communityId in communityIds) {
      await _createMockPosts(storage, communityId, users);
    }
  }

  static Future<List<String>> _createMockUsers(LocalStorageService storage) async {
    final users = [
      {
        'email': 'alice@example.com',
        'displayName': 'Alice Johnson',
        'photoURL': 'https://i.pravatar.cc/150?img=1',
        'stars': 42,
      },
      {
        'email': 'bob@example.com',
        'displayName': 'Bob Smith',
        'photoURL': 'https://i.pravatar.cc/150?img=2',
        'stars': 38,
      },
      {
        'email': 'charlie@example.com',
        'displayName': 'Charlie Davis',
        'photoURL': 'https://i.pravatar.cc/150?img=3',
        'stars': 55,
      },
      {
        'email': 'diana@example.com',
        'displayName': 'Diana Martinez',
        'photoURL': 'https://i.pravatar.cc/150?img=4',
        'stars': 67,
      },
      {
        'email': 'evan@example.com',
        'displayName': 'Evan Wilson',
        'photoURL': 'https://i.pravatar.cc/150?img=5',
        'stars': 29,
      },
    ];

    final userIds = <String>[];
    for (final userData in users) {
      final uid = storage.generateId();
      await storage.setUser(uid, userData);
      userIds.add(uid);
    }

    return userIds;
  }

  static Future<List<String>> _createMockCommunities(
    LocalStorageService storage,
    List<String> userIds,
  ) async {
    final communities = [
      {
        'title': 'Flutter Developers',
        'description': 'A community for Flutter enthusiasts and developers',
        'authorId': userIds[0],
        'headImageUrl': 'https://picsum.photos/seed/flutter/400/200',
        'members': 1250,
        'isActive': true,
      },
      {
        'title': 'Game Dev Hub',
        'description': 'Share your game development projects and ideas',
        'authorId': userIds[1],
        'headImageUrl': 'https://picsum.photos/seed/gamedev/400/200',
        'members': 890,
        'isActive': true,
      },
      {
        'title': 'Photography Lovers',
        'description': 'Share and discuss amazing photographs',
        'authorId': userIds[2],
        'headImageUrl': 'https://picsum.photos/seed/photography/400/200',
        'members': 2100,
        'isActive': true,
      },
      {
        'title': 'Cooking Adventures',
        'description': 'Recipes, tips, and culinary experiments',
        'authorId': userIds[0],
        'headImageUrl': 'https://picsum.photos/seed/cooking/400/200',
        'members': 1580,
        'isActive': true,
      },
      {
        'title': 'Fitness & Health',
        'description': 'Stay fit, stay healthy, stay motivated',
        'authorId': userIds[3],
        'headImageUrl': 'https://picsum.photos/seed/fitness/400/200',
        'members': 3200,
        'isActive': true,
      },
      {
        'title': 'Book Club',
        'description': 'Discuss your favorite books and discover new ones',
        'authorId': userIds[4],
        'headImageUrl': 'https://picsum.photos/seed/books/400/200',
        'members': 750,
        'isActive': true,
      },
      {
        'title': 'Travel Diaries',
        'description': 'Share your travel experiences and get recommendations',
        'authorId': userIds[1],
        'headImageUrl': 'https://picsum.photos/seed/travel/400/200',
        'members': 1920,
        'isActive': true,
      },
      {
        'title': 'Music Production',
        'description': 'For producers, musicians, and music lovers',
        'authorId': userIds[2],
        'headImageUrl': 'https://picsum.photos/seed/music/400/200',
        'members': 1100,
        'isActive': true,
      },
    ];

    final communityIds = <String>[];
    for (final communityData in communities) {
      final communityId = await storage.addCommunity(communityData);
      communityIds.add(communityId);
      
      // Set owner role
      await storage.setUserRole(
        communityId,
        communityData['authorId'] as String,
        'owner',
      );
      
      // Add some moderators randomly
      if (userIds.length > 3) {
        await storage.setUserRole(communityId, userIds[3], 'mod');
      }
    }

    return communityIds;
  }

  static Future<void> _createMockPosts(
    LocalStorageService storage,
    String communityId,
    List<String> userIds,
  ) async {
    final postContents = [
      {
        'text': 'Just finished building my first Flutter app! So excited to share it with you all. What features should I add next?',
        'images': [],
      },
      {
        'text': 'Check out this amazing sunset I captured yesterday! The colors were absolutely stunning.',
        'images': ['https://picsum.photos/seed/sunset1/800/600'],
      },
      {
        'text': 'Working on a new game mechanic. Here\'s a sneak peek of the prototype. What do you think?',
        'images': ['https://picsum.photos/seed/game1/800/600'],
      },
      {
        'text': 'Made this delicious pasta dish tonight. Recipe in comments!',
        'images': ['https://picsum.photos/seed/food1/800/600'],
      },
      {
        'text': 'Just finished reading this incredible book. Highly recommend it to anyone interested in sci-fi!',
        'images': [],
      },
      {
        'text': 'Morning workout done! Remember, consistency is key. You got this! 💪',
        'images': [],
      },
    ];

    // Create 3-5 posts for each community
    final numPosts = 3 + (communityId.hashCode % 3);
    for (var i = 0; i < numPosts; i++) {
      final postData = postContents[i % postContents.length];
      final authorId = userIds[i % userIds.length];
      
      final postId = await storage.addPost(communityId, {
        'authorId': authorId,
        'text': postData['text'],
        'images': postData['images'],
        'likes': (i + 1) * 5,
        'comments': i * 2,
      });

      // Add some likes
      for (var j = 0; j < (i + 1) * 5 && j < userIds.length; j++) {
        await storage.likePost(communityId, postId, userIds[j % userIds.length]);
      }

      // Add some comments
      for (var j = 0; j < i * 2; j++) {
        final commentAuthorId = userIds[j % userIds.length];
        await storage.addComment(communityId, postId, {
          'authorId': commentAuthorId,
          'text': _getRandomComment(j),
        });
      }
    }
  }

  static String _getRandomComment(int index) {
    final comments = [
      'Great work! Keep it up!',
      'This is amazing! 🎉',
      'Thanks for sharing this!',
      'I love this idea!',
      'Can you share more details?',
      'Wow, impressive!',
      'This is exactly what I needed!',
      'Awesome content!',
      'Really inspiring!',
      'Looking forward to more updates!',
    ];
    return comments[index % comments.length];
  }

  // Helper to reset all data (useful for testing)
  static Future<void> clearAllData() async {
    final storage = LocalStorageService();
    await storage.init();
    // Note: You'd need to implement a clearAll method in LocalStorageService
    // or manually remove all keys
  }

  // Auto-login as first mock user
  static Future<void> autoLoginMockUser() async {
    final auth = LocalAuthService();
    await auth.init();
    
    if (auth.currentUser == null) {
      try {
        await auth.signInWithEmailAndPassword(
          'alice@example.com',
          'password123',
        );
      } catch (e) {
        print('Auto-login failed: $e');
      }
    }
  }
}