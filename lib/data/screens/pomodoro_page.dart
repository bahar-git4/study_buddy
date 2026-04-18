import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';

class PomodoroPage extends StatefulWidget {
  const PomodoroPage({super.key});

  @override
  State<PomodoroPage> createState() => _PomodoroPageState();
}

class _PomodoroPageState extends State<PomodoroPage> with TickerProviderStateMixin {
  int workTime = 25; // dakika
  int breakTime = 5; // dakika
  bool isRunning = false;
  bool onBreak = false;
  int secondsLeft = 25 * 60;

  Timer? timer;

  // Farklı arka plan görselleri veya renkler
  final List<Color> bgColors = [
    Colors.blue.shade900, // gece
    Colors.green.shade700, // doğa
    Colors.purple.shade700, // uzay
    Colors.orange.shade400, // gün batımı
    Colors.cyan.shade400, // su altı
  ];

  Color currentBg = Colors.blue.shade900;

  // Basit animasyon için bir hareket eden daireler
  final List<Offset> bubbles = [];
  late AnimationController bubbleController;

  @override
  void initState() {
    super.initState();

    // Rastgele arka plan seç
    currentBg = bgColors[Random().nextInt(bgColors.length)];

    // Bubble animasyonu
    bubbleController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 5),
    )..repeat();

    // Başlangıçta birkaç bubble ekle
    for (int i = 0; i < 20; i++) {
      bubbles.add(Offset(Random().nextDouble(), Random().nextDouble()));
    }
  }

  @override
  void dispose() {
    timer?.cancel();
    bubbleController.dispose();
    super.dispose();
  }

  void startTimer() {
    if (isRunning) return;

    isRunning = true;

    timer = Timer.periodic(const Duration(seconds: 1), (t) {
      setState(() {
        if (secondsLeft > 0) {
          secondsLeft--;
        } else {
          // Süre bittiğinde
          if (onBreak) {
            secondsLeft = workTime * 60;
            onBreak = false;
            currentBg = bgColors[Random().nextInt(bgColors.length)];
          } else {
            secondsLeft = breakTime * 60;
            onBreak = true;
            currentBg = bgColors[Random().nextInt(bgColors.length)];
          }
        }
      });
    });
  }

  void resetTimer() {
    timer?.cancel();
    isRunning = false;
    onBreak = false;
    secondsLeft = workTime * 60;
    currentBg = bgColors[Random().nextInt(bgColors.length)];
    setState(() {});
  }

  String formatTime(int sec) {
    int m = sec ~/ 60;
    int s = sec % 60;
    return '${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Pomodoro ⏱'),
        centerTitle: true,
      ),
      body: Stack(
        children: [
          // Arka plan
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [currentBg.withOpacity(0.8), currentBg],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
          ),
          // Bubble animasyonu
          AnimatedBuilder(
            animation: bubbleController,
            builder: (context, child) {
              return CustomPaint(
                painter: BubblePainter(bubbles, bubbleController.value),
                child: Container(),
              );
            },
          ),
          // Pomodoro sayaç ve butonlar
          Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  onBreak ? 'Mola Zamanı' : 'Çalışma Zamanı',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 20),
                Text(
                  formatTime(secondsLeft),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 48,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 40),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    ElevatedButton(
                      onPressed: startTimer,
                      child: const Text('Başlat'),
                    ),
                    const SizedBox(width: 20),
                    ElevatedButton(
                      onPressed: resetTimer,
                      child: const Text('Sıfırla'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// Bubble animasyonu için CustomPainter
class BubblePainter extends CustomPainter {
  final List<Offset> bubbles;
  final double progress;

  BubblePainter(this.bubbles, this.progress);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = Colors.white.withOpacity(0.5);

    for (var bubble in bubbles) {
      final x = (bubble.dx * size.width + progress * 100) % size.width;
      final y = (bubble.dy * size.height + progress * 50) % size.height;
      canvas.drawCircle(Offset(x, y), 10, paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}