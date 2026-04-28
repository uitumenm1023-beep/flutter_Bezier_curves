import 'package:flutter/material.dart';
import 'dart:math' as math;

void main() {
  runApp(
    MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        scaffoldBackgroundColor: Colors.white, // force white globally
      ),
      home: const PaintingDemo(),
    ),
  );
}

class PaintingDemo extends StatefulWidget {
  const PaintingDemo({super.key});

  @override
  State<PaintingDemo> createState() => _PaintingDemoState();
}

class _PaintingDemoState extends State<PaintingDemo> {
  Offset p0 = const Offset(50, 150);   // start
  Offset p1 = const Offset(100, 50);   // control 1
  Offset p2 = const Offset(200, 250);  // control 2
  Offset p3 = const Offset(250, 150);  // end

  Offset? selectedPoint;

  static const double hitRadius = 20;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white, // force white here too
      appBar: AppBar(title: const Text("Bezier Curve Editor")),
      body: Center(
        child: GestureDetector(
          onPanStart: (details) {
            final pos = details.localPosition;

            if (_isNear(pos, p0)) selectedPoint = p0;
            else if (_isNear(pos, p1)) selectedPoint = p1;
            else if (_isNear(pos, p2)) selectedPoint = p2;
            else if (_isNear(pos, p3)) selectedPoint = p3;
          },
          onPanUpdate: (details) {
            if (selectedPoint == null) return;

            setState(() {
              if (selectedPoint == p0) {
                p0 = details.localPosition;
                selectedPoint = p0;
              } else if (selectedPoint == p1) {
                p1 = details.localPosition;
                selectedPoint = p1;
              } else if (selectedPoint == p2) {
                p2 = details.localPosition;
                selectedPoint = p2;
              } else if (selectedPoint == p3) {
                p3 = details.localPosition;
                selectedPoint = p3;
              }
            });
          },
          onPanEnd: (_) => selectedPoint = null,
          child: Container(
            decoration: BoxDecoration(
              border: Border.all(color: Colors.grey),
              color: Colors.white, // ensure canvas area is white
            ),
            child: CustomPaint(
              size: const Size(300, 300),
              painter: BezierPainter(p0, p1, p2, p3),
            ),
          ),
        ),
      ),
    );
  }

  bool _isNear(Offset a, Offset b) {
    return (a - b).distance < hitRadius;
  }
}

class BezierPainter extends CustomPainter {
  final Offset p0, p1, p2, p3;

  BezierPainter(this.p0, this.p1, this.p2, this.p3);

  @override
  void paint(Canvas canvas, Size size) {
    final curvePaint = Paint()
      ..color = Colors.black
      ..strokeWidth = 4
      ..style = PaintingStyle.stroke;

    final helperPaint = Paint()
      ..color = Colors.grey
      ..strokeWidth = 1;

    final pointPaintStartEnd = Paint()..color = Colors.blue;
    final pointPaintControl = Paint()..color = Colors.red;

    // helper lines
    canvas.drawLine(p0, p1, helperPaint);
    canvas.drawLine(p2, p3, helperPaint);

    // curve
    final path = Path()
      ..moveTo(p0.dx, p0.dy)
      ..cubicTo(
        p1.dx, p1.dy,
        p2.dx, p2.dy,
        p3.dx, p3.dy,
      );

    canvas.drawPath(path, curvePaint);

    // points
    canvas.drawCircle(p0, 8, pointPaintStartEnd);
    canvas.drawCircle(p3, 8, pointPaintStartEnd);
    canvas.drawCircle(p1, 6, pointPaintControl);
    canvas.drawCircle(p2, 6, pointPaintControl);
  }

  @override
  bool shouldRepaint(covariant BezierPainter oldDelegate) => true;
}