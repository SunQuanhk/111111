import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'dart:math' as math;

import 'community.dart';
import 'animation_controller.dart';

class FloatingHead extends StatefulWidget {
  final GlobalKey headKey;
  final Community community;
  final BouncingHeadController controller;
  final int index;
  final Size containerSize;
  final AnimationController explodeAnimation;
  final AnimationController respawnAnimation;
  final VoidCallback onTap;

  const FloatingHead({
    super.key,
    required this.headKey,
    required this.community,
    required this.controller,
    required this.index,
    required this.containerSize,
    required this.explodeAnimation,
    required this.respawnAnimation,
    required this.onTap,
  });

  @override
  State<FloatingHead> createState() => _FloatingHeadState();
}

class _FloatingHeadState extends State<FloatingHead>
    with SingleTickerProviderStateMixin {
  late final AnimationController _glowController;
  late final Animation<double> _glowAnimation;

  Offset _position = Offset.zero;
  Offset _velocity = Offset.zero;

  int get _index => widget.index;

  @override
  void initState() {
    super.initState();

    _initializePosition();

    _glowController = AnimationController(
      duration: const Duration(seconds: 2),
      vsync: this,
    );
    _glowAnimation = CurvedAnimation(
      parent: _glowController,
      curve: Curves.easeInOut,
    );
    // ให้แสง pulse ไปกลับ
    _glowController.repeat(reverse: true);

    // ✅ ใช้เมธอดใหม่จาก BouncingHeadController
    widget.controller.addHeadListener(_index, _updatePosition);
  }

  void _initializePosition() {
    final random = math.Random();
    _position = Offset(
      random.nextDouble() * (widget.containerSize.width - 120),
      random.nextDouble() * (widget.containerSize.height - 60),
    );
    _velocity = Offset(
      (random.nextDouble() - 0.5) * 2, // -1..1
      (random.nextDouble() - 0.5) * 2, // -1..1
    );
  }

  void _updatePosition() {
    if (!mounted) return;

    setState(() {
      _position += _velocity;

      // ชนขอบ -> สะท้อนทิศ
      if (_position.dx <= 0 || _position.dx >= widget.containerSize.width - 120) {
        _velocity = Offset(-_velocity.dx, _velocity.dy);
      }
      if (_position.dy <= 0 || _position.dy >= widget.containerSize.height - 60) {
        _velocity = Offset(_velocity.dx, -_velocity.dy);
      }

      // ล็อกให้อยู่ในกรอบ
      _position = Offset(
        _position.dx.clamp(0, widget.containerSize.width - 120),
        _position.dy.clamp(0, widget.containerSize.height - 60),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: Listenable.merge([
        widget.explodeAnimation,
        widget.respawnAnimation,
        _glowAnimation,
      ]),
      builder: (context, child) {
        final explodeValue = widget.explodeAnimation.value;   // 0..1
        final respawnValue = widget.respawnAnimation.value;   // 0..1

        // ถ้ากำลังระเบิดเกินครึ่ง ให้ซ่อนเลย
        if (explodeValue > 0.5) {
          return const SizedBox.shrink();
        }

        // factor ป้องกันค่าติดลบ/เกิน 1
        final double factor =
            (1.0 - explodeValue + respawnValue).clamp(0.0, 1.0);

        return Positioned(
          left: _position.dx,
          top: _position.dy,
          child: Transform.scale(
            scale: factor,
            child: Opacity(
              opacity: factor,
              child: GestureDetector(
                key: widget.headKey,
                onTap: widget.onTap,
                child: Container(
                  width: 120,
                  height: 60,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.purple.withOpacity(_glowAnimation.value * 0.5),
                        blurRadius: 20,
                        spreadRadius: 5,
                      ),
                    ],
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: CachedNetworkImage(
                      imageUrl: widget.community.headImageUrl,
                      fit: BoxFit.cover,
                      placeholder: (context, url) => Container(
                        color: Colors.grey[800],
                        child: const Center(
                          child: CircularProgressIndicator(strokeWidth: 2),
                        ),
                      ),
                      errorWidget: (context, url, error) => Container(
                        color: Colors.grey[800],
                        child: const Icon(Icons.group, color: Colors.white54),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  @override
  void dispose() {
    // ✅ เมธอดใหม่
    widget.controller.removeHeadListener(_index);
    _glowController.dispose();
    super.dispose();
  }
}
