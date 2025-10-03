import 'package:flutter/material.dart';
class BrowsingHistoryPage extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    // Mock history data
    final List<Map<String, dynamic>> historyItems = [
      {
        'title': 'New summer dress',
        'type': 'Product',
        'time': '10 minutes ago',
        'color': Colors.pink,
      },
      {
        'title': 'Travel vlog sharing',
        'type': 'video',
        'time': '1 hour ago',
        'color': Colors.blue,
      },
      {
        'title': 'Food making tutorial',
        'type': 'Notes',
        'time': 'Yesterday',
        'color': Colors.orange,
      },
    ];

    return Scaffold(
      backgroundColor: Colors.grey[900],
      appBar: AppBar(
        backgroundColor: Colors.black,
        title: Text("Browsing History"),
        actions: [
          TextButton(
            onPressed: () => _showClearHistoryDialog(context),
            child: Text("Clear", style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
      body: historyItems.isEmpty
          ? _buildEmptyHistory()
          : ListView.builder(
              padding: EdgeInsets.all(10),
              itemCount: historyItems.length,
              itemBuilder: (context, index) {
                if (index == 0 || _isDifferentDay(historyItems, index)) {
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: EdgeInsets.symmetric(vertical: 10),
                        child: Text(
                          _getDateLabel(historyItems[index]['time']),
                          style: TextStyle(color: Colors.grey[500], fontSize: 14),
                        ),
                      ),
                      _buildHistoryItem(historyItems[index]),
                    ],
                  );
                }
                return _buildHistoryItem(historyItems[index]);
              },
            ),
    );
  }

  Widget _buildEmptyHistory() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.history, size: 80, color: Colors.grey[700]),
          SizedBox(height: 15),
          Text(
            "No browsing history yet",
            style: TextStyle(color: Colors.grey[500], fontSize: 16),
          ),
        ],
      ),
    );
  }

  Widget _buildHistoryItem(Map<String, dynamic> item) {
    return Container(
      margin: EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: Colors.grey[850],
        borderRadius: BorderRadius.circular(12),
      ),
      child: ListTile(
        leading: Container(
          width: 60,
          height: 60,
          decoration: BoxDecoration(
            color: item['color'],
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(
            _getIconForType(item['type']),
            color: Colors.white,
          ),
        ),
        title: Text(
          item['title'],
          style: TextStyle(color: Colors.white, fontSize: 16),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        subtitle: Row(
          children: [
            Container(
              padding: EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(
                color: Colors.grey[700],
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                item['type'],
                style: TextStyle(color: Colors.grey[300], fontSize: 11),
              ),
            ),
            SizedBox(width: 10),
            Text(
              item['time'],
              style: TextStyle(color: Colors.grey[500], fontSize: 12),
            ),
          ],
        ),
        trailing: IconButton(
          icon: Icon(Icons.more_vert, color: Colors.grey),
          onPressed: () {},
        ),
      ),
    );
  }

  IconData _getIconForType(String type) {
    switch (type) {
      case 'product':
        return Icons.shopping_bag;
      case 'video':
        return Icons.play_circle_filled;
      case 'Notes':
        return Icons.article;
      default:
        return Icons.remove_red_eye;
    }
  }

  bool _isDifferentDay(List<Map<String, dynamic>> items, int index) {
    if (index == 0) return true;
    // Simplified logic - in real app, you'd compare actual dates
    return items[index]['time'].contains('Yesterday') &&
        !items[index - 1]['time'].contains('Yesterday');
  }

  String _getDateLabel(String time) {
    if (time.contains('minutes') || time.contains('hours')) {
      return 'Today';
    } else if (time.contains('Yesterday')) {
      return 'Yesterday';
    }
    return time;
  }

  void _showClearHistoryDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Colors.grey[850],
        title: Text("Clear browsing history", style: TextStyle(color: Colors.white)),
        content: Text(
          "Are you sure you want to clear all browsing history?",
          style: TextStyle(color: Colors.grey[300]),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text("Cancel", style: TextStyle(color: Colors.grey)),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text("Browsing history has been cleared")),
              );
            },
            child: Text("OK", style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }
}