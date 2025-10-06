import 'dart:async';
import 'package:shared_preferences/shared_preferences.dart';
import 'local_storage_service.dart';

class LocalUser {
  final String uid;
  final String? email;
  final String? displayName;
  final String? photoURL;

  LocalUser({
    required this.uid,
    this.email,
    this.displayName,
    this.photoURL,
  });

  Map<String, dynamic> toJson() {
    return {
      'uid': uid,
      'email': email,
      'displayName': displayName,
      'photoURL': photoURL,
    };
  }

  factory LocalUser.fromJson(Map<String, dynamic> json) {
    return LocalUser(
      uid: json['uid'] as String,
      email: json['email'] as String?,
      displayName: json['displayName'] as String?,
      photoURL: json['photoURL'] as String?,
    );
  }
}

class LocalAuthService {
  static final LocalAuthService _instance = LocalAuthService._internal();
  factory LocalAuthService() => _instance;
  LocalAuthService._internal();

  final _authStateController = StreamController<LocalUser?>.broadcast();
  LocalUser? _currentUser;
  SharedPreferences? _prefs;

  Stream<LocalUser?> get authStateChanges => _authStateController.stream;
  LocalUser? get currentUser => _currentUser;

  Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
    await _loadCurrentUser();
  }

  Future<void> _loadCurrentUser() async {
    final userJson = _prefs?.getString('current_user');
    if (userJson != null) {
      try {
        final userData = LocalUser.fromJson(
          Map<String, dynamic>.from(
            await LocalStorageService().getUser(_extractUid(userJson)) ?? {}
          )..['uid'] = _extractUid(userJson),
        );
        _currentUser = userData;
        _authStateController.add(_currentUser);
      } catch (e) {
        print('Error loading current user: $e');
        _currentUser = null;
        _authStateController.add(null);
      }
    }
  }

  String _extractUid(String userJson) {
    // Simple extraction - in real implementation this would parse JSON
    return userJson;
  }

  Future<LocalUser> signInWithEmailAndPassword(String email, String password) async {
    // Mock sign in - in real app you'd validate password
    final storage = LocalStorageService();
    var userData = await storage.getUserByEmail(email);
    
    if (userData == null) {
      // Create new user
      final uid = storage.generateId();
      userData = {
        'uid': uid,
        'email': email,
        'displayName': email.split('@')[0],
        'photoURL': null,
        'stars': 0,
      };
      await storage.setUser(uid, userData);
    }

    _currentUser = LocalUser(
      uid: userData['uid'] as String,
      email: userData['email'] as String?,
      displayName: userData['displayName'] as String?,
      photoURL: userData['photoURL'] as String?,
    );

    await _prefs?.setString('current_user', _currentUser!.uid);
    _authStateController.add(_currentUser);

    return _currentUser!;
  }

  Future<LocalUser> createUserWithEmailAndPassword(String email, String password) async {
    return signInWithEmailAndPassword(email, password);
  }

  Future<void> signOut() async {
    _currentUser = null;
    await _prefs?.remove('current_user');
    _authStateController.add(null);
  }

  Future<void> updateProfile({String? displayName, String? photoURL}) async {
    if (_currentUser == null) return;

    final storage = LocalStorageService();
    final updates = <String, dynamic>{};
    if (displayName != null) updates['displayName'] = displayName;
    if (photoURL != null) updates['photoURL'] = photoURL;

    await storage.updateUser(_currentUser!.uid, updates);

    _currentUser = LocalUser(
      uid: _currentUser!.uid,
      email: _currentUser!.email,
      displayName: displayName ?? _currentUser!.displayName,
      photoURL: photoURL ?? _currentUser!.photoURL,
    );

    _authStateController.add(_currentUser);
  }

  void dispose() {
    _authStateController.close();
  }
}