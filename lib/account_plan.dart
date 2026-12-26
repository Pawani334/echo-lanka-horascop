import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'i18n.dart';
import 'payhere_button.dart';
import 'platform_helper.dart';

class AccountPlanState {
  final String type; // 'individual' | 'business'
  final int chartCount;
  final int extraCharts;
  final DateTime? businessPaidAt;

  const AccountPlanState({
    required this.type,
    required this.chartCount,
    this.extraCharts = 0,
    this.businessPaidAt,
  });

  bool get isBusiness => type == 'business';

  bool get isBusinessExpired {
    if (!isBusiness) return false;
    if (businessPaidAt == null) return true;
    return DateTime.now().difference(businessPaidAt!).inDays >= 30;
  }

  int get daysRemaining {
    if (!isBusiness || businessPaidAt == null) return 0;
    final rem = 30 - DateTime.now().difference(businessPaidAt!).inDays;
    return rem < 0 ? 0 : rem;
  }

  int get maxIndividualCharts => 3 + extraCharts;

  bool get isIndividualLimitReached => !isBusiness && chartCount >= maxIndividualCharts;
}

class AccountPlanService {
  static const businessPayUrl = 'https://sandbox.payhere.lk/pay/o46e409c7';

  static String _typeKey(String uid) => 'echo_lanka_acct_type_$uid';
  static String _countKey(String uid) => 'echo_lanka_chart_cnt_$uid';
  static String _extraKey(String uid) => 'echo_lanka_extra_charts_$uid';
  static String _paidAtKey(String uid) => 'echo_lanka_biz_paid_at_$uid';

  static Future<AccountPlanState> load(String uid) async {
    var type = PlatformHelper.getLocalStorage(_typeKey(uid)) ??
        PlatformHelper.getLocalStorage('echo_lanka_pending_account_type') ??
        'individual';
    var count = int.tryParse(PlatformHelper.getLocalStorage(_countKey(uid)) ?? '0') ?? 0;
    var extra = int.tryParse(PlatformHelper.getLocalStorage(_extraKey(uid)) ?? '0') ?? 0;
    var paidStr = PlatformHelper.getLocalStorage(_paidAtKey(uid));
    DateTime? paidAt = paidStr != null ? DateTime.tryParse(paidStr) : null;

    if (uid != 'guest') {
      try {
        final doc = await FirebaseFirestore.instance.collection('users').doc(uid).get();
        if (doc.exists) {
          final data = doc.data()!;
          if (data['accountType'] is String) {
            type = data['accountType'] as String;
            PlatformHelper.setLocalStorage(_typeKey(uid), type);
          }
          if (data['chartCount'] is int && (data['chartCount'] as int) > count) {
            count = data['chartCount'] as int;
            PlatformHelper.setLocalStorage(_countKey(uid), '$count');
          }
          if (data['extraCharts'] is int && (data['extraCharts'] as int) > extra) {
            extra = data['extraCharts'] as int;
            PlatformHelper.setLocalStorage(_extraKey(uid), '$extra');
          }
          final ts = data['businessPaidAt'];
          if (ts is Timestamp) {
            paidAt = ts.toDate();
            PlatformHelper.setLocalStorage(_paidAtKey(uid), paidAt.toIso8601String());
          }
        }
      } catch (_) {}
    }

    return AccountPlanState(type: type, chartCount: count, extraCharts: extra, businessPaidAt: paidAt);
  }

  static Future<int> grantExtraChart(String uid, int currentExtra) async {
    final next = currentExtra + 1;
    PlatformHelper.setLocalStorage(_extraKey(uid), '$next');
    if (uid != 'guest') {
      try {
        await FirebaseFirestore.instance.collection('users').doc(uid).set(
          {'extraCharts': next},
          SetOptions(merge: true),
        );
      } catch (_) {}
    }
    return next;
  }

  static Future<void> setAccountType(String uid, String type) async {
    PlatformHelper.setLocalStorage(_typeKey(uid), type);
    PlatformHelper.setLocalStorage('echo_lanka_pending_account_type', type);
    if (uid != 'guest') {
      try {
        await FirebaseFirestore.instance.collection('users').doc(uid).set(
          {'accountType': type},
          SetOptions(merge: true),
        );
      } catch (_) {}
    }
  }

