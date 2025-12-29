import 'dart:math';
import 'package:flutter/material.dart';
//import 'package:flutter_finalproject/FiftyOffPage.dart';
import 'package:procopy/features/customer%20dashboard/100_percentoff.dart';
import 'package:procopy/features/customer%20dashboard/Buyone_getone.dart';
import 'package:procopy/features/customer%20dashboard/Mystery_gift.dart';
import 'package:procopy/features/customer%20dashboard/NoLuck_page.dart';
import 'package:procopy/features/customer%20dashboard/Ten_percentoff_page.dart';
import 'package:procopy/features/customer%20dashboard/free_delivery.dart';

void main() => runApp(const SpinWinApp());

class SpinWinApp extends StatelessWidget {
  const SpinWinApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Spin & Win',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(primarySwatch: Colors.deepPurple),
      home: const SpinAndWinPage(),
    );
  }
}

class SpinAndWinPage extends StatefulWidget {
  const SpinAndWinPage({super.key});

  @override
  State<SpinAndWinPage> createState() => _SpinAndWinPageState();
}

class _SpinAndWinPageState extends State<SpinAndWinPage>
    with SingleTickerProviderStateMixin {
  final List<String> offers = [
    
    '10% Discount',
    'Free Delivery',
    '₹100 OFF',
    'No Luck 😅',
    'Buy 1 Get 1',
    'Mystery Gift 🎁'
  ];

  late AnimationController _controller;
  late Animation<double> _animation;
  double _angle = 0;
  bool _isSpinning = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 5),
    );

    _animation = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeOut,
    );
  }

  void _spinWheel() {
    if (_isSpinning) return;
    setState(() => _isSpinning = true);

    // Random spin between 5–10 full rotations
    final random = Random();
    final randomTurns = 5 + random.nextInt(5);
    final randomAngle = random.nextDouble() * 2 * pi;
    final newAngle = randomTurns * 2 * pi + randomAngle;

    _controller.reset();
    _animation = Tween<double>(begin: _angle, end: newAngle).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOut),
    )
      ..addListener(() {
        setState(() {});
      })
      ..addStatusListener((status) {
        if (status == AnimationStatus.completed) {
          setState(() {
            _isSpinning = false;
            _angle = newAngle % (2 * pi);
          });
          _showPrizeDialog();
        }
      });

    _controller.forward();
  }

  void _showPrizeDialog() {
    final index = _calculateSelected(offers.length, _angle);
    final prize = offers[index];
    showDialog(
    context: context,
    builder: (_) => AlertDialog(
      title: const Text('🎉 Congratulations!'),
      content: Text('You won: $prize'),
      actions: [
        TextButton(
          onPressed: () {
            Navigator.pop(context);

            // 🔹 Navigate based on the prize
            switch (prize) {
              case '10% Discount':
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const TenPercentOffPage()),
                );
                break;

              case 'Free Delivery':
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const FreeDeliveryPage()),
                );
                break;

              case '₹100 OFF':
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const HundredOffPage()),
                );
                break;

              case 'Buy 1 Get 1':
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const BuyOneGetOnePage()),
                );
                break;

              

              case 'Mystery Gift 🎁':
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const MysteryGiftPage()),
                );
                break;

              case 'No Luck 😅':
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const NoLuckPage()),
                );
                break;
                
            }
          },
          child: const Text('OK'),
        ),
      ],
    ),
  );
}

    

  int _calculateSelected(int itemCount, double angle) {
    final double sectorAngle = 2 * pi / itemCount;
    final double adjustedAngle = (2 * pi - (angle % (2 * pi))) + pi / itemCount;
    return (adjustedAngle ~/ sectorAngle) % itemCount;
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors:  [Colors.black, Colors.black],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text(
                '🎡 Spin & Win Exciting Offers!',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 26,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 30),
              Stack(
                alignment: Alignment.center,
                children: [
                  Transform.rotate(
                    angle: _animation.value,
                    child: CustomPaint(
                      size: Size(size.width * 0.8, size.width * 0.8),
                      painter: WheelPainter(offers: offers),
                    ),
                  ),
                  Positioned(
                    top: size.width * 0.02,
                    child: Container(
                      width: 20,
                      height: 40,
                      decoration: const BoxDecoration(
                        color: Colors.yellow,
                        borderRadius: BorderRadius.vertical(
                            bottom: Radius.circular(10)),
                      ),
                    ),
                  ),
                  // Spin button
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.amber,
                      padding: const EdgeInsets.symmetric(
                          horizontal: 28, vertical: 14),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(30)),
                    ),
                    onPressed: _spinWheel,
                    child: _isSpinning
                        ? const SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(
                              color: Colors.white,
                              strokeWidth: 2,
                            ),
                          )
                        : const Text(
                            'SPIN NOW',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                  ),
                ],
              ),
              const SizedBox(height: 30),
            ],
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }
}

class WheelPainter extends CustomPainter {
  final List<String> offers;
  WheelPainter({required this.offers});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2;
    final angle = 2 * pi / offers.length;
    final paint = Paint()..style = PaintingStyle.fill;

    final colors = [
      Colors.red,
      Colors.blue,
      Colors.green,
      Colors.orange,
      Colors.purple,
      Colors.pink,
      Colors.teal,
      Colors.indigo,
    ];

    for (int i = 0; i < offers.length; i++) {
      paint.color = colors[i % colors.length];
      final startAngle = i * angle;
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        startAngle,
        angle,
        true,
        paint,
      );

      // Draw text
      final textPainter = TextPainter(
        text: TextSpan(
          text: offers[i],
          style: const TextStyle(
            color: Colors.white,
            fontSize: 14,
            fontWeight: FontWeight.bold,
          ),
        ),
        textDirection: TextDirection.ltr,
      );
      textPainter.layout();

      final x = center.dx + (radius * 0.6) * cos(startAngle + angle / 2);
      final y = center.dy + (radius * 0.6) * sin(startAngle + angle / 2);

      canvas.save();
      canvas.translate(x, y);
      canvas.rotate(startAngle + angle / 2);
      textPainter.paint(
          canvas, Offset(-textPainter.width / 2, -textPainter.height / 2));
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}