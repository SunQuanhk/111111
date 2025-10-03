// lib/pages/mine_page/qr_scanner_page.dart

import 'dart:async';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'share_profile_page.dart';

class QRScannerPage extends StatefulWidget {
  const QRScannerPage({Key? key}) : super(key: key);

  @override
  State<QRScannerPage> createState() => _QRScannerPageState();
}

class _QRScannerPageState extends State<QRScannerPage>
    with SingleTickerProviderStateMixin {
  late final AnimationController _animationController;

  // Scanner controller
  final MobileScannerController _scanner = MobileScannerController(
    facing: CameraFacing.back,
    torchEnabled: false,
    detectionSpeed: DetectionSpeed.normal,
  );

  StreamSubscription<BarcodeCapture>? _barcodesSub;

  // State
  String? _lastResult;
  bool _handled = false;
  bool _isProcessing = false;
  bool _flashOn = false;

  // Firebase
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(seconds: 2),
      vsync: this,
    )..repeat();

    // ฟังบาร์โค้ดจาก controller (แทน MobileScanner.onDetect)
    _barcodesSub = _scanner.barcodes.listen(_onDetect);

    // อัปเดตสถานะไฟฉายตามค่าปัจจุบันของ controller.value
    _flashOn = _scanner.value.torchState == TorchState.on;
    _scanner.addListener(() {
      final ts = _scanner.value.torchState;
      final on = ts == TorchState.on;
      if (mounted && _flashOn != on) {
        setState(() => _flashOn = on);
      }
    });
  }

  @override
  void reassemble() {
    super.reassemble();
    // Mirror old plugin behavior
    if (Platform.isAndroid) {
      _scanner.stop();
    } else if (Platform.isIOS) {
      _scanner.start();
    }
  }

  @override
  void dispose() {
    _barcodesSub?.cancel();
    _animationController.dispose();
    _scanner.dispose();
    super.dispose();
  }

  Future<void> _toggleFlash() async {
    try {
      await _scanner.toggleTorch();
      // mobile_scanner v5+ เก็บค่า torch ใน controller.value
      setState(() {
        _flashOn = _scanner.value.torchState == TorchState.on;
      });
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('ไม่สามารถสลับไฟฉายได้')),
      );
    }
  }

  Future<void> _onDetect(BarcodeCapture capture) async {
    if (_handled || _isProcessing) return;

    final code = capture.barcodes.isNotEmpty
        ? capture.barcodes.first.rawValue
        : null;
    if (code == null || code.isEmpty) return;

    setState(() {
      _lastResult = code;
      _isProcessing = true;
      _handled = true;
    });

    try {
      if (code.startsWith('xiaohongshu://user/')) {
        final userId = code.replaceFirst('xiaohongshu://user/', '');
        final String currentUid = _auth.currentUser?.uid ?? '';
        if (currentUid.isNotEmpty) {
          await _firestore
              .collection('users')
              .doc(currentUid)
              .collection('friends')
              .doc(userId)
              .set({'timestamp': FieldValue.serverTimestamp()});
        }

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: const Text('添加好友成功！'),
              backgroundColor: Colors.green[600],
            ),
          );
          Navigator.pop(context, code);
        }
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('扫描结果: $code')),
          );
        }
      }
    } catch (e) {
      // ignore: avoid_print
      print('Error processing QR: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('处理失败: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _isProcessing = false);
    }
  }

  void _pickFromGallery() {
    // Optional: mobile_scanner มี analyzeImage(imagePath) ให้ต่อหลังจากเลือกภาพได้
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('相册识别暂未实现')),
    );
  }

  void _showMyQRCode() {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => const ShareProfilePage(userData: {})),
    );
  }

  @override
  Widget build(BuildContext context) {
    final cutOut = MediaQuery.of(context).size.width * 0.7;

    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          // Camera + detector
          MobileScanner(
            controller: _scanner,
            // ⚠️ v7.x: ไม่มี onDetect แล้ว ใช้ controller.barcodes.listen ใน initState
          ),

          // Overlay frame
          Center(
            child: Container(
              width: cutOut,
              height: cutOut,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: const Color(0xFF00D4FF), width: 4),
              ),
            ),
          ),

          // Header
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _roundBtn(
                    icon: Icons.arrow_back_ios_new_rounded,
                    onTap: () => Navigator.pop(context),
                  ),
                  const Text(
                    '扫一扫添加好友',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  _roundBtn(
                    icon: _flashOn ? Icons.flash_on : Icons.flash_off,
                    onTap: _toggleFlash,
                  ),
                ],
              ),
            ),
          ),

          // Scanning line
          Positioned(
            top: MediaQuery.of(context).size.height * 0.3,
            left: MediaQuery.of(context).size.width * 0.15,
            right: MediaQuery.of(context).size.width * 0.15,
            child: AnimatedBuilder(
              animation: _animationController,
              builder: (context, _) {
                return Transform.translate(
                  offset: Offset(
                    0,
                    100 * (_animationController.value - 0.5).abs() * 2,
                  ),
                  child: Container(
                    height: 2,
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          Colors.transparent,
                          Color(0xFF00D4FF),
                          Color(0xFF00D4FF),
                          Colors.transparent,
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),

          // Bottom actions + result
          Positioned(
            bottom: 50,
            left: 0,
            right: 0,
            child: Column(
              children: [
                if (_lastResult != null)
                  Container(
                    margin: const EdgeInsets.symmetric(horizontal: 40),
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.black.withOpacity(0.8),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      '扫描结果: $_lastResult',
                      style: const TextStyle(color: Colors.white),
                      textAlign: TextAlign.center,
                    ),
                  ),
                const SizedBox(height: 20),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    _actionChip(
                      icon: CupertinoIcons.photo,
                      label: '相册',
                      onTap: _pickFromGallery,
                    ),
                    _actionChip(
                      icon: CupertinoIcons.qrcode,
                      label: '我的二维码',
                      onTap: _showMyQRCode,
                    ),
                  ],
                ),
              ],
            ),
          ),

          if (_isProcessing)
            Container(
              color: Colors.black54,
              child: const Center(
                child: CircularProgressIndicator(
                  valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF00D4FF)),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _roundBtn({required IconData icon, required VoidCallback onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.black.withOpacity(0.5),
          shape: BoxShape.circle,
        ),
        child: Icon(icon, color: Colors.white, size: 20),
      ),
    );
  }

  Widget _actionChip({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
        decoration: BoxDecoration(
          color: Colors.black.withOpacity(0.5),
          borderRadius: BorderRadius.circular(25),
        ),
        child: Row(
          children: [
            Icon(icon, color: Colors.white, size: 20),
            const SizedBox(width: 8),
            Text(label, style: const TextStyle(color: Colors.white, fontSize: 14)),
          ],
        ),
      ),
    );
  }
}
