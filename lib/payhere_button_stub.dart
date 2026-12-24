import 'package:flutter/foundation.dart' show defaultTargetPlatform, TargetPlatform;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class PayHereButtonWidget extends StatelessWidget {
  const PayHereButtonWidget({super.key});

  @override
  Widget build(BuildContext context) {
    if (defaultTargetPlatform == TargetPlatform.android) {
      return const SizedBox(
        width: 260,
        height: 76,
        child: AndroidView(
          viewType: 'echo_lanka/payhere_button',
          creationParamsCodec: StandardMessageCodec(),
        ),
      );
    }
    return const SizedBox.shrink();
  }
}
