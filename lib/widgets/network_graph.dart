import 'dart:math';
import 'package:flutter/material.dart';

class NetworkGraph extends StatelessWidget {
  final Map<String, int> spread;
  final String newsTitle;

  const NetworkGraph({
    super.key,
    required this.spread,
    required this.newsTitle,
  });

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _StaticNetworkPainter(spread, newsTitle),
      size: Size.infinite,
    );
  }
}

class _StaticNetworkPainter extends CustomPainter {
  final Map<String, int> spread;
  final String newsTitle;

  _StaticNetworkPainter(this.spread, this.newsTitle);

  @override
  void paint(Canvas canvas, Size size) {
    if (spread.isEmpty) return;

    final center = Offset(size.width / 2, size.height / 2);

    // Fixed offsets for nodes
    final fixedOffsets = <Offset>[
      Offset(-70, -280),
      Offset(130, -200),
      Offset(150, 120),
      Offset(-120, 180),
      Offset(-200, -80),
      Offset(100, -180),
      Offset(-120, 150),
    ];

    final nodeSizes = [50.0, 60.0, 40.0, 55.0, 45.0, 65.0, 50.0];
    final borderColors = [
      Colors.deepPurple,
      Colors.blue,
      Colors.green,
      Colors.orange,
      Colors.purple,
      Colors.teal,
      Colors.brown,
    ];

    final positions = <String, Offset>{};
    final keys = spread.keys.toList();

    for (var i = 0; i < keys.length; i++) {
      final offset = fixedOffsets[i % fixedOffsets.length];
      positions[keys[i]] = center + offset;
    }

    // Draw edges
    spread.forEach((platform, count) {
      final edgePaint = Paint()
        ..color = Colors.grey.shade600
        ..strokeWidth = max(2.0, count.toDouble() / 5);
      canvas.drawLine(center, positions[platform]!, edgePaint);
    });

    // Draw platform nodes
    for (var i = 0; i < keys.length; i++) {
      final platform = keys[i];
      final count = spread[platform]!;
      final p = positions[platform]!;
      final nodeR = nodeSizes[i % nodeSizes.length];
      final border = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3
        ..color = borderColors[i % borderColors.length];
      final nodePaint = Paint()..color = Colors.white;

      canvas.drawCircle(p, nodeR, nodePaint);
      canvas.drawCircle(p, nodeR, border);

      final tp = TextPainter(
        text: TextSpan(
          text: '$platform\n$count',
          style: const TextStyle(color: Colors.black, fontSize: 12),
        ),
        textAlign: TextAlign.center,
        textDirection: TextDirection.ltr,
      )..layout(maxWidth: nodeR * 2);

      final offset = p - Offset(tp.width / 2, tp.height / 2);
      tp.paint(canvas, offset);
    }

    // Draw center fake news node
    final fakeR = 120.0;
    final nodePaint = Paint()..color = Colors.white;
    final fakeBorder = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4
      ..color = Colors.redAccent;

    canvas.drawCircle(center, fakeR, nodePaint);
    canvas.drawCircle(center, fakeR, fakeBorder);

    final totalShares = spread.values.fold<int>(0, (sum, count) => sum + count);

    // Draw news title and total shares
    final title = TextPainter(
      text: TextSpan(
        text: '$newsTitle\n$totalShares shares',
        style: const TextStyle(
          color: Colors.black,
          fontWeight: FontWeight.bold,
          fontSize: 16,
        ),
      ),
      textAlign: TextAlign.center,
      textDirection: TextDirection.ltr,
    )..layout(maxWidth: fakeR * 2);

    final titleOffset = center - Offset(title.width / 2, title.height / 2);
    title.paint(canvas, titleOffset);
  }

  @override
  bool shouldRepaint(covariant _StaticNetworkPainter oldDelegate) => false;
}
