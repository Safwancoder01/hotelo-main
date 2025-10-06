//touch animation page
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:audioplayers/audioplayers.dart';
import 'dart:math' show sin, pi;

enum AnimationType {
  scale, // Simple scale animation
  rotate, // 3D rotation
  glow, // Neon glow effect
  bounce, // Bouncy effect
  wave, // Wave ripple effect
}

class TouchAnimation extends StatefulWidget {
  final Widget child;
  final VoidCallback onTap;
  final bool enableSound;
  final bool enableHaptic;
  final double scale;
  final AnimationType animationType;
  final Color glowColor;
  final Duration duration;

  const TouchAnimation({
    Key? key,
    required this.child,
    required this.onTap,
    this.enableSound = true,
    this.enableHaptic = true,
    this.scale = 0.95,
    this.animationType = AnimationType.scale,
    this.glowColor = const Color(0xFF8B00FF),
    this.duration = const Duration(milliseconds: 150),
  }) : super(key: key);

  @override
  _TouchAnimationState createState() => _TouchAnimationState();
}

class _TouchAnimationState extends State<TouchAnimation> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;
  late Animation<double> _rotateAnimation;
  late Animation<double> _glowAnimation;
  final AudioPlayer _audioPlayer = AudioPlayer();
  bool _isPressed = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: widget.duration,
      vsync: this,
    );

    _scaleAnimation = Tween<double>(
      begin: 1.0,
      end: widget.scale,
    ).animate(CurvedAnimation(
      parent: _controller,
      curve: widget.animationType == AnimationType.bounce 
          ? Curves.elasticIn
          : Curves.easeInOut,
    ));

    _rotateAnimation = Tween<double>(
      begin: 0.0,
      end: widget.animationType == AnimationType.rotate ? 0.05 : 0.02,
    ).animate(CurvedAnimation(
      parent: _controller,
      curve: Curves.easeInOut,
    ));

    _glowAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _controller,
      curve: Curves.easeInOut,
    ));
  }

  Future<void> _playSound() async {
    if (widget.enableSound) {
      await _audioPlayer.play(AssetSource('sounds/click.mp3'));
    }
  }

  Future<void> _triggerHaptic() async {
    if (widget.enableHaptic) {
      switch (widget.animationType) {
        case AnimationType.scale:
          HapticFeedback.lightImpact();
          break;
        case AnimationType.rotate:
          HapticFeedback.mediumImpact();
          break;
        case AnimationType.glow:
          HapticFeedback.selectionClick();
          break;
        case AnimationType.bounce:
          HapticFeedback.heavyImpact();
          break;
        case AnimationType.wave:
          await HapticFeedback.vibrate();
          break;
      }
    }
  }

  void _handleTapDown(TapDownDetails details) {
    setState(() => _isPressed = true);
    _controller.forward();
    _playSound();
    _triggerHaptic();
  }

  void _handleTapUp(TapUpDetails details) {
    setState(() => _isPressed = false);
    _controller.reverse();
    widget.onTap();
  }

  void _handleTapCancel() {
    setState(() => _isPressed = false);
    _controller.reverse();
  }

  @override
  void dispose() {
    _controller.dispose();
    _audioPlayer.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: _handleTapDown,
      onTapUp: _handleTapUp,
      onTapCancel: _handleTapCancel,
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, child) {
          return Transform(
            alignment: Alignment.center,
            transform: _buildTransform(),
            child: Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
                boxShadow: _buildShadows(),
              ),
              child: widget.child,
            ),
          );
        },
      ),
    );
  }

  Matrix4 _buildTransform() {
    final transform = Matrix4.identity()..setEntry(3, 2, 0.001);
    
    switch (widget.animationType) {
      case AnimationType.scale:
        transform.scale(_scaleAnimation.value);
        break;
      case AnimationType.rotate:
        transform
          ..rotateX(_rotateAnimation.value)
          ..rotateY(_rotateAnimation.value)
          ..scale(_scaleAnimation.value);
        break;
      case AnimationType.glow:
        transform.scale(_scaleAnimation.value);
        break;
      case AnimationType.bounce:
        transform
          ..scale(_scaleAnimation.value * 1.05)
          ..translate(0.0, _scaleAnimation.value * 2.0);
        break;
      case AnimationType.wave:
        final wave = sin(_controller.value * pi) * 0.02;
        transform
          ..scale(_scaleAnimation.value)
          ..rotateX(wave)
          ..rotateY(wave);
        break;
    }
    
    return transform;
  }

  List<BoxShadow> _buildShadows() {
    final List<BoxShadow> shadows = [];
    
    switch (widget.animationType) {
      case AnimationType.glow:
        shadows.add(BoxShadow(
          color: widget.glowColor.withOpacity(0.5 * _glowAnimation.value),
          blurRadius: 20 * _glowAnimation.value,
          spreadRadius: 5 * _glowAnimation.value,
        ));
        shadows.add(BoxShadow(
          color: widget.glowColor.withOpacity(0.3 * _glowAnimation.value),
          blurRadius: 30 * _glowAnimation.value,
          spreadRadius: 10 * _glowAnimation.value,
        ));
        break;
      default:
        shadows.add(BoxShadow(
          color: widget.glowColor.withOpacity(0.3 * (1 - _scaleAnimation.value)),
          blurRadius: 16 * (1 - _scaleAnimation.value),
          spreadRadius: 4 * (1 - _scaleAnimation.value),
        ));
    }
    
    return shadows;
  }
} 