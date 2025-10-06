import 'dart:convert';
import 'dart:math';
import 'package:shared_preferences/shared_preferences.dart';

class LocalStorageService {
  static final LocalStorageService _instance = LocalStorageService._internal();
  factory LocalStorageService() => _instance;
  LocalStorageService._internal();

  SharedPreferences? _prefs;

  Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
  }

  // Generate unique ID
  String generateId() {
    return DateTime.now().millisecondsSinceEpoch.toString() + 
           Random().nextInt(10000).toString();
  }

  // USERS
  Future<Map<String, dynamic>?> getUser(String uid) async {
    final usersJson = _prefs?.getString('users') ?? '{}';
    final users = json.decode(usersJson) as Map<String, dynamic>;
    return users[uid] as Map<String, dynamic>?;
  }

  Future<void> setUser(String uid, Map<String, dynamic> userData) async {
    final usersJson = _prefs?.getString('users') ?? '{}';
    final users = json.decode(usersJson) as Map<String, dynamic>;
    users[uid] = userData;
    await _prefs?.setString('users', json.encode(users));
  }

  Future<void> updateUser(String uid, Map<String, dynamic> updates) async {
    final user = await getUser(uid);
    if (user != null) {
      user.addAll(updates);
      await setUser(uid, user);
    }
  }

  Future<Map<String, dynamic>?> getUserByEmail(String email) async {
    final usersJson = _prefs?.getString('users') ?? '{}';
    final users = json.decode(usersJson) as Map<String, dynamic>;
    for (var entry in users.entries) {
      final user = entry.value as Map<String, dynamic>;
      if (user['email'] == email) {
        return {'uid': entry.key, ...user};
      }
    }
    return null;
  }

  // COMMUNITIES
  Future<List<Map<String, dynamic>>> getCommunities({
    bool? isActive,
    int? limit,
  }) async {
    final communitiesJson = _prefs?.getString('communities') ?? '{}';
    final communities = json.decode(communitiesJson) as Map<String, dynamic>;
    
    var result = communities.entries.map((e) {
      return {'id': e.key, ...e.value as Map<String, dynamic>};
    }).toList();

    if (isActive != null) {
      result = result.where((c) => c['isActive'] == isActive).toList();
    }

    result.sort((a, b) {
      final aTime = a['createdAt'] ?? 0;
      final bTime = b['createdAt'] ?? 0;
      return bTime.compareTo(aTime);
    });

    if (limit != null && result.length > limit) {
      result = result.sublist(0, limit);
    }

    return result;
  }

  Future<Map<String, dynamic>?> getCommunity(String id) async {
    final communitiesJson = _prefs?.getString('communities') ?? '{}';
    final communities = json.decode(communitiesJson) as Map<String, dynamic>;
    final community = communities[id] as Map<String, dynamic>?;
    return community != null ? {'id': id, ...community} : null;
  }

  Future<String> addCommunity(Map<String, dynamic> data) async {
    final id = generateId();
    final communitiesJson = _prefs?.getString('communities') ?? '{}';
    final communities = json.decode(communitiesJson) as Map<String, dynamic>;
    communities[id] = {
      ...data,
      'createdAt': DateTime.now().millisecondsSinceEpoch,
      'updatedAt': DateTime.now().millisecondsSinceEpoch,
    };
    await _prefs?.setString('communities', json.encode(communities));
    return id;
  }

  Future<void> updateCommunity(String id, Map<String, dynamic> updates) async {
    final communitiesJson = _prefs?.getString('communities') ?? '{}';
    final communities = json.decode(communitiesJson) as Map<String, dynamic>;
    if (communities.containsKey(id)) {
      communities[id] = {
        ...communities[id] as Map<String, dynamic>,
        ...updates,
        'updatedAt': DateTime.now().millisecondsSinceEpoch,
      };
      await _prefs?.setString('communities', json.encode(communities));
    }
  }

  Future<void> deleteCommunity(String id) async {
    final communitiesJson = _prefs?.getString('communities') ?? '{}';
    final communities = json.decode(communitiesJson) as Map<String, dynamic>;
    communities.remove(id);
    await _prefs?.setString('communities', json.encode(communities));
    
    // Also delete related data
    await _prefs?.remove('posts_$id');
    await _prefs?.remove('roles_$id');
  }

  // POSTS
  Future<List<Map<String, dynamic>>> getPosts(
    String communityId, {
    int? limit,
    String? startAfter,
  }) async {
    final postsJson = _prefs?.getString('posts_$communityId') ?? '{}';
    final posts = json.decode(postsJson) as Map<String, dynamic>;
    
    var result = posts.entries.map((e) {
      return {'id': e.key, ...e.value as Map<String, dynamic>};
    }).toList();

    result.sort((a, b) {
      final aTime = a['createdAt'] ?? 0;
      final bTime = b['createdAt'] ?? 0;
      return bTime.compareTo(aTime);
    });

    if (startAfter != null) {
      final index = result.indexWhere((p) => p['id'] == startAfter);
      if (index >= 0 && index < result.length - 1) {
        result = result.sublist(index + 1);
      } else {
        result = [];
      }
    }

    if (limit != null && result.length > limit) {
      result = result.sublist(0, limit);
    }

    return result;
  }

  Future<String> addPost(String communityId, Map<String, dynamic> data) async {
    final id = generateId();
    final postsJson = _prefs?.getString('posts_$communityId') ?? '{}';
    final posts = json.decode(postsJson) as Map<String, dynamic>;
    posts[id] = {
      ...data,
      'createdAt': DateTime.now().millisecondsSinceEpoch,
    };
    await _prefs?.setString('posts_$communityId', json.encode(posts));
    return id;
  }

  Future<void> updatePost(String communityId, String postId, Map<String, dynamic> updates) async {
    final postsJson = _prefs?.getString('posts_$communityId') ?? '{}';
    final posts = json.decode(postsJson) as Map<String, dynamic>;
    if (posts.containsKey(postId)) {
      posts[postId] = {
        ...posts[postId] as Map<String, dynamic>,
        ...updates,
        'updatedAt': DateTime.now().millisecondsSinceEpoch,
      };
      await _prefs?.setString('posts_$communityId', json.encode(posts));
    }
  }

  Future<void> deletePost(String communityId, String postId) async {
    final postsJson = _prefs?.getString('posts_$communityId') ?? '{}';
    final posts = json.decode(postsJson) as Map<String, dynamic>;
    posts.remove(postId);
    await _prefs?.setString('posts_$communityId', json.encode(posts));
    
    // Also delete comments and likes
    await _prefs?.remove('comments_${communityId}_$postId');
    await _prefs?.remove('likes_${communityId}_$postId');
  }

  // COMMENTS
  Future<List<Map<String, dynamic>>> getComments(String communityId, String postId) async {
    final commentsJson = _prefs?.getString('comments_${communityId}_$postId') ?? '{}';
    final comments = json.decode(commentsJson) as Map<String, dynamic>;
    
    var result = comments.entries.map((e) {
      return {'id': e.key, ...e.value as Map<String, dynamic>};
    }).toList();

    result.sort((a, b) {
      final aTime = a['createdAt'] ?? 0;
      final bTime = b['createdAt'] ?? 0;
      return aTime.compareTo(bTime);
    });

    return result;
  }

  Future<String> addComment(String communityId, String postId, Map<String, dynamic> data) async {
    final id = generateId();
    final commentsJson = _prefs?.getString('comments_${communityId}_$postId') ?? '{}';
    final comments = json.decode(commentsJson) as Map<String, dynamic>;
    comments[id] = {
      ...data,
      'createdAt': DateTime.now().millisecondsSinceEpoch,
    };
    await _prefs?.setString('comments_${communityId}_$postId', json.encode(comments));
    return id;
  }

  Future<void> deleteComment(String communityId, String postId, String commentId) async {
    final commentsJson = _prefs?.getString('comments_${communityId}_$postId') ?? '{}';
    final comments = json.decode(commentsJson) as Map<String, dynamic>;
    comments.remove(commentId);
    await _prefs?.setString('comments_${communityId}_$postId', json.encode(comments));
  }

  // LIKES
  Future<bool> isPostLiked(String communityId, String postId, String userId) async {
    final likesJson = _prefs?.getString('likes_${communityId}_$postId') ?? '{}';
    final likes = json.decode(likesJson) as Map<String, dynamic>;
    return likes.containsKey(userId);
  }

  Future<void> likePost(String communityId, String postId, String userId) async {
    final likesJson = _prefs?.getString('likes_${communityId}_$postId') ?? '{}';
    final likes = json.decode(likesJson) as Map<String, dynamic>;
    likes[userId] = {'timestamp': DateTime.now().millisecondsSinceEpoch};
    await _prefs?.setString('likes_${communityId}_$postId', json.encode(likes));
  }

  Future<void> unlikePost(String communityId, String postId, String userId) async {
    final likesJson = _prefs?.getString('likes_${communityId}_$postId') ?? '{}';
    final likes = json.decode(likesJson) as Map<String, dynamic>;
    likes.remove(userId);
    await _prefs?.setString('likes_${communityId}_$postId', json.encode(likes));
  }

  // ROLES
  Future<String?> getUserRole(String communityId, String userId) async {
    final rolesJson = _prefs?.getString('roles_$communityId') ?? '{}';
    final roles = json.decode(rolesJson) as Map<String, dynamic>;
    final role = roles[userId] as Map<String, dynamic>?;
    return role?['role'] as String?;
  }

  Future<void> setUserRole(String communityId, String userId, String role) async {
    final rolesJson = _prefs?.getString('roles_$communityId') ?? '{}';
    final roles = json.decode(rolesJson) as Map<String, dynamic>;
    roles[userId] = {
      'role': role,
      'addedAt': DateTime.now().millisecondsSinceEpoch,
    };
    await _prefs?.setString('roles_$communityId', json.encode(roles));
  }

  Future<void> removeUserRole(String communityId, String userId) async {
    final rolesJson = _prefs?.getString('roles_$communityId') ?? '{}';
    final roles = json.decode(rolesJson) as Map<String, dynamic>;
    roles.remove(userId);
    await _prefs?.setString('roles_$communityId', json.encode(roles));
  }

  Future<List<String>> getModerators(String communityId) async {
    final rolesJson = _prefs?.getString('roles_$communityId') ?? '{}';
    final roles = json.decode(rolesJson) as Map<String, dynamic>;
    return roles.entries
        .where((e) => (e.value as Map<String, dynamic>)['role'] == 'mod')
        .map((e) => e.key)
        .toList();
  }

  // NOTIFICATIONS
  Future<List<Map<String, dynamic>>> getNotifications(String userId) async {
    final notificationsJson = _prefs?.getString('notifications_$userId') ?? '{}';
    final notifications = json.decode(notificationsJson) as Map<String, dynamic>;
    
    var result = notifications.entries.map((e) {
      return {'id': e.key, ...e.value as Map<String, dynamic>};
    }).toList();

    result = result.where((n) => n['read'] == false).toList();
    result.sort((a, b) {
      final aTime = a['createdAt'] ?? 0;
      final bTime = b['createdAt'] ?? 0;
      return bTime.compareTo(aTime);
    });

    return result.take(10).toList();
  }

  Future<void> markNotificationAsRead(String userId, String notificationId) async {
    final notificationsJson = _prefs?.getString('notifications_$userId') ?? '{}';
    final notifications = json.decode(notificationsJson) as Map<String, dynamic>;
    if (notifications.containsKey(notificationId)) {
      notifications[notificationId] = {
        ...notifications[notificationId] as Map<String, dynamic>,
        'read': true,
      };
      await _prefs?.setString('notifications_$userId', json.encode(notifications));
    }
  }
}