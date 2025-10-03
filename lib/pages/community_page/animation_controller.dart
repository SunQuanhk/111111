import 'package:flutter/material.dart';

class BouncingHeadController extends ChangeNotifier {
  final TickerProvider vsync;
  late final AnimationController _animationController;
  final Map<int, VoidCallback> _headListeners = <int, VoidCallback>{};
  bool _isPaused = false;

  BouncingHeadController({required this.vsync}) {
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 16), // ~60 FPS tick
      vsync: vsync,
    )..repeat();
    _animationController.addListener(_tick);
  }

  void initializeHeads(int count) {
    // TODO: เตรียมโครงสร้างตรวจชนกัน ฯลฯ ถ้าต้องใช้
  }

  void _tick() {
    if (_isPaused) return;
    for (final listener in _headListeners.values) {
      listener();
    }
    // ถ้ามีคนฟังผ่าน ChangeNotifier ปกติด้วย
    notifyListeners();
  }

  // ✅ เปลี่ยนชื่อ ไม่ชนกับ ChangeNotifier.addListener(VoidCallback)
  void addHeadListener(int index, VoidCallback listener) {
    _headListeners[index] = listener;
  }

  void removeHeadListener(int index) {
    _headListeners.remove(index);
  }

  void pause() {
    if (_isPaused) return;
    _isPaused = true;
    _animationController.stop();
  }

  void resume() {
    if (!_isPaused) return;
    _isPaused = false;
    _animationController.repeat();
  }

  @override
  void dispose() {
    _animationController.removeListener(_tick);
    _animationController.dispose();
    super.dispose();
  }
}