  static Future<int> incrementChartCount(String uid, int current) async {
    final next = current + 1;
    PlatformHelper.setLocalStorage(_countKey(uid), '$next');
    if (uid != 'guest') {
      try {
        await FirebaseFirestore.instance.collection('users').doc(uid).set(
          {'chartCount': next},
          SetOptions(merge: true),
        );
      } catch (_) {}
    }
    return next;
  }

  static Future<DateTime> markBusinessPaid(String uid) async {
    final now = DateTime.now();
    PlatformHelper.setLocalStorage(_typeKey(uid), 'business');
    PlatformHelper.setLocalStorage(_paidAtKey(uid), now.toIso8601String());
    if (uid != 'guest') {
      try {
        await FirebaseFirestore.instance.collection('users').doc(uid).set(
          {
            'accountType': 'business',
            'businessPaidAt': Timestamp.fromDate(now),
          },
          SetOptions(merge: true),
        );
      } catch (_) {}
    }
    return now;
  }
}

class AccountTypeSelectorCard extends StatelessWidget {
  final AppLang lang;
  final String selectedType;
  final ValueChanged<String> onChanged;

  const AccountTypeSelectorCard({
    super.key,
    required this.lang,
    required this.selectedType,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final l = lang;
    Widget option(String value, String title, String sub) {
      final active = selectedType == value;
      return Expanded(
        child: InkWell(
          onTap: () => onChanged(value),
          borderRadius: BorderRadius.circular(12),
          child: Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: active ? const Color(0x2BF5C451) : const Color(0x0AFFFFFF),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: active ? const Color(0xFFF5C451) : const Color(0x26FFFFFF),
                width: active ? 1.5 : 1,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.bold,
                    color: active ? const Color(0xFFFDE68A) : const Color(0xFFE2E8F0),
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  sub,
                  style: const TextStyle(fontSize: 10.5, color: Color(0xFF94A3B8)),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l == AppLang.si
              ? 'ඔබේ ගිණුම් වර්ගය තෝරන්න:'
              : l == AppLang.ta
                  ? 'உங்கள் கணக்கு வகையைத் தேர்ந்தெடுக்கவும்:'
                  : 'Select Your Account Type:',
          style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Color(0xFFFDE68A)),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            option(
              'individual',
              l == AppLang.si ? '👤 තනි ගිණුම' : '👤 Individual',
              l == AppLang.si ? 'උපරිම කේන්දර 3 (නොමිලේ)' : 'Max 3 Charts (Free)',
            ),
            const SizedBox(width: 8),
            option(
              'business',
              l == AppLang.si ? '🏢 ව්‍යාපාරික ගිණුම' : '🏢 Business',
              l == AppLang.si ? 'Unlimited · රු. 2,500/මස' : 'Unlimited · Rs. 2,500/mo',
            ),
          ],
        ),
      ],
    );
  }
}

Future<void> showBusinessPaymentDialog({
  required BuildContext context,
  required AppLang lang,
  required String userId,
  required bool isExpiredRenewal,
  required ValueChanged<DateTime> onActivated,
}) async {
  await showDialog(
    context: context,
    barrierDismissible: true,
    builder: (ctx) => AlertDialog(
      backgroundColor: const Color(0xFF101730),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(
          color: isExpiredRenewal ? const Color(0xFFFB7185) : const Color(0x88F5C451),
          width: 1.5,
        ),
      ),
      title: Text(
        isExpiredRenewal
            ? (lang == AppLang.si
                ? '⚠️ පැකේජයේ කාලසීමාව අවසන්!'
                : '⚠️ Business Package Expired!')
            : (lang == AppLang.si
                ? '🏢 ව්‍යාපාරික ගිණුම සක්‍රීය කරන්න'
                : '🏢 Activate Business Account'),
        style: TextStyle(
          color: isExpiredRenewal ? const Color(0xFFFECDD3) : const Color(0xFFFDE68A),
          fontSize: 16,
          fontWeight: FontWeight.bold,
        ),
      ),
      content: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 420),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              isExpiredRenewal
                  ? (lang == AppLang.si
                      ? 'ඔබගේ දින 30 ව්‍යාපාරික පැකේජයේ කාලසීමාව අවසන් වී ඇති බැවින් ගිණුම Lock කර ඇත. Unlimited කේන්දර සෑදීමට නැවත රු. 2,500.00 ගෙවා සක්‍රීය කරගන්න.'
                      : 'Your 30-day Business package has expired and your account is locked. Pay Rs. 2,500.00 to reactivate unlimited horoscopes.')
                  : (lang == AppLang.si
                      ? 'ව්‍යාපාරික ගිණුම මගින් Unlimited කේන්දර සෑදීමට මසකට රු. 2,500.00 ක් ගෙවිය යුතුය. ගෙවීම අවසන් වූ පසු ගිණුම ස්වයංක්‍රීයව දින 30ක් සඳහා සක්‍රීය වේ.'
                      : 'Business accounts require Rs. 2,500.00/month for unlimited horoscopes. Your account activates automatically for 30 days upon payment.'),
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 13.2, height: 1.5, color: Color(0xFFE2E8F0)),
            ),
            const SizedBox(height: 16),
            PayHereButtonWidget(
              payUrl: AccountPlanService.businessPayUrl,
              buttonLabel: lang == AppLang.si
                  ? 'Pay Rs. 2,500.00 via PayHere'
                  : 'Pay Rs. 2,500.00 / Month via PayHere',
              onPaymentCompleted: () async {
                final paidAt = await AccountPlanService.markBusinessPaid(userId);
                if (ctx.mounted) Navigator.of(ctx).pop();
                onActivated(paidAt);
              },
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(ctx).pop(),
          child: Text(lang == AppLang.si ? 'පසුව' : 'Later',
              style: const TextStyle(color: Color(0xFF94A3B8))),
        ),
      ],
    ),
  );
}

