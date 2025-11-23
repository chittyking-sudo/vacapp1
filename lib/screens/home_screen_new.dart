import 'package:flutter/material.dart';
import 'dart:math' as math;
import 'package:page_transition/page_transition.dart';
import 'identity_form_screen.dart';

class HomeScreenNew extends StatefulWidget {
  const HomeScreenNew({super.key});

  @override
  State<HomeScreenNew> createState() => _HomeScreenNewState();
}

class _HomeScreenNewState extends State<HomeScreenNew> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  
  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 20),
    )..repeat();
  }
  
  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          color: Colors.white, // 白色背景,匹配新HTML设计
        ),
        child: SafeArea(
          child: Column(
            children: [
              // 3D Galaxy Effect
              Expanded(
                flex: 2,
                child: Stack(
                  children: [
                    // Network points (灰蓝色点阵)
                    ...List.generate(200, (index) {
                      return AnimatedBuilder(
                        animation: _controller,
                        builder: (context, child) {
                          final random = math.Random(index);
                          // 在球面上分布点
                          final phi = random.nextDouble() * math.pi * 2;
                          final theta = random.nextDouble() * math.pi;
                          final radius = 120.0;
                          
                          final centerX = MediaQuery.of(context).size.width / 2;
                          final centerY = MediaQuery.of(context).size.height * 0.35;
                          
                          final rotatedPhi = phi + _controller.value * 0.5;
                          final x = centerX + radius * math.sin(theta) * math.cos(rotatedPhi);
                          final y = centerY + radius * math.sin(theta) * math.sin(rotatedPhi);
                          
                          return Positioned(
                            left: x - 2,
                            top: y - 2,
                            child: Container(
                              width: 4,
                              height: 4,
                              decoration: BoxDecoration(
                                color: const Color(0xFFa0b0c0).withValues(alpha: 0.8),
                                shape: BoxShape.circle,
                              ),
                            ),
                          );
                        },
                      );
                    }),
                    
                    // Outer ring (外围十二边形)
                    Center(
                      child: AnimatedBuilder(
                        animation: _controller,
                        builder: (context, child) {
                          return Transform.rotate(
                            angle: _controller.value * 0.1, // 缓慢旋转
                            child: SizedBox(
                              width: 280,
                              height: 280,
                              child: CustomPaint(
                                painter: OuterRingPainter(_controller.value),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                    
                    // Title
                    Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Text(
                            '平行时空游记',
                            style: TextStyle(
                              fontSize: 48,
                              fontWeight: FontWeight.w900,
                              color: Colors.black,
                              letterSpacing: 8,
                              shadows: [
                                Shadow(
                                  offset: Offset(2, 2),
                                  blurRadius: 0,
                                  color: Colors.black,
                                ),
                                Shadow(
                                  offset: Offset(-2, 2),
                                  blurRadius: 0,
                                  color: Colors.black,
                                ),
                                Shadow(
                                  offset: Offset(2, -2),
                                  blurRadius: 0,
                                  color: Colors.black,
                                ),
                                Shadow(
                                  offset: Offset(-2, -2),
                                  blurRadius: 0,
                                  color: Colors.black,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              
              // Video placeholder area
              Container(
                margin: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                height: 200,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.2),
                    width: 1,
                  ),
                ),
                child: Stack(
                  children: [
                    Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.play_circle_outline,
                            size: 64,
                            color: Colors.white.withValues(alpha: 0.6),
                          ),
                          const SizedBox(height: 12),
                          Text(
                            '宣传影片',
                            style: TextStyle(
                              fontSize: 16,
                              color: Colors.white.withValues(alpha: 0.6),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              
              // Start button
              Padding(
                padding: const EdgeInsets.all(24),
                child: SizedBox(
                  width: double.infinity,
                  height: 56,
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.push(
                        context,
                        PageTransition(
                          type: PageTransitionType.rightToLeft,
                          child: const IdentityFormScreen(),
                        ),
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF18206F),
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(28),
                      ),
                      elevation: 8,
                    ),
                    child: const Text(
                      '开启你的平行时空之旅',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 2,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class OuterRingPainter extends CustomPainter {
  final double progress;
  
  OuterRingPainter(this.progress);
  
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0xFFa0b0c0).withValues(alpha: 0.8)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2 * 0.85;
    final segments = 12; // 十二边形
    
    // 绘制十二边形外框
    final path = Path();
    for (int i = 0; i <= segments; i++) {
      final angle = (i / segments) * 2 * math.pi;
      final x = center.dx + radius * math.cos(angle - math.pi / 2);
      final y = center.dy + radius * math.sin(angle - math.pi / 2);
      
      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }
    canvas.drawPath(path, paint);
    
    // 绘制内部连接线
    for (int i = 0; i < segments; i++) {
      final angle1 = (i / segments) * 2 * math.pi;
      final x1 = center.dx + radius * math.cos(angle1 - math.pi / 2);
      final y1 = center.dy + radius * math.sin(angle1 - math.pi / 2);
      
      // 连接到对面的点
      final oppositeIndex = (i + segments ~/ 2) % segments;
      final angle2 = (oppositeIndex / segments) * 2 * math.pi;
      final x2 = center.dx + radius * math.cos(angle2 - math.pi / 2);
      final y2 = center.dy + radius * math.sin(angle2 - math.pi / 2);
      
      canvas.drawLine(Offset(x1, y1), Offset(x2, y2), paint);
      
      // 连接到1/3位置的点
      final thirdIndex = (i + segments ~/ 3) % segments;
      final angle3 = (thirdIndex / segments) * 2 * math.pi;
      final x3 = center.dx + radius * math.cos(angle3 - math.pi / 2);
      final y3 = center.dy + radius * math.sin(angle3 - math.pi / 2);
      
      canvas.drawLine(Offset(x1, y1), Offset(x3, y3), paint);
    }
  }
  
  @override
  bool shouldRepaint(OuterRingPainter oldDelegate) => true;
}
