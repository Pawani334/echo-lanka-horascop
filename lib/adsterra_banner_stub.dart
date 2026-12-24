import 'package:flutter/foundation.dart' show defaultTargetPlatform, TargetPlatform;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class AdsterraBanner extends StatelessWidget {
  const AdsterraBanner({super.key});

  @override
  Widget build(BuildContext context) {
    if (defaultTargetPlatform == TargetPlatform.android) {
      return const Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            width: 320,
            height: 54,
            child: AndroidView(
              viewType: 'echo_lanka/admob_banner',
              creationParamsCodec: StandardMessageCodec(),
            ),
          ),
          SizedBox(height: 10),
          SizedBox(
            width: 160,
            height: 300,
            child: AndroidView(
              viewType: 'echo_lanka/adsterra_banner',
              creationParamsCodec: StandardMessageCodec(),
            ),
          ),
        ],
      );
    }
    return const SizedBox(width: 160, height: 300);
  }
}
