import 'package:flutter/material.dart';

class MyCommentsPage extends StatefulWidget {
  const MyCommentsPage({super.key});
  @override
  _MyCommentsPageState createState() => _MyCommentsPageState();
}

class _MyCommentsPageState extends State<MyCommentsPage>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  List<Map<String, dynamic>> myComments = [
    {
      'content': 'This game guide is awesome!',
      'postTitle': 'Ultimate Game Guide Share',
      'date': '2 hours ago',
      'likes': 12,
    },
    {
      'content': 'Learned a lot, thanks for sharing',
      'postTitle': 'Beginner\'s Starter Guide',
      'date': 'Yesterday',
      'likes': 5,
    },
  ];

  List<Map<String, dynamic>> receivedComments = [
    {
      'userName': 'Game Enthusiast',
      'content': 'Your guide helped me a ton!',
      'postTitle': 'My Gaming Notes',
      'date': '1 hour ago',
    },
  ];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0A0E21),
      appBar: AppBar(
        backgroundColor: const Color(0xFF1A1F36),
        title: const Text('My Comments'),
        elevation: 0,
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: Colors.purpleAccent,
          tabs: const [
            Tab(text: 'Comments I Posted'),
            Tab(text: 'Comments I Received'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildMyCommentsList(),
          _buildReceivedCommentsList(),
        ],
      ),
    );
  }

  Widget _buildMyCommentsList() {
    if (myComments.isEmpty) {
      return _buildEmptyState('You haven\'t posted any comments yet');
    }

    return ListView.builder(
      padding: const EdgeInsets.all(15),
      itemCount: myComments.length,
      itemBuilder: (context, index) {
        return _buildMyCommentCard(myComments[index]);
      },
    );
  }

  Widget _buildReceivedCommentsList() {
    if (receivedComments.isEmpty) {
      return _buildEmptyState('No comments received yet');
    }

    return ListView.builder(
      padding: const EdgeInsets.all(15),
      itemCount: receivedComments.length,
      itemBuilder: (context, index) {
        return _buildReceivedCommentCard(receivedComments[index]);
      },
    );
  }

  Widget _buildEmptyState(String message) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.comment_outlined, size: 80, color: Colors.grey[700]),
          const SizedBox(height: 15),
          Text(
            message,
            style: TextStyle(color: Colors.grey[500], fontSize: 16),
          ),
        ],
      ),
    );
  }

  Widget _buildMyCommentCard(Map<String, dynamic> comment) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: const Color(0xFF1A1F36),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Commented on: ${comment['postTitle']}',
                  style: TextStyle(color: Colors.grey[400], fontSize: 12),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              Text(
                comment['date'],
                style: TextStyle(color: Colors.grey[600], fontSize: 12),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            comment['content'],
            style: const TextStyle(color: Colors.white, fontSize: 15),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Icon(Icons.thumb_up_outlined, size: 16, color: Colors.grey[500]),
              const SizedBox(width: 5),
              Text(
                '${comment['likes']}',
                style: TextStyle(color: Colors.grey[500], fontSize: 13),
              ),
              const Spacer(),
              TextButton(
                onPressed: () {},
                child: const Text('View Post',
                    style: TextStyle(color: Colors.purpleAccent, fontSize: 13)),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildReceivedCommentCard(Map<String, dynamic> comment) {
    final String name = (comment['userName'] as String?) ?? 'User';
    final String initial = name.isNotEmpty ? name.characters.first : 'U';

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: const Color(0xFF1A1F36),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.blue,
                ),
                child: Center(
                  child: Text(
                    initial,
                    style: const TextStyle(
                        color: Colors.white, fontWeight: FontWeight.bold),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name,
                      style: const TextStyle(
                          color: Colors.white,
                          fontSize: 14,
                          fontWeight: FontWeight.bold),
                    ),
                    Text(
                      comment['date'],
                      style: TextStyle(color: Colors.grey[600], fontSize: 12),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            comment['content'],
            style: const TextStyle(color: Colors.white, fontSize: 15),
          ),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: Colors.black26,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              children: [
                Icon(Icons.article_outlined, size: 16, color: Colors.grey[400]),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    comment['postTitle'],
                    style: TextStyle(color: Colors.grey[400], fontSize: 13),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              TextButton.icon(
                onPressed: () {},
                icon: const Icon(Icons.reply, size: 16),
                label: const Text('Reply'),
                style: TextButton.styleFrom(foregroundColor: Colors.grey[400]),
              ),
              TextButton.icon(
                onPressed: () {},
                icon: const Icon(Icons.thumb_up_outlined, size: 16),
                label: const Text('Like'),
                style: TextButton.styleFrom(foregroundColor: Colors.grey[400]),
              ),
            ],
          ),
        ],
      ),
    );
  }
}