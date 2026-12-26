import 'package:flutter/material.dart';

class GirlAssistantOverlay extends StatefulWidget {
  final String message;
  final VoidCallback onClose;

  const GirlAssistantOverlay({
    super.key,
    required this.message,
    required this.onClose,
  });

  @override
  State<GirlAssistantOverlay> createState() => _GirlAssistantOverlayState();
}

class _GirlAssistantOverlayState extends State<GirlAssistantOverlay>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  late final Animation<double> _floatY;
  late final Animation<double> _scale;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1600),
    )..repeat(reverse: true);
    _floatY = Tween<double>(begin: 0.0, end: -6.0).animate(
      CurvedAnimation(parent: _ctrl, curve: Curves.easeInOut),
    );
    _scale = Tween<double>(begin: 0.985, end: 1.02).animate(
      CurvedAnimation(parent: _ctrl, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final screenW = MediaQuery.of(context).size.width;
    final bubbleMaxW = (screenW - 150).clamp(180.0, 290.0);

    return Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        // Live animated transparent 3D Girl image (no box around her)
        AnimatedBuilder(
          animation: _ctrl,
          builder: (context, child) => Transform.translate(
            offset: Offset(0, _floatY.value),
            child: Transform.scale(
              scale: _scale.value,
              alignment: Alignment.bottomCenter,
              child: child,
            ),
          ),
          child: Image.asset(
            'assets/girl_assistant.png',
            width: 112,
            height: 195,
            fit: BoxFit.contain,
          ),
        ),
        const SizedBox(width: 4),
        // Speech bubble
        Container(
          constraints: BoxConstraints(maxWidth: bubbleMaxW),
          margin: const EdgeInsets.only(bottom: 72),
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
                  widget.message,
                  style: const TextStyle(fontSize: 12.5, height: 1.45, color: Color(0xFFF8FAFC)),
                ),
              ),
              const SizedBox(width: 6),
              InkWell(
                onTap: widget.onClose,
                child: const Icon(Icons.close, size: 17, color: Color(0xFFF5C451)),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
