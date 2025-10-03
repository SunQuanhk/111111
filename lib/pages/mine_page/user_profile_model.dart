import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';

// User Profile Model
// lib/models/user_profile_model.dart

class UserProfile {
  String name;
  String bio;
  String userId;
  String? profileImagePath;
  String? bannerImagePath;
  int followers;
  int following;
  int posts;
  int likes;
  List<String> savedPosts;
  List<String> likedPosts;
  List<String> myPosts;

  UserProfile({
    this.name = "name",
    this.bio = "bio",
    this.userId = "94115180391",
    this.profileImagePath,
    this.bannerImagePath,
    this.followers = 0,
    this.following = 1,
    this.posts = 0,
    this.likes = 0,
    List<String>? savedPosts,
    List<String>? likedPosts,
    List<String>? myPosts,
  }) : savedPosts = savedPosts ?? [],
        likedPosts = likedPosts ?? [],
        myPosts = myPosts ?? [];

  // Convert to JSON
  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'bio': bio,
      'userId': userId,
      'profileImagePath': profileImagePath,
      'bannerImagePath': bannerImagePath,
      'followers': followers,
      'following': following,
      'posts': posts,
      'likes': likes,
      'savedPosts': savedPosts,
      'likedPosts': likedPosts,
      'myPosts': myPosts,
    };
  }

  // Create from JSON
  factory UserProfile.fromJson(Map<String, dynamic> json) {
    return UserProfile(
      name: json['name'] ?? "User",
      bio: json['bio'] ?? "",
      userId: json['userId'] ?? "",
      profileImagePath: json['profileImagePath'],
      bannerImagePath: json['bannerImagePath'],
      followers: json['followers'] ?? 0,
      following: json['following'] ?? 0,
      posts: json['posts'] ?? 0,
      likes: json['likes'] ?? 0,
      savedPosts: List<String>.from(json['savedPosts'] ?? []),
      likedPosts: List<String>.from(json['likedPosts'] ?? []),
      myPosts: List<String>.from(json['myPosts'] ?? []),
    );
  }
}