import 'package:flutter/material.dart';

class MyDraftsPage extends StatefulWidget {
  
  @override
  _MyDraftsPageState createState() => _MyDraftsPageState();
}

class _MyDraftsPageState extends State<MyDraftsPage> {
  List<Map<String, dynamic>> drafts = [
    {
      'title': '未完成的游戏攻略',
      'content': '这是一篇关于游戏攻略的草稿...',
      'date': '2024-01-15',
      'type': 'note',
    },
    {
      'title': '视频剪辑中',
      'content': '游戏精彩瞬间合集',
      'date': '2024-01-14',
      'type': 'video',
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xFF0A0E21),
      appBar: AppBar(
        backgroundColor: Color(0xFF1A1F36),
        title: Text("我的草稿"),
        elevation: 0,
        actions: [
          TextButton(
            onPressed: () => _clearAllDrafts(),
            child: Text("清空", style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
      body: drafts.isEmpty
          ? _buildEmptyState()
          : ListView.builder(
              padding: EdgeInsets.all(15),
              itemCount: drafts.length,
              itemBuilder: (context, index) {
                return _buildDraftCard(drafts[index], index);
              },
            ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.drafts, size: 80, color: Colors.grey[700]),
          SizedBox(height: 15),
          Text(
            "暂无草稿",
            style: TextStyle(color: Colors.grey[500], fontSize: 16),
          ),
          SizedBox(height: 10),
          Text(
            "你的草稿会自动保存在这里",
            style: TextStyle(color: Colors.grey[600], fontSize: 14),
          ),
        ],
      ),
    );
  }

  Widget _buildDraftCard(Map<String, dynamic> draft, int index) {
    return Container(
      margin: EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: Color(0xFF1A1F36),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Dismissible(
        key: Key(draft['title']),
        direction: DismissDirection.endToStart,
        background: Container(
          alignment: Alignment.centerRight,
          padding: EdgeInsets.only(right: 20),
          decoration: BoxDecoration(
            color: Colors.red,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(Icons.delete, color: Colors.white),
        ),
        onDismissed: (direction) {
          setState(() {
            drafts.removeAt(index);
          });
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text("草稿已删除")),
          );
        },
        child: ListTile(
          contentPadding: EdgeInsets.all(15),
          leading: Container(
            padding: EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: draft['type'] == 'video' 
                  ? Colors.red.withOpacity(0.2)
                  : Colors.blue.withOpacity(0.2),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(
              draft['type'] == 'video' ? Icons.videocam : Icons.article,
              color: draft['type'] == 'video' ? Colors.red : Colors.blue,
            ),
          ),
          title: Text(
            draft['title'],
            style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
          ),
          subtitle: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(height: 5),
              Text(
                draft['content'],
                style: TextStyle(color: Colors.grey[400], fontSize: 13),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              SizedBox(height: 5),
              Text(
                draft['date'],
                style: TextStyle(color: Colors.grey[600], fontSize: 12),
              ),
            ],
          ),
          trailing: Icon(Icons.arrow_forward_ios, color: Colors.grey[600], size: 16),
          onTap: () => _editDraft(draft),
        ),
      ),
    );
  }

  void _clearAllDrafts() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Color(0xFF1A1F36),
        title: Text("清空所有草稿", style: TextStyle(color: Colors.white)),
        content: Text(
          "确定要清空所有草稿吗？此操作不可恢复。",
          style: TextStyle(color: Colors.grey[300]),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text("取消", style: TextStyle(color: Colors.grey)),
          ),
          TextButton(
            onPressed: () {
              setState(() {
                drafts.clear();
              });
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text("所有草稿已清空")),
              );
            },
            child: Text("确定", style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  void _editDraft(Map<String, dynamic> draft) {
    // Navigate to edit draft page
  }
}