import 'dart:async';
import 'dart:js_interop';
import 'dart:ui_web' as ui_web;
import 'package:flutter/material.dart';
import 'package:web/web.dart' as web;

class PayHereButtonWidget extends StatefulWidget {
  final VoidCallback onPaymentCompleted;
  const PayHereButtonWidget({super.key, required this.onPaymentCompleted});

  @override
  State<PayHereButtonWidget> createState() => _PayHereButtonWidgetState();
}

class _PayHereButtonWidgetState extends State<PayHereButtonWidget> {
  static int _counter = 0;
  late final String _viewType;
  StreamSubscription<web.MessageEvent>? _msgSub;

  @override
  void initState() {
    super.initState();
    _counter++;
    _viewType = 'echo-payhere-btn-$_counter';

    // Check if returning from PayHere redirect URL
    final params = Uri.base.queryParameters;
    if (params.containsKey('order_id') ||
        params['payhere'] == 'success' ||
        params['status_code'] == '2') {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) widget.onPaymentCompleted();
      });
    }

    _msgSub = web.window.onMessage.listen((web.MessageEvent event) {
      final raw = event.data;
      if (raw != null && raw.isA<JSString>()) {
        final msg = (raw as JSString).toDart;
        if (msg == 'echo_payhere_completed' && mounted) {
          widget.onPaymentCompleted();
        }
      }
    });

    ui_web.platformViewRegistry.registerViewFactory(_viewType, (int viewId) {
      final iframe = web.HTMLIFrameElement()
        ..style.width = '280px'
        ..style.height = '82px'
        ..style.border = 'none'
        ..style.overflow = 'hidden'
        ..style.background = 'transparent'
        ..setAttribute('scrolling', 'no')
        ..setAttribute('allow', 'payment *')
        ..setAttribute('srcdoc', '''
<!DOCTYPE html>
<html>
<head><meta charset="utf-8"></head>
<body style="margin:0;padding:8px 0;background:transparent;display:flex;justify-content:center;align-items:center;">
  <div id="payhere-form" data-pay-id="o31e33951" data-type="SANDBOX"></div>
  <script src="https://sandbox.payhere.lk/payhere.pay.button.js" id="payhere-button"></script>
  <script>
    (function checkPayHere() {
      if (window.payhere) {
        var prevCompleted = window.payhere.onCompleted;
        window.payhere.onCompleted = function(orderId) {
          if (typeof prevCompleted === 'function') prevCompleted(orderId);
          window.parent.postMessage('echo_payhere_completed', '*');
        };
      } else {
        setTimeout(checkPayHere, 400);
      }
    })();
  </script>
</body>
</html>
''');
      return iframe;
    });
  }

  @override
  void dispose() {
    _msgSub?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 280,
      height: 82,
      child: HtmlElementView(viewType: _viewType),
    );
  }
}
