import 'package:flutter/material.dart';

class GirlAssistantOverlay extends StatelessWidget {
  final String message;
  final VoidCallback onClose;

  const GirlAssistantOverlay({
    super.key,
    required this.message,
    required this.onClose,
  });

  @override
  Widget build(BuildContext context) {
    final screenW = MediaQuery.of(context).size.width;
    final bubbleMaxW = (screenW - 140).clamp(180.0, 290.0);

    return Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        // Full-body Girl Illustration (no box around her)
        SizedBox(
          width: 96,
          height: 190,
          child: CustomPaint(
            painter: _FullGirlPainter(),
          ),
        ),
        const SizedBox(width: 6),
        // Speech bubble
        Container(
          constraints: BoxConstraints(maxWidth: bubbleMaxW),
          margin: const EdgeInsets.only(bottom: 70),
          padding: const EdgeInsets.fromLTRB(14, 12, 10, 12),
          decoration: BoxDecoration(
            color: const Color(0xF5141C3B),
            borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(18),
              topRight: Radius.circular(18),
              bottomRight: Radius.circular(18),
              bottomLeft: Radius.circular(4),
            ),
            border: Border.all(color: const Color(0xFFF5C451), width: 1.5),
            boxShadow: const [BoxShadow(color: Colors.black54, blurRadius: 16)],
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Flexible(
                child: Text(
                  message,
                  style: const TextStyle(fontSize: 12.5, height: 1.45, color: Color(0xFFF8FAFC)),
                ),
              ),
              const SizedBox(width: 6),
              InkWell(
                onTap: onClose,
                child: const Icon(Icons.close, size: 17, color: Color(0xFFF5C451)),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _FullGirlPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final cx = w * 0.5;

    final hairPaint = Paint()..color = const Color(0xFF1A1423);
    final skinPaint = Paint()..color = const Color(0xFFF2B89B);
    final dressPaint = Paint()..color = const Color(0xFFD81B60);
    final goldPaint = Paint()..color = const Color(0xFFF5C451);
    final shoePaint = Paint()..color = const Color(0xFF3E2723);

    // Back long hair
    final backHair = Path()
      ..moveTo(cx - 20, h * 0.14)
      ..quadraticBezierTo(cx - 27, h * 0.36, cx - 22, h * 0.48)
      ..lineTo(cx + 22, h * 0.48)
      ..quadraticBezierTo(cx + 27, h * 0.36, cx + 20, h * 0.14)
      ..close();
    canvas.drawPath(backHair, hairPaint);

    // Legs
    canvas.drawRRect(
      RRect.fromRectAndRadius(Rect.fromLTWH(cx - 12, h * 0.72, 8, h * 0.22), const Radius.circular(4)),
      skinPaint,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(Rect.fromLTWH(cx + 4, h * 0.72, 8, h * 0.22), const Radius.circular(4)),
      skinPaint,
    );

    // Shoes
    canvas.drawOval(Rect.fromLTWH(cx - 14, h * 0.92, 12, 7), shoePaint);
    canvas.drawOval(Rect.fromLTWH(cx + 3, h * 0.92, 12, 7), shoePaint);

    // Skirt / Saree lower drape
    final skirt = Path()
      ..moveTo(cx - 14, h * 0.45)
      ..lineTo(cx + 14, h * 0.45)
      ..lineTo(cx + 26, h * 0.76)
      ..lineTo(cx - 26, h * 0.76)
      ..close();
    canvas.drawPath(skirt, dressPaint);

    // Gold border on skirt
    canvas.drawRect(Rect.fromLTWH(cx - 24, h * 0.73, 48, 4), goldPaint);

    // Torso / Blouse
    final torso = Path()
      ..moveTo(cx - 15, h * 0.29)
      ..lineTo(cx + 15, h * 0.29)
      ..lineTo(cx + 13, h * 0.46)
      ..lineTo(cx - 13, h * 0.46)
      ..close();
    canvas.drawPath(torso, dressPaint);

    // Golden Saree Sash (Osariya Pallu)
    final sash = Path()
      ..moveTo(cx - 15, h * 0.29)
      ..lineTo(cx - 6, h * 0.29)
      ..lineTo(cx + 14, h * 0.46)
      ..lineTo(cx + 5, h * 0.46)
      ..close();
    canvas.drawPath(sash, goldPaint);

    // Left arm (resting)
    canvas.drawLine(
      Offset(cx - 15, h * 0.31),
      Offset(cx - 23, h * 0.49),
      Paint()
        ..color = const Color(0xFFF2B89B)
        ..strokeWidth = 6.5
        ..strokeCap = StrokeCap.round,
    );

    // Right arm (pointing toward speech bubble)
    canvas.drawLine(
      Offset(cx + 15, h * 0.31),
      Offset(cx + 31, h * 0.24),
      Paint()
        ..color = const Color(0xFFF2B89B)
        ..strokeWidth = 6.5
        ..strokeCap = StrokeCap.round,
    );

    // Neck
    canvas.drawRect(Rect.fromLTWH(cx - 4, h * 0.24, 8, 12), skinPaint);

    // Head
    canvas.drawCircle(Offset(cx, h * 0.16), 17, skinPaint);

    // Top hair & bangs
    final topHair = Path()
      ..moveTo(cx - 18, h * 0.16)
      ..quadraticBezierTo(cx - 16, h * 0.04, cx, h * 0.05)
      ..quadraticBezierTo(cx + 16, h * 0.04, cx + 18, h * 0.16)
      ..quadraticBezierTo(cx + 8, h * 0.10, cx, h * 0.11)
      ..quadraticBezierTo(cx - 8, h * 0.10, cx - 18, h * 0.16)
      ..close();
    canvas.drawPath(topHair, hairPaint);

    // Hair flower
    canvas.drawCircle(Offset(cx + 14, h * 0.10), 4.5, goldPaint);

    // Eyes
    final eyePaint = Paint()..color = const Color(0xFF1E1B2E);
    canvas.drawCircle(Offset(cx - 6, h * 0.155), 2.1, eyePaint);
    canvas.drawCircle(Offset(cx + 6, h * 0.155), 2.1, eyePaint);

    // Bindi
    canvas.drawCircle(Offset(cx, h * 0.13), 1.5, Paint()..color = const Color(0xFFD81B60));

    // Smile
    final smile = Path()
      ..moveTo(cx - 5, h * 0.195)
      ..quadraticBezierTo(cx, h * 0.225, cx + 5, h * 0.195);
    canvas.drawPath(
      smile,
      Paint()
        ..color = const Color(0xFF880E4F)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
