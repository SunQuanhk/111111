import 'package:flutter/material.dart';

class CreatorCenterPage extends StatelessWidget {
  const CreatorCenterPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0A0E21),
      appBar: AppBar(
        backgroundColor: const Color(0xFF1A1F36),
        title: const Text("Creator Center"),
        elevation: 0,
      ),
      body: ListView(
        padding: const EdgeInsets.all(15),
        children: [
          // Stats Overview
          _buildStatsOverview(),
          const SizedBox(height: 20),
          
          // Tools Section
          _buildSectionTitle("Creation Tools"),
          const SizedBox(height: 15),
          _buildToolsGrid(),
          const SizedBox(height: 20),
          
          // Analytics Section
          _buildSectionTitle("Analytics"),
          const SizedBox(height: 15),
          _buildAnalyticsCards(),
        ],
      ),
    );
  }

  Widget _buildStatsOverview() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF6B46C1), Color(0xFF9333EA)],
        ),
        borderRadius: BorderRadius.circular(15),
      ),
      child: Column(
        children: [
          const Text(
            "Today's Stats",
            style: TextStyle(color: Colors.white70, fontSize: 14),
          ),
          const SizedBox(height: 15),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: const [
              _StatItem(label: "Views", value: "0"),
              _StatItem(label: "Likes", value: "0"),
              _StatItem(label: "Comments", value: "0"),
              _StatItem(label: "Shares", value: "0"),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(
        color: Colors.white,
        fontSize: 18,
        fontWeight: FontWeight.bold,
      ),
    );
  }

  Widget _buildToolsGrid() {
    final tools = [
      {'icon': Icons.edit, 'title': 'Post Note', 'color': Colors.blue},
      {'icon': Icons.videocam, 'title': 'Post Video', 'color': Colors.red},
      {'icon': Icons.live_tv, 'title': 'Go Live', 'color': Colors.orange},
      {'icon': Icons.poll, 'title': 'Start Poll', 'color': Colors.green},
    ];

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 10,
        mainAxisSpacing: 10,
        childAspectRatio: 1.5,
      ),
      itemCount: tools.length,
      itemBuilder: (context, index) {
        final tool = tools[index];
        return Container(
          decoration: BoxDecoration(
            color: const Color(0xFF1A1F36),
            borderRadius: BorderRadius.circular(12),
          ),
          child: InkWell(
            onTap: () {},
            borderRadius: BorderRadius.circular(12),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  tool['icon'] as IconData,
                  color: tool['color'] as Color,
                  size: 30,
                ),
                const SizedBox(height: 8),
                Text(
                  tool['title'] as String,
                  style: const TextStyle(color: Colors.white, fontSize: 14),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildAnalyticsCards() {
    return Column(
      children: const [
        _AnalyticsCard(
          title: "Post Analytics",
          subtitle: "View post performance",
          icon: Icons.analytics,
        ),
        SizedBox(height: 10),
        _AnalyticsCard(
          title: "Followers Analytics",
          subtitle: "Understand your audience",
          icon: Icons.people,
        ),
        SizedBox(height: 10),
        _AnalyticsCard(
          title: "Earnings",
          subtitle: "View your earnings",
          icon: Icons.attach_money,
        ),
      ],
    );
  }
}

class _StatItem extends StatelessWidget {
  final String label;
  final String value;
  const _StatItem({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          value,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 24,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: const TextStyle(color: Colors.white70, fontSize: 12),
        ),
      ],
    );
  }
}

class _AnalyticsCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  const _AnalyticsCard({
    required this.title,
    required this.subtitle,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: const Color(0xFF1A1F36),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: Colors.purpleAccent.withOpacity(0.2),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: Colors.purpleAccent),
          ),
          const SizedBox(width: 15),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  style: TextStyle(color: Colors.grey[400], fontSize: 13),
                ),
              ],
            ),
          ),
          Icon(Icons.arrow_forward_ios, color: Colors.grey[600], size: 16),
        ],
      ),
    );
  }
}
