import 'dart:async';
import 'dart:js_interop';
import 'package:flutter/material.dart';
import 'package:web/web.dart' as web;

class PayHereButtonWidget extends StatefulWidget {
  final VoidCallback onPaymentCompleted;
  final String payUrl;
  final String buttonLabel;

  const PayHereButtonWidget({
    super.key,
    required this.onPaymentCompleted,
    this.payUrl = 'https://sandbox.payhere.lk/pay/o31e33951',
    this.buttonLabel = 'Pay Rs. 400.00 via PayHere',
  });

  @override
  State<PayHereButtonWidget> createState() => _PayHereButtonWidgetState();
}

class _PayHereButtonWidgetState extends State<PayHereButtonWidget> {
  StreamSubscription<web.MessageEvent>? _msgSub;
  bool _waitingReturn = false;

  @override
  void initState() {
    super.initState();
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
  }

  @override
  void dispose() {
    _msgSub?.cancel();
    super.dispose();
  }

  void _openPayHere() {
    setState(() => _waitingReturn = true);
    web.window.open(widget.payUrl, 'payhere_checkout', 'width=520,height=720');
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          width: double.infinity,
          child: ElevatedButton.icon(
            onPressed: _openPayHere,
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF0066CC),
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 18),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
            icon: const Icon(Icons.credit_card, size: 20),
            label: Text(
              widget.buttonLabel,
              style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
            ),
          ),
        ),
        if (_waitingReturn) ...[
          const SizedBox(height: 8),
          const Text(
            'Complete your card payment in the PayHere window. It will unlock automatically upon return.',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 11.5, color: Color(0xFFFDE68A)),
          ),
        ],
      ],
    );
  }
}
