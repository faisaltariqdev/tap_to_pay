import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:lottie/lottie.dart';
import '../../../app/themes/colors.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/values/assets.dart';

class PaymentAnimation extends StatefulWidget {
  final String? animationPath;
  final double? width;
  final double? height;

  const PaymentAnimation({
    super.key,
    this.animationPath,
    this.width,
    this.height,
  });

  @override
  State<PaymentAnimation> createState() => _PaymentAnimationState();
}

class _PaymentAnimationState extends State<PaymentAnimation>
    with TickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _fadeAnimation;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _setupAnimations();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _setupAnimations() {
    _controller = AnimationController(
      duration: const Duration(seconds: 2),
      vsync: this,
    );

    _fadeAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _controller,
      curve: Curves.easeIn,
    ));

    _scaleAnimation = Tween<double>(
      begin: 0.5,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _controller,
      curve: Curves.elasticOut,
    ));

    _controller.repeat(reverse: true);
  }

  @override
  Widget build(BuildContext context) {
    return Center(
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, child) {
          return FadeTransition(
            opacity: _fadeAnimation,
            child: ScaleTransition(
              scale: _scaleAnimation,
              child: _buildAnimationContent(),
            ),
          );
        },
      ),
    );
  }

  Widget _buildAnimationContent() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      mainAxisSize: MainAxisSize.min,
      children: [
        // Lottie Animation or Custom Animation
        SizedBox(
          width: widget.width ?? 120,
          height: widget.height ?? 120,
          child: _buildLottieAnimation(),
        ),
        
        const SizedBox(height: 16),
        
        // Processing Text
        _buildProcessingText(),
      ],
    );
  }

  Widget _buildLottieAnimation() {
    // For now, always use custom animation to avoid asset loading issues
    // In production, you can add the actual Lottie files and enable this
    return _buildCustomAnimation();
    
    // Uncomment this when you have actual Lottie files:
    // try {
    //   return Lottie.asset(
    //     widget.animationPath ?? AppAssets.paymentProcessing,
    //     width: widget.width ?? 150,
    //     height: widget.height ?? 150,
    //     fit: BoxFit.contain,
    //   );
    // } catch (e) {
    //   return _buildCustomAnimation();
    // }
  }

  Widget _buildCustomAnimation() {
    return Container(
      width: widget.width ?? 120,
      height: widget.height ?? 120,
      decoration: BoxDecoration(
        color: AppColors.primary.withOpacity(0.1),
        shape: BoxShape.circle,
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Rotating circle
          AnimatedBuilder(
            animation: _controller,
            builder: (context, child) {
              return Transform.rotate(
                angle: _controller.value * 2 * 3.14159,
                child: Container(
                  width: 100,
                  height: 100,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: AppColors.primary,
                      width: 2,
                    ),
                  ),
                  child: CustomPaint(
                    painter: PaymentProcessingPainter(
                      progress: _controller.value,
                    ),
                  ),
                ),
              );
            },
          ),
          
          // Center icon
          Container(
            width: 50,
            height: 50,
            decoration: BoxDecoration(
              color: AppColors.primary,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.payment,
              color: Colors.white,
              size: 24,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProcessingText() {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          'Processing Payment',
          style: Get.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w600,
            color: AppColors.onSurface,
            fontSize: 16,
          ),
        ),
        
        const SizedBox(height: 8),
        
        Text(
          'Please wait...',
          style: Get.textTheme.bodySmall?.copyWith(
            color: AppColors.onSurface.withOpacity(0.7),
            fontSize: 12,
          ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
}

// Custom painter for payment processing animation
class PaymentProcessingPainter extends CustomPainter {
  final double progress;

  PaymentProcessingPainter({required this.progress});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = AppColors.primary
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round;

    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2 - 4;

    // Draw progress arc
    final sweepAngle = 2 * 3.14159 * progress;
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -3.14159 / 2, // Start from top
      sweepAngle,
      false,
      paint,
    );

    // Draw pulsing dots (simplified for smaller size)
    final dotCount = 6;
    for (int i = 0; i < dotCount; i++) {
      final angle = (i / dotCount) * 2 * 3.14159;
      final dotProgress = (progress + (i / dotCount)) % 1.0;
      final opacity = (1 - dotProgress) * 0.8 + 0.2;
      
      paint.color = AppColors.primary.withOpacity(opacity);
      
      final dotX = center.dx + radius * 1.1 * cos(angle);
      final dotY = center.dy + radius * 1.1 * sin(angle);
      
      canvas.drawCircle(
        Offset(dotX, dotY),
        2,
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}

// Helper function for cosine
double cos(double radians) {
  return math.cos(radians);
}

// Helper function for sine
double sin(double radians) {
  return math.sin(radians);
}
