// lib/pages/music_page/premium/premium_features.dart

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'dart:ui';

class PremiumUpgradePage extends ConsumerStatefulWidget {
  const PremiumUpgradePage({super.key});
  
  @override
  ConsumerState<PremiumUpgradePage> createState() => _PremiumUpgradePageState();
}

class _PremiumUpgradePageState extends ConsumerState<PremiumUpgradePage>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  int _selectedPlanIndex = 1; // Default to recommended plan
  
  final List<PremiumPlan> _plans = [
    PremiumPlan(
      name: 'Basic',
      price: 4.99,
      features: [
        'Ad-free listening',
        'Download 100 songs',
        'Basic audio quality',
        'Play any song',
      ],
      color: Colors.blue,
      isRecommended: false,
    ),
    PremiumPlan(
      name: 'Premium',
      price: 9.99,
      features: [
        'Ad-free listening',
        'Unlimited downloads',
        'High quality audio',
        'Play any song',
        'Unlimited skips',
        'Lyrics display',
        'Listening statistics',
      ],
      color: Colors.purple,
      isRecommended: true,
    ),
    PremiumPlan(
      name: 'Family',
      price: 14.99,
      features: [
        'Everything in Premium',
        'Up to 6 accounts',
        'Family mix playlist',
        'Block explicit content',
        'Spotify Kids app',
      ],
      color: Colors.orange,
      isRecommended: false,
    ),
  ];
  
  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(seconds: 2),
      vsync: this,
    )..repeat(reverse: true);
  }
  
  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }
  
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: CustomScrollView(
        slivers: [
          // Hero section
          SliverToBoxAdapter(
            child: Container(
              height: 400,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    Colors.purple.shade600,
                    Colors.purple.shade400,
                    Colors.blue.shade400,
                  ],
                ),
              ),
              child: Stack(
                children: [
                  // Animated background
                  Positioned.fill(
                    child: AnimatedBuilder(
                      animation: _animationController,
                      builder: (context, child) {
                        return CustomPaint(
                          painter: PremiumBackgroundPainter(
                            animation: _animationController,
                          ),
                        );
                      },
                    ),
                  ),
                  
                  // Content
                  SafeArea(
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(
                            Icons.workspace_premium,
                            size: 80,
                            color: Colors.white,
                          ),
                          const SizedBox(height: 24),
                          const Text(
                            'Go Premium',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 36,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 16),
                          const Text(
                            'Unlimited music, no ads, offline listening',
                            style: TextStyle(
                              color: Colors.white70,
                              fontSize: 18,
                            ),
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 32),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 20,
                              vertical: 10,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.2),
                              borderRadius: BorderRadius.circular(30),
                            ),
                            child: const Text(
                              '🎉 3 months free trial',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  
                  // Close button
                  Positioned(
                    top: MediaQuery.of(context).padding.top,
                    left: 16,
                    child: IconButton(
                      icon: const Icon(Icons.close, color: Colors.white),
                      onPressed: () => Navigator.pop(context),
                    ),
                  ),
                ],
              ),
            ),
          ),
          
          // Plans section
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Choose Your Plan',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 20),
                  
                  // Plan cards
                  ...List.generate(_plans.length, (index) {
                    final plan = _plans[index];
                    final isSelected = index == _selectedPlanIndex;
                    
                    return GestureDetector(
                      onTap: () {
                        setState(() {
                          _selectedPlanIndex = index;
                        });
                      },
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 300),
                        margin: const EdgeInsets.only(bottom: 16),
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: isSelected
                            ? plan.color.withOpacity(0.1)
                            : Colors.grey[100],
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: isSelected ? plan.color : Colors.grey[300]!,
                            width: isSelected ? 2 : 1,
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        Text(
                                          plan.name,
                                          style: TextStyle(
                                            fontSize: 20,
                                            fontWeight: FontWeight.bold,
                                            color: isSelected ? plan.color : null,
                                          ),
                                        ),
                                        if (plan.isRecommended)
                                          Container(
                                            margin: const EdgeInsets.only(left: 8),
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 8,
                                              vertical: 4,
                                            ),
                                            decoration: BoxDecoration(
                                              color: Colors.green,
                                              borderRadius: BorderRadius.circular(12),
                                            ),
                                            child: const Text(
                                              'RECOMMENDED',
                                              style: TextStyle(
                                                color: Colors.white,
                                                fontSize: 10,
                                                fontWeight: FontWeight.bold,
                                              ),
                                            ),
                                          ),
                                      ],
                                    ),
                                    const SizedBox(height: 4),
                                    RichText(
                                      text: TextSpan(
                                        style: const TextStyle(color: Colors.black),
                                        children: [
                                          TextSpan(
                                            text: '\$${plan.price}',
                                            style: const TextStyle(
                                              fontSize: 24,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                          const TextSpan(
                                            text: ' /month',
                                            style: TextStyle(
                                              fontSize: 14,
                                              color: Colors.grey,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                                Radio<int>(
                                  value: index,
                                  groupValue: _selectedPlanIndex,
                                  onChanged: (value) {
                                    setState(() {
                                      _selectedPlanIndex = value!;
                                    });
                                  },
                                  activeColor: plan.color,
                                ),
                              ],
                            ),
                            const SizedBox(height: 16),
                            ...plan.features.map((feature) {
                              return Padding(
                                padding: const EdgeInsets.symmetric(vertical: 4),
                                child: Row(
                                  children: [
                                    Icon(
                                      Icons.check_circle,
                                      color: plan.color,
                                      size: 20,
                                    ),
                                    const SizedBox(width: 8),
                                    Text(feature),
                                  ],
                                ),
                              );
                            }),
                          ],
                        ),
                      ),
                    );
                  }),
                  
                  const SizedBox(height: 32),
                  
                  // Payment button
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: _startFreeTrial,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _plans[_selectedPlanIndex].color,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(30),
                        ),
                      ),
                      child: const Text(
                        'Start Free Trial',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                  
                  const SizedBox(height: 16),
                  
                  Center(
                    child: Text(
                      'Cancel anytime. Terms apply.',
                      style: TextStyle(
                        color: Colors.grey[600],
                        fontSize: 12,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          
          // Features comparison
          SliverToBoxAdapter(
            child: Container(
              margin: const EdgeInsets.all(20),
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.grey[100],
                borderRadius: BorderRadius.circular(20),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Why Go Premium?',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 20),
                  
                  _buildComparisonRow(
                    'Ads',
                    'Every few songs',
                    'No ads',
                    Icons.block,
                  ),
                  _buildComparisonRow(
                    'Downloads',
                    'Not available',
                    'Unlimited',
                    Icons.download,
                  ),
                  _buildComparisonRow(
                    'Audio Quality',
                    'Basic (128kbps)',
                    'High (320kbps)',
                    Icons.high_quality,
                  ),
                  _buildComparisonRow(
                    'Skip Limit',
                    '6 per hour',
                    'Unlimited',
                    Icons.skip_next,
                  ),
                  _buildComparisonRow(
                    'Play Any Song',
                    'Shuffle only',
                    'On demand',
                    Icons.play_arrow,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
  
  Widget _buildComparisonRow(
    String feature,
    String free,
    String premium,
    IconData icon,
  ) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        children: [
          Icon(icon, color: Colors.purple),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  feature,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Free',
                            style: TextStyle(
                              fontSize: 10,
                              color: Colors.grey[600],
                            ),
                          ),
                          Text(
                            free,
                            style: const TextStyle(fontSize: 12),
                          ),
                        ],
                      ),
                    ),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Premium',
                            style: TextStyle(
                              fontSize: 10,
                              color: Colors.purple,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Text(
                            premium,
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
  
  void _startFreeTrial() {
    // Start free trial
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Welcome to Premium!'),
        content: Text(
          'Your 3-month free trial of ${_plans[_selectedPlanIndex].name} has started.',
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              Navigator.pop(context);
            },
            child: const Text('Enjoy!'),
          ),
        ],
      ),
    );
  }
}

class PremiumPlan {
  final String name;
  final double price;
  final List<String> features;
  final Color color;
  final bool isRecommended;
  
  PremiumPlan({
    required this.name,
    required this.price,
    required this.features,
    required this.color,
    required this.isRecommended,
  });
}

// Premium background painter
class PremiumBackgroundPainter extends CustomPainter {
  final Animation<double> animation;
  
  PremiumBackgroundPainter({required this.animation});
  
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..style = PaintingStyle.fill
      ..strokeWidth = 2;
    
    // Draw animated circles
    for (int i = 0; i < 5; i++) {
      final progress = (animation.value + i * 0.2) % 1.0;
      final radius = 50 + progress * 100;
      final opacity = (1 - progress) * 0.3;
      
      paint.color = Colors.white.withOpacity(opacity);
      
      canvas.drawCircle(
        Offset(
          size.width * (0.2 + i * 0.2),
          size.height * (0.3 + i * 0.1),
        ),
        radius,
        paint,
      );
    }
  }
  
  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}