Future<void> showShareToUnlockChartDialog({
  required BuildContext context,
  required AppLang lang,
  required String userId,
  required int currentExtraCharts,
  required ValueChanged<int> onUnlockedOneChart,
}) async {
  await showDialog(
    context: context,
    barrierDismissible: false,
    builder: (ctx) => _ShareUnlockChartDialog(
      lang: lang,
      userId: userId,
      currentExtraCharts: currentExtraCharts,
      onUnlockedOneChart: onUnlockedOneChart,
    ),
  );
}

class _ShareUnlockChartDialog extends StatefulWidget {
  final AppLang lang;
  final String userId;
  final int currentExtraCharts;
  final ValueChanged<int> onUnlockedOneChart;

  const _ShareUnlockChartDialog({
    required this.lang,
    required this.userId,
    required this.currentExtraCharts,
    required this.onUnlockedOneChart,
  });

  @override
  State<_ShareUnlockChartDialog> createState() => _ShareUnlockChartDialogState();
}

class _ShareUnlockChartDialogState extends State<_ShareUnlockChartDialog> with WidgetsBindingObserver {
  int _wa = 0;
  int _fb = 0;
  String? _pendingPlatform;
  DateTime? _leftAt;
  String? _statusMsg;
  bool _statusIsError = false;

