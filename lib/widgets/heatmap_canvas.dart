import 'dart:math';

import 'package:flutter/material.dart';

// class HeatmapCanvas extends StatelessWidget {
//   final List<HeatPoint> points;
//   const HeatmapCanvas({super.key, required this.points});

//   @override
//   Widget build(BuildContext context) {
//     return CustomPaint(
//       painter: _HeatPainter(points),
//       size: Size.infinite,
//     );
//   }
// }

// class _HeatPainter extends CustomPainter {
//   final List<HeatPoint> points;
//   _HeatPainter(this.points);

//   @override
//   void paint(Canvas canvas, Size size) {
//     // very rough SE Asia projection box for mock (not geo-accurate)
//     double mapX(double lon) => ((lon - 90) / (130 - 90)) * size.width;
//     double mapY(double lat) => (1 - ((lat - (-10)) / (25 - (-10)))) * size.height;

//     for (final p in points) {
//       final x = mapX(p.longitude);
//       final y = mapY(p.latitude);
//       final double radius = 10.0 + min(60.0, p.postCount.toDouble() * 6.0);
//       final gradient = RadialGradient(colors: [Colors.orange, Colors.red.withOpacity(0.0)]);
//       final rect = Rect.fromCircle(center: Offset(x, y), radius: radius);
//       final paint = Paint()
//         ..shader = gradient.createShader(rect)
//         ..blendMode = BlendMode.plus;
//       canvas.drawCircle(Offset(x, y), radius, paint);
//       // optional label for counts
//       final tp = TextPainter(
//         text: TextSpan(text: '${p.postCount}', style: const TextStyle(color: Colors.black, fontSize: 10)),
//         textDirection: TextDirection.ltr,
//       )..layout();
//       tp.paint(canvas, Offset(x + 6, y + 6));
//     }

//     // black squares simulation
//     final sq = Paint()..color = Colors.black87;
//     for (final p in points.take(25)) {
//       final x = ((p.longitude - 90) / 40) * size.width;
//       final y = (1 - ((p.latitude + 10) / 35)) * size.height;
//       canvas.drawRect(Rect.fromCenter(center: Offset(x, y), width: 6.0, height: 6.0), sq);
//     }
//   }

//   @override
//   bool shouldRepaint(covariant _HeatPainter oldDelegate) => oldDelegate.points != points;
// }


