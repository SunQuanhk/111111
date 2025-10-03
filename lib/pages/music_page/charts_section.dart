// lib/pages/music_page/sections/charts_section.dart
import 'package:flutter/material.dart';

class ChartsSection extends StatelessWidget {
  const ChartsSection({super.key});
  
  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 4,
      child: Column(
        children: [
          const TabBar(
            tabs: [
              Tab(text: 'Global'),
              Tab(text: 'Local'),
              Tab(text: 'Viral'),
              Tab(text: 'Rising'),
            ],
          ),
          Expanded(
            child: TabBarView(
              children: [
                _buildChartList('Global Top 50'),
                _buildChartList('Local Top 50'),
                _buildChartList('Viral Hits'),
                _buildChartList('Rising Stars'),
              ],
            ),
          ),
        ],
      ),
    );
  }
  
  Widget _buildChartList(String chartName) {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: 50,
      itemBuilder: (context, index) {
        final position = index + 1;
        final changePosition = index % 3 == 0 ? 2 : (index % 3 == 1 ? -1 : 0);
        
        return Card(
          margin: const EdgeInsets.only(bottom: 8),
          child: ListTile(
            leading: SizedBox(
              width: 60,
              child: Row(
                children: [
                  SizedBox(
                    width: 30,
                    child: Text(
                      '$position',
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 18,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                  const SizedBox(width: 8),
                  _buildChangeIndicator(changePosition),
                ],
              ),
            ),
            title: Text('Song ${index + 1}'),
            subtitle: const Text('Artist Name'),
            trailing: IconButton(
              icon: const Icon(Icons.play_arrow),
              onPressed: () {},
            ),
          ),
        );
      },
    );
  }
  
  Widget _buildChangeIndicator(int change) {
    if (change > 0) {
      return Icon(
        Icons.arrow_upward,
        color: Colors.green,
        size: 16,
      );
    } else if (change < 0) {
      return Icon(
        Icons.arrow_downward,
        color: Colors.red,
        size: 16,
      );
    } else {
      return Icon(
        Icons.remove,
        color: Colors.grey,
        size: 16,
      );
    }
  }
}