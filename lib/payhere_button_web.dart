import 'dart:ui_web' as ui_web;
import 'package:flutter/material.dart';
import 'package:web/web.dart' as web;

class PayHereButtonWidget extends StatefulWidget {
  const PayHereButtonWidget({super.key});

  @override
  State<PayHereButtonWidget> createState() => _PayHereButtonWidgetState();
}

class _PayHereButtonWidgetState extends State<PayHereButtonWidget> {
  static int _counter = 0;
  late final String _viewType;

  @override
  void initState() {
    super.initState();
    _counter++;
    _viewType = 'echo-payhere-btn-$_counter';
    ui_web.platformViewRegistry.registerViewFactory(_viewType, (int viewId) {
      final iframe = web.HTMLIFrameElement()
        ..style.width = '260px'
        ..style.height = '76px'
        ..style.border = 'none'
        ..style.overflow = 'hidden'
        ..style.background = 'transparent'
        ..setAttribute('scrolling', 'no')
        ..setAttribute('srcdoc', '''
<!DOCTYPE html>
<html>
<head><meta charset="utf-8"></head>
<body style="margin:0;padding:8px 0;background:transparent;display:flex;justify-content:center;align-items:center;">
  <div id="payhere-form" data-pay-id="o31e33951" data-type="SANDBOX"></div>
  <script src="https://sandbox.payhere.lk/payhere.pay.button.js" id="payhere-button"></script>
</body>
</html>
''');
      return iframe;
    });
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 260,
      height: 76,
      child: HtmlElementView(viewType: _viewType),
    );
  }
}
