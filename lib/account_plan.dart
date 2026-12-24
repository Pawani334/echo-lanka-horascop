import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'i18n.dart';
import 'payhere_button.dart';
import 'platform_helper.dart';

class AccountPlanState {
  final String type; // 'individual' | 'business'
  final int chartCount;
  final DateTime? businessPaidAt;

  const AccountPlanState({
    required this.type,
    required this.chartCount,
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

  bool get isIndividualLimitReached => !isBusiness && chartCount >= 3;
}

class AccountPlanService {
  static const businessPayUrl = 'https://sandbox.payhere.lk/pay/o46e409c7';

  static String _typeKey(String uid) => 'echo_lanka_acct_type_$uid';
  static String _countKey(String uid) => 'echo_lanka_chart_cnt_$uid';
  static String _paidAtKey(String uid) => 'echo_lanka_biz_paid_at_$uid';

  static Future<AccountPlanState> load(String uid) async {
    var type = PlatformHelper.getLocalStorage(_typeKey(uid)) ??
        PlatformHelper.getLocalStorage('echo_lanka_pending_account_type') ??
        'individual';
    var count = int.tryParse(PlatformHelper.getLocalStorage(_countKey(uid)) ?? '0') ?? 0;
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
          final ts = data['businessPaidAt'];
          if (ts is Timestamp) {
            paidAt = ts.toDate();
            PlatformHelper.setLocalStorage(_paidAtKey(uid), paidAt.toIso8601String());
          }
        }
      } catch (_) {}
    }

    return AccountPlanState(type: type, chartCount: count, businessPaidAt: paidAt);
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
