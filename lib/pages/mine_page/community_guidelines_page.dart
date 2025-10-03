import 'package:flutter/material.dart';

class CommunityGuidelinesPage extends StatelessWidget {
  final List<Map<String, dynamic>> guidelines = [
    {
      'title': 'Content Specification',
      'icon': Icons.article,
      'items': [
        'Publish original, authentic, valuable content',
        'Released illegal and irregular information is prohibited',
        'The intellectual property rights of others shall not be infringed upon',
        'Prohibited false information or rumors',
      ],
    },
    {
      'title': 'Code of Conduct',
      'icon': Icons.people,
      'items': [
        'Respect other users and communicate in a civilized way',
        'Personal assault or insult is not allowed,'
        'Harassement or spam is prohibited',
        'Malicious reports or screen refusal',
      ],
    },
    {
      'title': 'Account security',
      'icon': Icons.security,
      'items': [
        'Protect the security of personal accounts',
        'No account or fans are allowed',
        'Unlimited to use robots or automation tools',
        "No other persons account shall be stolen",
      ],
    },
    {
      'title': 'Business Code',
      'icon': Icons.business,
      'items': [
        'Integrity management, ensure product quality',
        'Clearly identify the content of the advertisement',
        'No false propaganda is allowed',
        "Abide by the platforms business cooperation rules",
      ],
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xFF0A0E21),
      appBar: AppBar(
        backgroundColor: Color(0xFF1A1F36),
        title: Text("Community Convention"),
        elevation: 0,
      ),
      body: ListView(
        padding: EdgeInsets.all(15),
        children: [
          _buildHeader(),
          SizedBox(height: 20),
          ...guidelines.map((guideline) => _buildGuidelineSection(guideline)),
          SizedBox(height: 20),
          _buildFooter(context),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [Colors.purpleAccent, Colors.blueAccent],
        ),
        borderRadius: BorderRadius.circular(15),
      ),
      child: Column(
        children: [
          Icon(Icons.handshake, size: 60, color: Colors.white),
          SizedBox(height: 15),
          Text(
            "Build a harmonious community together",
            style: TextStyle(
              color: Colors.white,
              fontSize: 24,
              fontWeight: FontWeight.bold,
            ),
          ),
          SizedBox(height: 10),
          Text(
            "Please abide by community norms and jointly maintain a good creative environment",
            style: TextStyle(color: Colors.white70, fontSize: 14),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildGuidelineSection(Map<String, dynamic> guideline) {
    return Container(
      margin: EdgeInsets.only(bottom: 15),
      padding: EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Color(0xFF1A1F36),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.purpleAccent.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(
                  guideline['icon'],
                  color: Colors.purpleAccent,
                  size: 20,
                ),
              ),
              SizedBox(width: 10),
              Text(
                guideline['title'],
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          SizedBox(height: 15),
          ...(guideline['items'] as List).map((item) => Padding(
                padding: EdgeInsets.only(bottom: 8),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text("• ", style: TextStyle(color: Colors.purpleAccent)),
                    Expanded(
                      child: Text(
                        item,
                        style: TextStyle(color: Colors.grey[300], fontSize: 14),
                      ),
                    ),
                  ],
                ),
              )),
        ],
      ),
    );
  }

  Widget _buildFooter(BuildContext context) {
    return Column(
      children: [
        ElevatedButton(
          onPressed: () {
            Navigator.pop(context);
          },
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.purpleAccent,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(25),
            ),
            padding: EdgeInsets.symmetric(horizontal: 50, vertical: 15),
          ),
          child: Text("I already understand", style: TextStyle(fontSize: 16)),
        ),
        SizedBox(height: 15),
        Text(
          "Breakout of community norms may lead to account restrictions or bans",
          style: TextStyle(color: Colors.grey[500], fontSize: 12),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
}