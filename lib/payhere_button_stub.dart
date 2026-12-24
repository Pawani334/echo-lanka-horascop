import 'package:flutter/foundation.dart' show defaultTargetPlatform, TargetPlatform;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class PayHereButtonWidget extends StatefulWidget {
  final VoidCallback onPaymentCompleted;
  const PayHereButtonWidget({super.key, required this.onPaymentCompleted});

  @override
  State<PayHereButtonWidget> createState() => _PayHereButtonWidgetState();
}

class _PayHereButtonWidgetState extends State<PayHereButtonWidget> {
  static const _payChannel = MethodChannel('echo_lanka/payhere');

  @override
  void initState() {
    super.initState();
    if (defaultTargetPlatform == TargetPlatform.android) {
      _payChannel.setMethodCallHandler((call) async {
        if (call.method == 'onPaymentCompleted' && mounted) {
          widget.onPaymentCompleted();
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (defaultTargetPlatform == TargetPlatform.android) {
      return const SizedBox(
        width: 280,
        height: 82,
        child: AndroidView(
          viewType: 'echo_lanka/payhere_button',
          creationParamsCodec: StandardMessageCodec(),
        ),
      );
    }
    return const SizedBox.shrink();
  }
}
