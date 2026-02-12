import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:lottie/lottie.dart';
import '../../../app/themes/colors.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/values/assets.dart';

class NfcScanner extends StatefulWidget {
  final bool isScanning;
  final VoidCallback onStartScanning;

  const NfcScanner({
    super.key,
    required this.isScanning,
    required this.onStartScanning,
  });

  @override
  State<NfcScanner> createState() => _NfcScannerState();
}

class _NfcScannerState extends State<NfcScanner>
    with TickerProviderStateMixin {
  late AnimationController _pulseController;
  late AnimationController _rippleController;
  late Animation<double> _pulseAnimation;
  late Animation<double> _rippleAnimation;

  @override
  void initState() {
    super.initState();
    _setupAnimations();
  }

  @override
  void dispose() {
    _pulseController.dispose();
    _rippleController.dispose();
    super.dispose();
  }

  void _setupAnimations() {
    _pulseController = AnimationController(
      duration: const Duration(seconds: 2),
      vsync: this,
    );

    _rippleController = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    );

    _pulseAnimation = Tween<double>(
      begin: 0.8,
      end: 1.2,
    ).animate(CurvedAnimation(
      parent: _pulseController,
      curve: Curves.easeInOut,
    ));

    _rippleAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _rippleController,
      curve: Curves.easeOut,
    ));

    if (widget.isScanning) {
      _startAnimations();
    }
  }

  void _startAnimations() {
    _pulseController.repeat(reverse: true);
    _rippleController.repeat();
  }

  void _stopAnimations() {
    _pulseController.stop();
    _rippleController.stop();
  }

  @override
  void didUpdateWidget(NfcScanner oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isScanning != oldWidget.isScanning) {
      if (widget.isScanning) {
        _startAnimations();
      } else {
        _stopAnimations();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        mainAxisSize: MainAxisSize.min,
        children: [
          // NFC Scanner Visual
          _buildNfcScannerVisual(),
          
          const SizedBox(height: 8),
          
          // Scan Button
          if (!widget.isScanning) _buildScanButton(),
        ],
      ),
    );
  }

  Widget _buildNfcScannerVisual() {
    return LayoutBuilder(
      builder: (context, constraints) {
        // More aggressive size reduction
        final maxSize = constraints.maxHeight > 0 
            ? (constraints.maxHeight * 0.6).clamp(80.0, 120.0)
            : 100.0;
        final iconSize = maxSize * 0.7;
        
        return SizedBox(
          width: maxSize,
          height: maxSize,
          child: Stack(
            alignment: Alignment.center,
            children: [
              // Ripple effect when scanning (smaller)
              if (widget.isScanning)
                AnimatedBuilder(
                  animation: _rippleAnimation,
                  builder: (context, child) {
                    return Container(
                      width: maxSize * _rippleAnimation.value * 0.8,
                      height: maxSize * _rippleAnimation.value * 0.8,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: AppColors.primary.withOpacity(
                            (1 - _rippleAnimation.value) * 0.6,
                          ),
                          width: 1.5,
                        ),
                      ),
                    );
                  },
                ),
              
              // Main NFC icon with pulse animation
              AnimatedBuilder(
                animation: _pulseAnimation,
                builder: (context, child) {
                  return Transform.scale(
                    scale: widget.isScanning ? _pulseAnimation.value : 1.0,
                    child: Container(
                      width: iconSize,
                      height: iconSize,
                      decoration: BoxDecoration(
                        color: widget.isScanning 
                            ? AppColors.primary.withOpacity(0.1)
                            : AppColors.surfaceVariant,
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: widget.isScanning 
                              ? AppColors.primary
                              : AppColors.primary.withOpacity(0.3),
                          width: 2,
                        ),
                      ),
                      child: Icon(
                        Icons.contactless,
                        size: iconSize * 0.6,
                        color: widget.isScanning 
                            ? AppColors.primary
                            : AppColors.primary.withOpacity(0.5),
                      ),
                    ),
                  );
                },
              ),
              
              // NFC waves animation (simplified)
              if (widget.isScanning)
                Positioned(
                  top: 0,
                  left: 0,
                  right: 0,
                  bottom: 0,
                  child: CustomPaint(
                    painter: NfcWavesPainter(),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildScanButton() {
    return Container(
      width: double.infinity,
      height: 40,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        gradient: LinearGradient(
          colors: [AppColors.primary, AppColors.primaryDark],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withOpacity(0.2),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: widget.onStartScanning,
          borderRadius: BorderRadius.circular(12),
          child: Container(
            padding: const EdgeInsets.symmetric(
              horizontal: 12,
              vertical: 8,
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.contactless,
                  color: AppColors.onPrimary,
                  size: 16,
                ),
                const SizedBox(width: 8),
                Text(
                  'Start NFC Scan',
                  style: Get.textTheme.bodyMedium?.copyWith(
                    color: AppColors.onPrimary,
                    fontWeight: FontWeight.w600,
                    fontSize: 14,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// Custom painter for NFC waves
class NfcWavesPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = AppColors.primary.withOpacity(0.3)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;

    final center = Offset(size.width / 2, size.height / 2);
    
    // Draw multiple wave circles
    for (int i = 0; i < 3; i++) {
      final radius = (size.width / 2) * (0.3 + (i * 0.2));
      canvas.drawCircle(center, radius, paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}
