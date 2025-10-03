// lib/pages/music_page/widgets/equalizer_widget.dart

import 'package:flutter/material.dart';
import 'dart:math' as math;

class EqualizerWidget extends StatefulWidget {
  final EqualizerSettings? settings;
  final Function(EqualizerSettings) onChanged;
  
  const EqualizerWidget({
    super.key,
    this.settings,
    required this.onChanged,
  });
  
  @override
  State<EqualizerWidget> createState() => _EqualizerWidgetState();
}

class _EqualizerWidgetState extends State<EqualizerWidget> 
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late EqualizerSettings _settings;
  
  final List<String> _frequencies = [
    '60Hz', '170Hz', '350Hz', '1kHz', '3.5kHz',
    '10kHz', '16kHz', '20kHz',
  ];
  
  final List<EqualizerPreset> _presets = [
    EqualizerPreset('Flat', [0, 0, 0, 0, 0, 0, 0, 0]),
    EqualizerPreset('Bass Boost', [6, 5, 4, 2, 0, 0, 0, 0]),
    EqualizerPreset('Treble Boost', [0, 0, 0, 0, 2, 4, 5, 6]),
    EqualizerPreset('Rock', [5, 3, 0, -2, 0, 3, 5, 6]),
    EqualizerPreset('Pop', [0, 2, 4, 4, 2, 0, -1, -1]),
    EqualizerPreset('Jazz', [4, 3, 1, 2, -2, -2, 0, 2]),
    EqualizerPreset('Classical', [4, 3, 2, 0, -2, -2, 0, 3]),
    EqualizerPreset('Electronic', [6, 5, 1, 0, -2, 2, 4, 5]),
  ];
  
  String _selectedPreset = 'Custom';
  
  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    )..forward();
    
    _settings = widget.settings ?? EqualizerSettings();
  }
  
  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }
  
  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Presets
        SizedBox(
          height: 40,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: _presets.length,
            itemBuilder: (context, index) {
              final preset = _presets[index];
              final isSelected = _selectedPreset == preset.name;
              
              return Padding(
                padding: const EdgeInsets.only(right: 8),
                child: ChoiceChip(
                  label: Text(preset.name),
                  selected: isSelected,
                  onSelected: (selected) {
                    if (selected) {
                      _applyPreset(preset);
                    }
                  },
                  selectedColor: Colors.purple,
                  labelStyle: TextStyle(
                    color: isSelected ? Colors.white : null,
                  ),
                ),
              );
            },
          ),
        ),
        
        const SizedBox(height: 20),
        
        // Frequency Sliders
        Expanded(
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: List.generate(_frequencies.length, (index) {
              return Expanded(
                child: Column(
                  children: [
                    Expanded(
                      child: AnimatedBuilder(
                        animation: _animationController,
                        builder: (context, child) {
                          final delay = index * 0.05;
                          final animation = Interval(
                            delay,
                            1.0,
                            curve: Curves.easeOutBack,
                          ).transform(_animationController.value);
                          
                          return Transform.scale(
                            scale: animation,
                            child: RotatedBox(
                              quarterTurns: 3,
                              child: SliderTheme(
                                data: SliderTheme.of(context).copyWith(
                                  trackHeight: 4,
                                  thumbShape: const RoundSliderThumbShape(
                                    enabledThumbRadius: 8,
                                  ),
                                ),
                                child: Slider(
                                  value: _settings.bands[index],
                                  min: -12,
                                  max: 12,
                                  divisions: 24,
                                  onChanged: (value) {
                                    _updateBand(index, value);
                                  },
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      _frequencies[index],
                      style: const TextStyle(fontSize: 10),
                    ),
                    Text(
                      '${_settings.bands[index].toStringAsFixed(0)}dB',
                      style: TextStyle(
                        fontSize: 10,
                        color: Colors.grey[600],
                      ),
                    ),
                  ],
                ),
              );
            }),
          ),
        ),
        
        // Visualizer
        Container(
          height: 60,
          margin: const EdgeInsets.symmetric(vertical: 16),
          child: CustomPaint(
            painter: EqualizerVisualizerPainter(
              bands: _settings.bands,
            ),
            size: Size.infinite,
          ),
        ),
      ],
    );
  }
  
  void _applyPreset(EqualizerPreset preset) {
    setState(() {
      _selectedPreset = preset.name;
      _settings = EqualizerSettings(
        preset: preset.name,
        bands: List.from(preset.values),
      );
    });
    widget.onChanged(_settings);
  }
  
  void _updateBand(int index, double value) {
    setState(() {
      _selectedPreset = 'Custom';
      _settings.bands[index] = value;
    });
    widget.onChanged(_settings);
  }
}

class EqualizerSettings {
  final double bass;
  final double midrange;
  final double treble;
  final String preset;
  final List<double> bands;
  
  EqualizerSettings({
    this.bass = 0,
    this.midrange = 0,
    this.treble = 0,
    this.preset = 'Flat',
    List<double>? bands,
  }) : bands = bands ?? List.filled(8, 0.0);
}

class EqualizerPreset {
  final String name;
  final List<double> values;
  
  EqualizerPreset(this.name, this.values);
}

class EqualizerVisualizerPainter extends CustomPainter {
  final List<double> bands;
  
  EqualizerVisualizerPainter({required this.bands});
  
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..style = PaintingStyle.fill
      ..shader = LinearGradient(
        colors: [Colors.purple, Colors.blue],
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height));
    
    final barWidth = size.width / bands.length;
    
    for (int i = 0; i < bands.length; i++) {
      final normalizedHeight = (bands[i] + 12) / 24; // Normalize -12 to 12 -> 0 to 1
      final barHeight = size.height * normalizedHeight;
      
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(
            i * barWidth + 2,
            size.height - barHeight,
            barWidth - 4,
            barHeight,
          ),
          const Radius.circular(2),
        ),
        paint,
      );
    }
  }
  
  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}