  String get _waKey => 'echo_lanka_free_wa_${widget.userId}';
  String get _fbKey => 'echo_lanka_free_fb_${widget.userId}';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _wa = int.tryParse(PlatformHelper.getLocalStorage(_waKey) ?? '0') ?? 0;
    _fb = int.tryParse(PlatformHelper.getLocalStorage(_fbKey) ?? '0') ?? 0;
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed && _pendingPlatform != null && _leftAt != null) {
      _verifyReturn();
    }
  }

  Future<void> _verifyReturn() async {
    final plat = _pendingPlatform;
    final left = _leftAt;
    _pendingPlatform = null;
    _leftAt = null;
    if (plat == null || left == null || !mounted) return;

    final elapsedSec = DateTime.now().difference(left).inSeconds;
    if (elapsedSec < 4) {
      setState(() {
        _statusIsError = true;
        _statusMsg = widget.lang == AppLang.si
            ? '❌ Share කිරීම සම්පූර්ණ වී නැත! කරුණාකර WhatsApp/Facebook Group එකට සැබවින්ම Share කර ආපසු එන්න.'
            : '❌ Share was not completed! Please actually share to a group before returning.';
      });
      return;
    }

    setState(() {
      _statusIsError = false;
      if (plat == 'wa' && _wa < 5) {
        _wa++;
        PlatformHelper.setLocalStorage(_waKey, '$_wa');
      } else if (plat == 'fb' && _fb < 2) {
        _fb++;
        PlatformHelper.setLocalStorage(_fbKey, '$_fb');
      }
      _statusMsg = widget.lang == AppLang.si
          ? '✅ Share තහවුරු විය! (${_wa + _fb}/7)'
          : '✅ Share verified! (${_wa + _fb}/7)';
    });

    if (_wa >= 5 && _fb >= 2) {
      PlatformHelper.setLocalStorage(_waKey, '0');
      PlatformHelper.setLocalStorage(_fbKey, '0');
      final nextExtra = await AccountPlanService.grantExtraChart(widget.userId, widget.currentExtraCharts);
      if (mounted) {
        Navigator.of(context).pop();
        widget.onUnlockedOneChart(nextExtra);
      }
    }
  }

  void _startShare(String platform, String url) {
    setState(() {
      _pendingPlatform = platform;
      _leftAt = DateTime.now();
      _statusIsError = false;
      _statusMsg = widget.lang == AppLang.si
          ? '⏳ Group එකට Share කර ආපසු ඇප් එකට එන්න (තහවුරු වෙමින් පවතී)...'
          : '⏳ Complete sharing to the group and return to the app to verify...';
    });
    PlatformHelper.openUrl(url);
  }

  @override
  Widget build(BuildContext context) {
    final l = widget.lang;
    final appUrl = PlatformHelper.getCurrentUrl();
    final shareText = Uri.encodeComponent(
      'Echo Lanka Horoscope - NASA JPL Vedic Astrology, Porondam & Echo Lanka Litha! Try free: $appUrl',
    );
    final encodedUrl = Uri.encodeComponent(appUrl);
    final total = _wa + _fb;

    return AlertDialog(
      backgroundColor: const Color(0xFF101730),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: const BorderSide(color: Color(0xFFF5C451)),
      ),
      title: Text(
        l == AppLang.si
            ? '🎁 Share 7කින් තව කේන්දර 1ක් නොමිලේ ($total/7)'
            : '🎁 Share 7 Times for +1 Free Chart ($total/7)',
        style: const TextStyle(color: Color(0xFFFDE68A), fontSize: 15.5, fontWeight: FontWeight.bold),
      ),
      content: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 420),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              l == AppLang.si
                  ? 'තවත් එක් කේන්දරයක් නොමිලේ සෑදීමට WhatsApp Groups 5කට සහ Facebook Groups 2කට අනිවාර්යයෙන් Share කරන්න. සැබවින්ම Share කළ පසු පමණක් ගණනය වේ.'
                  : 'Share to 5 WhatsApp Groups and 2 Facebook Groups to unlock +1 free horoscope. Each share is verified when you return.',
              style: const TextStyle(fontSize: 12.5, height: 1.45, color: Color(0xFFCBD5E1)),
            ),
            const SizedBox(height: 14),
            ElevatedButton.icon(
              onPressed: _wa >= 5 ? null : () => _startShare('wa', 'https://api.whatsapp.com/send?text=$shareText'),
              style: ElevatedButton.styleFrom(
                backgroundColor: _wa >= 5 ? const Color(0xFF137333) : const Color(0xFF25D366),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 12),
              ),
              icon: const Icon(Icons.share, size: 18),
              label: Text(
                l == AppLang.si ? 'WhatsApp Groups ($_wa/5) ${_wa >= 5 ? "✔" : ""}' : 'WhatsApp Groups ($_wa/5)',
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
            const SizedBox(height: 10),
            ElevatedButton.icon(
              onPressed: _fb >= 2 ? null : () => _startShare('fb', 'https://www.facebook.com/sharer/sharer.php?u=$encodedUrl'),
              style: ElevatedButton.styleFrom(
                backgroundColor: _fb >= 2 ? const Color(0xFF137333) : const Color(0xFF1877F2),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 12),
              ),
              icon: const Icon(Icons.facebook, size: 18),
              label: Text(
                l == AppLang.si ? 'Facebook Groups ($_fb/2) ${_fb >= 2 ? "✔" : ""}' : 'Facebook Groups ($_fb/2)',
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
            if (_pendingPlatform != null) ...[
              const SizedBox(height: 10),
              OutlinedButton(
                onPressed: _verifyReturn,
                style: OutlinedButton.styleFrom(
                  foregroundColor: const Color(0xFFFDE68A),
                  side: const BorderSide(color: Color(0xFFF5C451)),
                ),
                child: Text(l == AppLang.si ? '✔ Share කළා — තහවුරු කරන්න' : '✔ I Shared — Verify Now'),
              ),
            ],
            if (_statusMsg != null) ...[
              const SizedBox(height: 10),
              Text(
                _statusMsg!,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 12,
                  color: _statusIsError ? const Color(0xFFFECDD3) : const Color(0xFF6EE7B7),
                ),
              ),
            ],
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(I18n.t(l, 'closeBtn'), style: const TextStyle(color: Color(0xFF94A3B8))),
        ),
      ],
    );
  }
}
