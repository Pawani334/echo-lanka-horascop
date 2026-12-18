import 'package:flutter/material.dart';

class AdVideoPlayer extends StatelessWidget {
  final String videoSrc;
  const AdVideoPlayer({super.key, required this.videoSrc});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: const Color(0xFF090D1E),
      child: const Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.play_circle_fill, color: Color(0xFFF5C451), size: 42),
            SizedBox(height: 6),
            Text('Sponsored Video Ad', style: TextStyle(color: Color(0xFFFDE68A), fontSize: 12)),
          ],
        ),
      ),
    );
  }
}
