import 'package:flutter/material.dart';
import 'package:flutter_xhs/api/api_client.dart';
import 'package:flutter_xhs/models/card_detail_data.dart';
import 'package:flutter_xhs/models/comment.dart';
import 'package:get/get.dart';

class IndexDetailController extends GetxController {
  CardDetailData? cardDetailData;  // Nullable to prevent null check errors
  late int id;
  bool isLoading = true;
  bool isFail = false;
  List<Comment> commentList = [];
  
  bool isLiked = false;
  bool isFavorited = false;
  bool isFollowing = false;
  
  final TextEditingController commentInputController = TextEditingController();

  @override
  void onInit() {
    super.onInit();
    
    if (Get.arguments == null) {
      print("❌ ERROR: No arguments passed to IndexDetailPage");
      isFail = true;
      isLoading = false;
      update();
      return;
    }
    
    if (Get.arguments["id"] == null) {
      print("❌ ERROR: No id in arguments");
      isFail = true;
      isLoading = false;
      update();
      return;
    }
    
    id = Get.arguments["id"];
    print("✅ IndexDetailController initialized with ID: $id");
    getIndexDetailData(id);
    getCommentList();
  }

  @override
  void onClose() {
    commentInputController.dispose();
    super.onClose();
  }

  void getIndexDetailData(int id) {
    isLoading = true;
    update();
    
    ApiClient().getIndexDetailDataById(id).then((response) {
      if (response != null) {
        cardDetailData = response;
        isFail = false;
      } else {
        isFail = true;
        print("❌ ERROR: API returned null for ID: $id");
      }
    }).catchError((error) {
      isFail = true;
      print("❌ ERROR: Failed to fetch data: $error");
    }).whenComplete(() {
      isLoading = false;
      update();
    });
  }

  void getCommentList() {
    ApiClient().getCommentList().then((response) {
      commentList = response;
      update();
    }).catchError((error) {
      print("Failed to load comments: $error");
    });
  }

  void toggleLike() {
    if (cardDetailData == null) return;
    
    isLiked = !isLiked;
    if (isLiked) {
      cardDetailData!.like++;
      _showFeedback("Liked!");
    } else {
      cardDetailData!.like--;
    }
    update();
  }

  void toggleFavorite() {
    if (cardDetailData == null) return;
    
    isFavorited = !isFavorited;
    if (isFavorited) {
      cardDetailData!.fav++;
      _showFeedback("Added to favorites!");
    } else {
      cardDetailData!.fav--;
    }
    update();
  }

  void toggleFollow() {
    if (cardDetailData == null) return;
    
    isFollowing = !isFollowing;
    if (isFollowing) {
      _showFeedback("Following ${cardDetailData!.nickname}");
    } else {
      _showFeedback("Unfollowed ${cardDetailData!.nickname}");
    }
    update();
  }

  void likeComment(int commentId) {
    final commentIndex = commentList.indexWhere((c) => c.id == commentId);
    if (commentIndex != -1) {
      final comment = commentList[commentIndex];
      comment.isLike = !comment.isLike;
      
      if (comment.isLike) {
        comment.like++;
      } else {
        comment.like--;
      }
      update();
    }
  }

  bool isCommentLiked(int commentId) {
    try {
      final comment = commentList.firstWhere((c) => c.id == commentId);
      return comment.isLike;
    } catch (e) {
      return false;
    }
  }

  void openCommentInput() {
    Get.bottomSheet(
      Container(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(Get.context!).viewInsets.bottom,
        ),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      "Add Comment",
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.close),
                      onPressed: () => Get.back(),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: commentInputController,
                  autofocus: true,
                  maxLines: 4,
                  decoration: InputDecoration(
                    hintText: "Share your thoughts...",
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(
                        color: Color(0xFFFF2442),
                        width: 2,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: submitComment,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFFF2442),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: const Text(
                      "Post Comment",
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
      isScrollControlled: true,
    );
  }

  void submitComment() {
    if (cardDetailData == null) return;
    
    final commentText = commentInputController.text.trim();
    if (commentText.isEmpty) {
      _showFeedback("Please enter a comment");
      return;
    }

    final newComment = Comment(
      DateTime.now().millisecondsSinceEpoch,
      "You",
      "https://picsum.photos/seed/user/200",
      commentText,
      DateTime.now().toString(),
      0,
      false,
      "",
    );

    commentList.insert(0, newComment);
    cardDetailData!.comment++;
    commentInputController.clear();
    Get.back();
    _showFeedback("Comment posted!");
    update();
  }

  void replyToComment(Comment comment) {
    commentInputController.text = "@${comment.nickname} ";
    openCommentInput();
  }

  void sortComments() {
    Get.bottomSheet(
      Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Padding(
                padding: EdgeInsets.all(16.0),
                child: Text(
                  "Sort Comments",
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ),
              ListTile(
                leading: const Icon(Icons.thumb_up_outlined),
                title: const Text("Most Liked"),
                onTap: () {
                  commentList.sort((a, b) => b.like.compareTo(a.like));
                  Get.back();
                  update();
                },
              ),
              ListTile(
                leading: const Icon(Icons.access_time),
                title: const Text("Most Recent"),
                onTap: () {
                  commentList.sort((a, b) => 
                    DateTime.parse(b.createDate).compareTo(DateTime.parse(a.createDate))
                  );
                  Get.back();
                  update();
                },
              ),
              const SizedBox(height: 8),
            ],
          ),
        ),
      ),
    );
  }

  void sharePost() {
    Get.bottomSheet(
      Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Padding(
                padding: EdgeInsets.all(16.0),
                child: Text(
                  "Share to",
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ),
              ListTile(
                leading: const Icon(Icons.link, color: Color(0xFFFF2442)),
                title: const Text("Copy Link"),
                onTap: () {
                  Get.back();
                  _showFeedback("Link copied to clipboard!");
                },
              ),
              ListTile(
                leading: const Icon(Icons.message, color: Color(0xFF25D366)),
                title: const Text("Share via Message"),
                onTap: () {
                  Get.back();
                  _showFeedback("Opening messages...");
                },
              ),
              ListTile(
                leading: const Icon(Icons.share),
                title: const Text("More Options"),
                onTap: () {
                  Get.back();
                  _showFeedback("More sharing options coming soon!");
                },
              ),
              const SizedBox(height: 8),
            ],
          ),
        ),
      ),
    );
  }

  void reportPost() {
    Get.dialog(
      AlertDialog(
        title: const Text("Report Content"),
        content: const Text("Are you sure you want to report this post?"),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: const Text("Cancel"),
          ),
          TextButton(
            onPressed: () {
              Get.back();
              _showFeedback("Post reported. Thank you for helping us maintain a safe community.");
            },
            child: const Text(
              "Report",
              style: TextStyle(color: Colors.red),
            ),
          ),
        ],
      ),
    );
  }

  void _showFeedback(String message) {
    Get.snackbar(
      "",
      message,
      snackPosition: SnackPosition.BOTTOM,
      duration: const Duration(seconds: 1),
      margin: const EdgeInsets.all(16),
      borderRadius: 8,
      backgroundColor: Colors.black87,
      colorText: Colors.white,
    );
  }
}