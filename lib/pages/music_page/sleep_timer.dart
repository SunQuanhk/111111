// lib/pages/music_page/widgets/sleep_timer.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_xhs/pages/music_page/music_page.dart';

// Sleep Timer Provider
class SleepTimerNotifier extends StateNotifier<Duration?> {
  Timer? _timer;
  
  SleepTimerNotifier() : super(null);
  
  void setSleepTimer(Duration duration) {
    _timer?.cancel();
    state = duration;
    
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (state != null && state!.inSeconds > 0) {
        state = Duration(seconds: state!.inSeconds - 1);
      } else {
        timer.cancel();
        state = null;
        // Stop playback
        _stopPlayback();
      }
    });
  }
  
  void cancelTimer() {
    _timer?.cancel();
    state = null;
  }
  
  void _stopPlayback() {
    // Stop music playback
  }
  
  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }
}

// Sleep Timer Indicator
class SleepTimerIndicator extends ConsumerWidget {
  const SleepTimerIndicator({super.key});
  
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final duration = ref.watch(sleepTimerProvider);
    
    if (duration == null) return const SizedBox.shrink();
    
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.black.withOpacity(0.7),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.bedtime, color: Colors.white, size: 16),
          const SizedBox(width: 8),
          Text(
            _formatDuration(duration),
            style: const TextStyle(color: Colors.white, fontSize: 12),
          ),
        ],
      ),
    );
  }
  
  String _formatDuration(Duration duration) {
    final minutes = duration.inMinutes;
    final seconds = duration.inSeconds % 60;
    return '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
  }
}