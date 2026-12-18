import 'dart:ui_web' as ui_web;
import 'package:flutter/material.dart';
import 'package:web/web.dart' as web;

class AdVideoPlayer extends StatefulWidget {
  final String videoSrc;
  const AdVideoPlayer({super.key, required this.videoSrc});

  @override
  State<AdVideoPlayer> createState() => _AdVideoPlayerState();
}

class _AdVideoPlayerState extends State<AdVideoPlayer> {
  static int _counter = 0;
  late final String _viewType;

  @override
  void initState() {
    super.initState();
    _counter++;
    _viewType = 'echo-ad-video-$_counter';
    final src = widget.videoSrc;
    ui_web.platformViewRegistry.registerViewFactory(_viewType, (int viewId) {
      final video = web.HTMLVideoElement()
        ..src = src
        ..autoplay = true
        ..muted = true
        ..loop = true
        ..controls = true
        ..setAttribute('playsinline', 'true')
        ..style.width = '100%'
        ..style.height = '100%'
        ..style.objectFit = 'cover'
        ..style.borderRadius = '10px';
      return video;
    });
  }

  @override
  Widget build(BuildContext context) {
    return HtmlElementView(viewType: _viewType);
  }
}
