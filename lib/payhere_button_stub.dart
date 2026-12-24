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
  static const _payUrl = 'https://sandbox.payhere.lk/pay/o31e33951';
  static const _payChannel = MethodChannel('echo_lanka/payhere');
  bool _opening = false;

  @override
  void initState() {
    super.initState();
    if (defaultTargetPlatform == TargetPlatform.android) {
      _payChannel.setMethodCallHandler((call) async {
        if (call.method == 'onPaymentCompleted' && mounted) {
          setState(() => _opening = false);
          widget.onPaymentCompleted();
        }
      });
    }
  }

  Future<void> _openAndroidPayHere() async {
    setState(() => _opening = true);
    try {
      await _payChannel.invokeMethod('openCheckout', {'url': _payUrl});
    } catch (_) {
    } finally {
      if (mounted) setState(() => _opening = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton.icon(
        onPressed: _opening ? null : _openAndroidPayHere,
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFF0066CC),
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 18),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
        icon: _opening
            ? const SizedBox(
                width: 18,
                height: 18,
                child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
              )
            : const Icon(Icons.credit_card, size: 20),
        label: const Text(
          'Pay Rs. 400.00 via PayHere',
          style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
        ),
      ),
    );
  }
}
