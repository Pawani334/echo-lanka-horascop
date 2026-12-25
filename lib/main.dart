import 'dart:async';
import 'dart:convert';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:http/http.dart' as http;

import 'account_plan.dart';
import 'ad_video_widget.dart';
import 'adsterra_banner.dart';
import 'astrology_engine.dart';
import 'community_chat.dart';
import 'extra_views.dart';
import 'firebase_options.dart';
import 'i18n.dart';
import 'kendara_chart.dart';
import 'place_search.dart';
import 'platform_helper.dart';
import 'pro_scan_and_legal.dart';
import 'raja_yoga_section.dart';
import 'sri_lanka_extras.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  runApp(const EchoLankaHorascopApp());
}

class EchoLankaHorascopApp extends StatefulWidget {
  const EchoLankaHorascopApp({super.key});

  @override
  State<EchoLankaHorascopApp> createState() => _EchoLankaHorascopAppState();
}

class _EchoLankaHorascopAppState extends State<EchoLankaHorascopApp> {
  AppLang _lang = AppLang.si;
  bool _guestMode = false;
  String _detectedCountry = 'Sri Lanka (LK)';

  @override
  void initState() {
    super.initState();
    _detectCountry();
  }

  Future<void> _detectCountry() async {
    try {
      final resp = await http.get(Uri.parse('https://ipapi.co/json/')).timeout(const Duration(seconds: 4));
      if (resp.statusCode == 200) {
        final d = jsonDecode(resp.body) as Map<String, dynamic>;
        final name = (d['country_name'] as String?) ?? '';
        final code = (d['country_code'] as String?) ?? '';
        if (name.isNotEmpty && mounted) {
          setState(() => _detectedCountry = code.isNotEmpty ? '$name ($code)' : name);
          return;
        }
      }
    } catch (_) {}
    try {
      final resp = await http.get(Uri.parse('https://ipwho.is/')).timeout(const Duration(seconds: 4));
      if (resp.statusCode == 200) {
        final d = jsonDecode(resp.body) as Map<String, dynamic>;
        final name = (d['country'] as String?) ?? '';
        final code = (d['country_code'] as String?) ?? '';
        if (name.isNotEmpty && mounted) {
          setState(() => _detectedCountry = code.isNotEmpty ? '$name ($code)' : name);
        }
      }
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Echo Lanka Horoscope',
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark().copyWith(
        scaffoldBackgroundColor: const Color(0xFF070B19),
        colorScheme: const ColorScheme.dark(
          primary: Color(0xFFF5C451),
          secondary: Color(0xFF38BDF8),
          surface: Color(0xFF101730),
        ),
      ),
      home: StreamBuilder<User?>(
        stream: FirebaseAuth.instance.authStateChanges(),
        builder: (context, snapshot) {
          final user = snapshot.data;
          if (user == null && !_guestMode) {
            return LoginGateScreen(
              lang: _lang,
              detectedCountry: _detectedCountry,
              onLangChange: (l) => setState(() => _lang = l),
              onGuestContinue: () => setState(() => _guestMode = true),
            );
          }
          return HoroscopeHomeScreen(
            lang: _lang,
            user: user,
            detectedCountry: _detectedCountry,
            onLangChange: (l) => setState(() => _lang = l),
            onSignOut: () async {
              if (!kIsWeb) {
                try {
                  await GoogleSignIn.instance.signOut();
                } catch (_) {}
              }
              await FirebaseAuth.instance.signOut();
              setState(() => _guestMode = false);
            },
          );
        },
      ),
    );
  }
}

class LoginGateScreen extends StatefulWidget {
  final AppLang lang;
  final String detectedCountry;
  final ValueChanged<AppLang> onLangChange;
  final VoidCallback onGuestContinue;

  const LoginGateScreen({
    super.key,
    required this.lang,
    required this.detectedCountry,
    required this.onLangChange,
    required this.onGuestContinue,
  });

  @override
  State<LoginGateScreen> createState() => _LoginGateScreenState();
}

class _LoginGateScreenState extends State<LoginGateScreen> {
  bool _signingIn = false;
  String? _error;
  late Timer _clockTimer;
  DateTime _now = DateTime.now();
  late DailyAstroSummary _daily;

  static const int _currentAppVersionCode = 7;
  String _selectedAccountType =
      PlatformHelper.getLocalStorage('echo_lanka_pending_account_type') ?? 'individual';

  @override
  void initState() {
    super.initState();
    _daily = AstrologyEngine.getDailyAstroSummary(_now);
    _clockTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) {
        setState(() {
          _now = DateTime.now();
          if (_now.second == 0) {
            _daily = AstrologyEngine.getDailyAstroSummary(_now);
          }
        });
      }
    });
    if (!kIsWeb) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _checkAppUpdate());
    }
  }

  Future<void> _checkAppUpdate() async {
    try {
      final uri = Uri.parse(
        'https://pawani334.github.io/echo-lanka-horascop/version.json?t=${DateTime.now().millisecondsSinceEpoch}',
      );
      final resp = await http.get(uri).timeout(const Duration(seconds: 6));
      if (resp.statusCode != 200 || !mounted) return;
      final data = jsonDecode(resp.body) as Map<String, dynamic>;
      final remoteCode = (data['versionCode'] as num?)?.toInt() ?? 0;
      if (remoteCode > _currentAppVersionCode && mounted) {
        final l = widget.lang;
        final apkUrl = (data['apkUrl'] as String?) ??
            'https://pawani334.github.io/echo-lanka-horascop/downloads/echo-lanka-horascop.apk';
        final notes = l == AppLang.si
            ? (data['notesSi'] as String? ?? '')
            : l == AppLang.ta
                ? (data['notesTa'] as String? ?? '')
                : (data['notesEn'] as String? ?? '');
        showDialog(
          context: context,
          builder: (ctx) => AlertDialog(
            backgroundColor: const Color(0xFF101730),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(18),
              side: const BorderSide(color: Color(0xFFF5C451)),
            ),
            title: Text(
              l == AppLang.si
                  ? '🚀 නව යාවත්කාලීනයක් (Update) ඇත!'
                  : l == AppLang.ta
                      ? '🚀 புதிய பதிப்பு தயார்!'
                      : '🚀 New App Update Available!',
              style: const TextStyle(color: Color(0xFFFDE68A), fontWeight: FontWeight.bold, fontSize: 16),
            ),
            content: Text(
              '$notes\n\nVersion: ${data['versionName'] ?? ''}',
              style: const TextStyle(fontSize: 13.5, height: 1.45),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(ctx).pop(),
                child: Text(I18n.t(l, 'closeBtn')),
              ),
              ElevatedButton.icon(
                onPressed: () {
                  Navigator.of(ctx).pop();
                  PlatformHelper.openUrl(apkUrl);
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF137333),
                  foregroundColor: Colors.white,
                ),
                icon: const Icon(Icons.download, size: 17),
                label: Text(
                  l == AppLang.si
                      ? 'නව අනුවාදය බාගන්න'
                      : l == AppLang.ta
                          ? 'புதுப்பிக்கவும்'
                          : 'Download Update',
                ),
              ),
            ],
          ),
        );
      }
    } catch (_) {}
  }

  @override
  void dispose() {
    _clockTimer.cancel();
    super.dispose();
  }

  Future<void> _handleGoogleSignIn() async {
    setState(() {
      _signingIn = true;
      _error = null;
    });
    try {
      if (kIsWeb) {
        await FirebaseAuth.instance.signInWithPopup(GoogleAuthProvider());
      } else {
        final webClientId = DefaultFirebaseOptions.googleWebClientId;
        if (webClientId.isEmpty) {
          throw Exception(
            'Android Google Login needs Web Client ID. Add GOOGLE_WEB_CLIENT_ID in Firebase/GitHub Secrets or lib/firebase_options.dart (Firebase Console -> Authentication -> Sign-in method -> Google -> Web SDK configuration -> Web client ID).',
          );
        }
        await GoogleSignIn.instance.initialize(serverClientId: webClientId);
        final account = await GoogleSignIn.instance.authenticate();
        final idToken = account.authentication.idToken;
        if (idToken == null || idToken.isEmpty) {
          throw Exception('Could not retrieve Google ID token. Check SHA-1 in Firebase Console.');
        }
        final credential = GoogleAuthProvider.credential(idToken: idToken);
        await FirebaseAuth.instance.signInWithCredential(credential);
      }
    } catch (e) {
      setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _signingIn = false);
    }
  }

  Future<void> _handleFacebookSignIn() async {
    setState(() {
      _signingIn = true;
      _error = null;
    });
    try {
      final fbProvider = FacebookAuthProvider();
      fbProvider.addScope('email');
      fbProvider.addScope('public_profile');
      if (kIsWeb) {
        await FirebaseAuth.instance.signInWithPopup(fbProvider);
      } else {
        await FirebaseAuth.instance.signInWithProvider(fbProvider);
      }
    } on FirebaseAuthException catch (e) {
      final l = widget.lang;
      String msg;
      if (e.code == 'operation-not-allowed') {
        msg = l == AppLang.si
            ? 'Facebook Login සක්‍රීය කර නැත. Firebase Console → Authentication → Sign-in method → Facebook වෙත ගොස් Facebook App ID & App Secret ඇතුළත් කර Enable කරන්න.'
            : 'Facebook Sign-In is not enabled in Firebase Console (Authentication → Sign-in method → Facebook).';
      } else if (e.code == 'popup-closed-by-user' || e.code == 'popup-blocked') {
        msg = l == AppLang.si
            ? 'Facebook Login කවුළුව වැසී ගියේය හෝ Block විය. Browser Popups අවසර දී නැවත උත්සාහ කරන්න (හෝ Google ගිණුමෙන් පිවිසෙන්න).'
            : 'Facebook login popup was closed or blocked. Please allow popups and try again, or sign in with Google.';
      } else if (e.code == 'account-exists-with-different-credential') {
        msg = l == AppLang.si
            ? 'මෙම Email ලිපිනය දැනටමත් Google ගිණුමකින් ලියාපදිංචි වී ඇත. කරුණාකර Google ගිණුමෙන් පිවිසෙන්න.'
            : 'An account already exists with the same email. Please sign in with Google.';
      } else {
        msg = '${e.code}: ${e.message ?? e.toString()}';
      }
      if (mounted) setState(() => _error = msg);
    } catch (e) {
      if (mounted) setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _signingIn = false);
    }
  }

  void _showDailyLagnaDialog(AppLang l) {
    final preds = AstrologyEngine.getDailyLagnaPredictions(_now);
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF101730),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: const BorderSide(color: Color(0x47F5C451)),
        ),
        title: Text(
          '🌟 ${I18n.t(l, 'dailyLagnaTitle')}',
          style: const TextStyle(color: Color(0xFFFDE68A), fontSize: 16.5, fontWeight: FontWeight.bold),
        ),
        content: SizedBox(
          width: 560,
          height: 480,
          child: ListView.builder(
            itemCount: preds.length,
            itemBuilder: (_, i) {
              final p = preds[i];
              final rashiName = I18n.rashis[p.rashiIdx][l.name] ?? '';
              final lblGen = l == AppLang.si ? '🌟 පොදු පලාපල' : l == AppLang.ta ? '🌟 பொது பலன்' : '🌟 General';
              final lblCar = l == AppLang.si ? '💼 රැකියාව සහ ධනය' : l == AppLang.ta ? '💼 தொழில் & நிதி' : '💼 Career & Finance';
              final lblLov = l == AppLang.si ? '❤️ ප්‍රේමය සහ පවුල' : l == AppLang.ta ? '❤️ குடும்பம் & அன்பு' : '❤️ Love & Family';
              final lblHea = l == AppLang.si ? '🩺 සෞඛ්‍යය' : l == AppLang.ta ? '🩺 ஆரோக்கியம்' : '🩺 Health';
              final lblTip = l == AppLang.si ? '🙏 විශේෂ උපදෙස' : l == AppLang.ta ? '🙏 பரிகாரம்' : '🙏 Daily Tip';
              final lblLuck = l == AppLang.si
                  ? '🎨 වර්ණය: ${p.luckyColor[l]} | 🔢 අංකය: ${p.luckyNumber} | ⏰ සුබ වේලාව: ${p.luckyTime}'
                  : l == AppLang.ta
                      ? '🎨 நிறம்: ${p.luckyColor[l]} | 🔢 எண்: ${p.luckyNumber} | ⏰ சுப நேரம்: ${p.luckyTime}'
                      : '🎨 Color: ${p.luckyColor[l]} | 🔢 Number: ${p.luckyNumber} | ⏰ Lucky Time: ${p.luckyTime}';

              return Container(
                margin: const EdgeInsets.only(bottom: 12),
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: const Color(0x0DFFFFFF),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: const Color(0x44F5C451)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(rashiName, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: Color(0xFFFDE68A))),
                        Row(
                          children: List.generate(
                            5,
                            (s) => Icon(
                              s < p.rating ? Icons.star : Icons.star_border,
                              size: 15,
                              color: const Color(0xFFF5C451),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const Divider(color: Color(0x1FFFFFFF), height: 14),
                    Text('$lblGen: ${p.summary[l] ?? ''}', style: const TextStyle(fontSize: 12.6, height: 1.45)),
                    const SizedBox(height: 5),
                    Text('$lblCar: ${p.careerFinance[l] ?? ''}', style: const TextStyle(fontSize: 12.6, height: 1.45)),
                    const SizedBox(height: 5),
                    Text('$lblLov: ${p.loveFamily[l] ?? ''}', style: const TextStyle(fontSize: 12.6, height: 1.45)),
                    const SizedBox(height: 5),
                    Text('$lblHea: ${p.health[l] ?? ''}', style: const TextStyle(fontSize: 12.6, height: 1.45)),
                    const SizedBox(height: 5),
                    Text('$lblTip: ${p.remedyTip[l] ?? ''}', style: const TextStyle(fontSize: 12.4, color: Color(0xFF6EE7B7), height: 1.45)),
                    const SizedBox(height: 7),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                      decoration: BoxDecoration(
                        color: const Color(0x22F5C451),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(lblLuck, style: const TextStyle(fontSize: 11.8, color: Color(0xFFFDE68A), fontWeight: FontWeight.w600)),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: Text(I18n.t(l, 'closeBtn')),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = widget.lang;
    final isWide = MediaQuery.of(context).size.width >= 880;

    final leftAuthPanel = Container(
      padding: const EdgeInsets.symmetric(horizontal: 26, vertical: 28),
      decoration: BoxDecoration(
        color: const Color(0xD1101730),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: const Color(0x47F5C451)),
        boxShadow: const [BoxShadow(color: Colors.black54, blurRadius: 30)],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: Image.asset('assets/logo.png', width: 96, height: 96, fit: BoxFit.cover),
          ),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            decoration: BoxDecoration(
              color: const Color(0x2238BDF8),
              borderRadius: BorderRadius.circular(999),
              border: Border.all(color: const Color(0x5538BDF8)),
            ),
            child: Text(
              '🌍 ${I18n.t(l, 'detectedCountry')}: ${widget.detectedCountry}',
              style: const TextStyle(fontSize: 11.5, color: Color(0xFF38BDF8), fontWeight: FontWeight.w600),
            ),
          ),
          const SizedBox(height: 14),
          Text(
            I18n.t(l, 'loginWelcomeTitle'),
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 23, fontWeight: FontWeight.bold, color: Color(0xFFFDE68A)),
          ),
          const SizedBox(height: 8),
          Text(
            I18n.t(l, 'loginWelcomeDesc'),
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 13.5, color: Color(0xFF94A3B8)),
          ),
          const SizedBox(height: 20),
          if (_error != null) ...[
            Container(
              padding: const EdgeInsets.all(10),
              margin: const EdgeInsets.only(bottom: 14),
              decoration: BoxDecoration(
                color: const Color(0x33FB7185),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: const Color(0x88FB7185)),
              ),
              child: Text(_error!, style: const TextStyle(fontSize: 12, color: Color(0xFFFECDD3))),
            ),
          ],
          AccountTypeSelectorCard(
            lang: l,
            selectedType: _selectedAccountType,
            onChanged: (val) {
              setState(() => _selectedAccountType = val);
              PlatformHelper.setLocalStorage('echo_lanka_pending_account_type', val);
            },
          ),
          const SizedBox(height: 14),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: _signingIn ? null : _handleGoogleSignIn,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.white,
                foregroundColor: const Color(0xFF1E293B),
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              ),
              icon: _signingIn
                  ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2))
                  : const Icon(Icons.login, color: Color(0xFF4285F4)),
              label: Text(I18n.t(l, 'signInGoogle'),
                  style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
            ),
          ),
          const SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: _signingIn ? null : _handleFacebookSignIn,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF1877F2),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              ),
              icon: _signingIn
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                    )
                  : const Icon(Icons.facebook, color: Colors.white),
              label: Text(I18n.t(l, 'signInFacebook'),
                  style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton(
              onPressed: widget.onGuestContinue,
              style: OutlinedButton.styleFrom(
                foregroundColor: const Color(0xFF94A3B8),
                side: const BorderSide(color: Color(0x26FFFFFF)),
                padding: const EdgeInsets.symmetric(vertical: 13),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              ),
              child: Text(I18n.t(l, 'continueGuest')),
            ),
          ),
          const SizedBox(height: 18),
          _RatingSummaryWidget(lang: l),
        ],
      ),
    );

    final rightAstroPanel = Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: const Color(0xD1101730),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: const Color(0x47F5C451)),
      ),
      child: Column(
        children: [
          _buildAstroClockCard(l),
          const SizedBox(height: 14),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: () => _showDailyLagnaDialog(l),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0x28F5C451),
                foregroundColor: const Color(0xFFFDE68A),
                side: const BorderSide(color: Color(0x88F5C451)),
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              ),
              icon: const Icon(Icons.auto_awesome, size: 18),
              label: Text(I18n.t(l, 'dailyLagnaBtn'),
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
            ),
          ),
          const SizedBox(height: 16),
          _LiveAppStatsRow(lang: l),
        ],
      ),
    );

    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: RadialGradient(
            center: Alignment(-0.5, -0.7),
            radius: 1.4,
            colors: [Color(0xFF172047), Color(0xFF070B19), Color(0xFF04060F)],
          ),
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1120),
                child: Column(
                  children: [
                    // Full-page top bar with Language Switcher & Android App Download
                    Wrap(
                      alignment: WrapAlignment.spaceBetween,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      spacing: 12,
                      runSpacing: 12,
                      children: [
                        _LangSwitcher(lang: l, onChanged: widget.onLangChange),
                        if (kIsWeb)
                          ElevatedButton.icon(
                            onPressed: () async {
                              try {
                                await FirebaseFirestore.instance.collection('stats').doc('app').set(
                                  {'androidDownloads': FieldValue.increment(1)},
                                  SetOptions(merge: true),
                                );
                              } catch (_) {}
                              PlatformHelper.openUrl('downloads/echo-lanka-horascop.apk');
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF137333),
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 11),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(999)),
                            ),
                            icon: const Icon(Icons.android, size: 18),
                            label: Text(
                              l == AppLang.si
                                  ? 'Android App බාගන්න'
                                  : l == AppLang.ta
                                      ? 'Android App பதிவிறக்க'
                                      : 'Download Android App',
                              style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.bold),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    if (isWide)
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(child: leftAuthPanel),
                          const SizedBox(width: 22),
                          Expanded(child: rightAstroPanel),
                        ],
                      )
                    else
                      Column(
                        children: [
                          leftAuthPanel,
                          const SizedBox(height: 18),
                          rightAstroPanel,
                        ],
                      ),
                    const SizedBox(height: 22),
                    _LegalLinksRow(lang: l),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildAstroClockCard(AppLang l) {
    final hh = _now.hour.toString().padLeft(2, '0');
    final mm = _now.minute.toString().padLeft(2, '0');
    final ss = _now.second.toString().padLeft(2, '0');
    final dateStr = '${_now.year}-${_now.month.toString().padLeft(2, '0')}-${_now.day.toString().padLeft(2, '0')}';
    final vara = I18n.varas[_daily.varaIdx][l.name] ?? '';
    final nak = I18n.nakshatras[_daily.nakIdx][l.name] ?? '';

    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0.0, end: 1.0),
      duration: const Duration(milliseconds: 900),
      builder: (context, val, child) => Opacity(opacity: val, child: child),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [Color(0x331E293B), Color(0x44312E81)],
          ),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: const Color(0x55F5C451)),
        ),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.schedule, size: 18, color: Color(0xFFF5C451)),
                const SizedBox(width: 6),
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 300),
                  child: Text(
                    '$hh:$mm:$ss',
                    key: ValueKey('$hh:$mm:$ss'),
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFFFDE68A),
                      letterSpacing: 1.5,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              '$dateStr · $vara',
              style: const TextStyle(fontSize: 12, color: Colors.white, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 3),
            Text(
              '${I18n.t(l, 'todayNakshatra')}: $nak · ${_daily.tithi}',
              style: const TextStyle(fontSize: 11.5, color: Color(0xFF94A3B8)),
            ),
            const Divider(color: Color(0x22FFFFFF), height: 14),
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('⚠ ${I18n.t(l, 'todayRahuKalaya')}',
                          style: const TextStyle(fontSize: 11, color: Color(0xFFFDA4AF), fontWeight: FontWeight.bold)),
                      Text(_daily.rahuKalaya, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
                    ],
                  ),
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('✨ ${I18n.t(l, 'todaySubhaHora')}',
                          style: const TextStyle(fontSize: 11, color: Color(0xFF6EE7B7), fontWeight: FontWeight.bold)),
                      Text(
                        _daily.subhaHoras.isNotEmpty ? _daily.subhaHoras.first : '07:00–08:00',
                        style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class HoroscopeHomeScreen extends StatefulWidget {
  final AppLang lang;
  final User? user;
  final String detectedCountry;
  final ValueChanged<AppLang> onLangChange;
  final VoidCallback onSignOut;

  const HoroscopeHomeScreen({
    super.key,
    required this.lang,
    required this.user,
    required this.detectedCountry,
    required this.onLangChange,
    required this.onSignOut,
  });

  @override
  State<HoroscopeHomeScreen> createState() => _HoroscopeHomeScreenState();
}

class _HoroscopeHomeScreenState extends State<HoroscopeHomeScreen> {
  final _nameCtrl = TextEditingController();
  final _dobCtrl = TextEditingController();
  final _tobCtrl = TextEditingController();
  final _placeCtrl = TextEditingController();
  final _latCtrl = TextEditingController();
  final _lonCtrl = TextEditingController();
  final _tzCtrl = TextEditingController(text: '5.5');

  HoroscopeResult? _chart;
  bool _loading = false;
  List<PlacePreset> _placeSuggestions = [];
  List<Map<String, dynamic>> _savedCharts = [];

  int _activeTab = 0; // 0 = Kendara, 1 = Porondam
  final _gNameCtrl = TextEditingController();
  final _gDobCtrl = TextEditingController();
  final _gTobCtrl = TextEditingController();
  final _gLatCtrl = TextEditingController();
  final _gLonCtrl = TextEditingController();

  final _bNameCtrl = TextEditingController();
  final _bDobCtrl = TextEditingController();
  final _bTobCtrl = TextEditingController();
  final _bLatCtrl = TextEditingController();
  final _bLonCtrl = TextEditingController();

  PorondamResult? _porondam;
  bool _porondamLoading = false;

  String _muhurthaEvent = 'house';
  final _mCustomEventCtrl = TextEditingController();
  final _mNameCtrl = TextEditingController();
  final _mDobCtrl = TextEditingController();
  final _mTobCtrl = TextEditingController();
  final _mPlaceCtrl = TextEditingController();
  final _mLatCtrl = TextEditingController(text: '6.9271');
  final _mLonCtrl = TextEditingController(text: '79.8612');
  final _mStartCtrl = TextEditingController(
    text: '${DateTime.now().year}-${DateTime.now().month.toString().padLeft(2, '0')}-${DateTime.now().day.toString().padLeft(2, '0')}',
  );
  List<MuhurthaWindow> _muhurthas = [];

  int _selectedStars = 5;
  final _ratingCommentCtrl = TextEditingController();
  bool _ratingSubmitted = false;

  int _waShares = 0;
  int _fbShares = 0;
  int _ttShares = 0;
  int _xShares = 0;
  int _igShares = 0;

  int get _totalShares => _waShares + _fbShares + _ttShares + _xShares + _igShares;
  bool get _pdfUnlocked => _waShares >= 4 && _fbShares >= 3 && _ttShares >= 3 && _totalShares >= 10;
  bool _remediesUnlocked = false;
  bool _rajaYogaUnlocked = false;
  double _selectedTz = 5.5;

  String get _storageKey => 'echo_lanka_saved_${widget.user?.uid ?? "guest"}';
  String get _lastInputKey => 'echo_lanka_last_${widget.user?.uid ?? "guest"}';
  String get _ratedKey => 'echo_lanka_rated_${widget.user?.uid ?? "guest"}';

  bool _showBottomAd = true;
  bool _showSideAd = true;
  int _bottomAdIdx = 1;
  int _sideAdIdx = 2;

  int _unreadChatCount = 0;
  StreamSubscription<QuerySnapshot<Map<String, dynamic>>>? _chatNotifSub;
  int _lastChatNotifMs = DateTime.now().millisecondsSinceEpoch;

  bool _hasAppUpdate = false;
  String _updateApkUrl = 'https://pawani334.github.io/echo-lanka-horascop/downloads/echo-lanka-horascop.apk';
  String _updateVersionName = '';
  String _updateNotes = '';
  String? _girlGuideMsg;

  AccountPlanState _plan = const AccountPlanState(type: 'individual', chartCount: 0);

  @override
  void initState() {
    super.initState();
    _loadShareCounts();
    _restoreLastInput();
    _loadSavedCharts();
    _registerUserOnline();
    _listenForChatNotifications();
    _loadAccountPlan();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && PlatformHelper.getLocalStorage(_ratedKey) != 'true') {
        _showMandatoryRatingPopup();
      }
      if (mounted) {
        if (!kIsWeb) {
          PlatformHelper.requestNotificationPermission();
        }
        _checkHomeAppUpdate();
      }
    });
  }

  Future<void> _loadAccountPlan() async {
    final uid = widget.user?.uid ?? 'guest';
    final loaded = await AccountPlanService.load(uid);
    if (!mounted) return;
    setState(() => _plan = loaded);
    if (loaded.isBusiness && loaded.isBusinessExpired) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        showBusinessPaymentDialog(
          context: context,
          lang: widget.lang,
          userId: uid,
          isExpiredRenewal: loaded.businessPaidAt != null,
          onActivated: (paidAt) {
            if (mounted) {
              setState(() {
                _plan = AccountPlanState(type: 'business', chartCount: _plan.chartCount, businessPaidAt: paidAt);
              });
            }
          },
        );
      });
    }
  }

  @override
  void dispose() {
    _chatNotifSub?.cancel();
    super.dispose();
  }

  Future<void> _checkHomeAppUpdate() async {
    try {
      final uri = Uri.parse(
        'https://pawani334.github.io/echo-lanka-horascop/version.json?t=${DateTime.now().millisecondsSinceEpoch}',
      );
      final resp = await http.get(
        uri,
        headers: {'Cache-Control': 'no-cache, no-store, must-revalidate', 'Pragma': 'no-cache'},
      ).timeout(const Duration(seconds: 12));
      if (resp.statusCode != 200 || !mounted) return;
      final data = jsonDecode(resp.body) as Map<String, dynamic>;
      final remoteCode = (data['versionCode'] as num?)?.toInt() ?? 0;
      if (remoteCode > _LoginGateScreenState._currentAppVersionCode && mounted) {
        final l = widget.lang;
        final apkUrl = (data['apkUrl'] as String?) ??
            'https://pawani334.github.io/echo-lanka-horascop/downloads/echo-lanka-horascop.apk';
        final notes = l == AppLang.si
            ? (data['notesSi'] as String? ?? '')
            : l == AppLang.ta
                ? (data['notesTa'] as String? ?? '')
                : (data['notesEn'] as String? ?? '');
        setState(() {
          _hasAppUpdate = true;
          _updateApkUrl = apkUrl;
          _updateVersionName = (data['versionName'] as String?) ?? '';
          _updateNotes = notes;
        });
        if (!kIsWeb) {
          _showUpdateAlertDialog(l);
        }
      }
    } catch (_) {}
  }

  void _showUpdateAlertDialog(AppLang l) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF101730),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: const BorderSide(color: Color(0xFFF5C451)),
        ),
        title: Text(
          l == AppLang.si
              ? '🚀 නව යාවත්කාලීනයක් (Update) ඇත!'
              : l == AppLang.ta
                  ? '🚀 புதிய பதிப்பு தயார்!'
                  : '🚀 New App Update Available!',
          style: const TextStyle(color: Color(0xFFFDE68A), fontWeight: FontWeight.bold, fontSize: 16),
        ),
        content: Text(
          _hasAppUpdate
              ? '$_updateNotes\n\nVersion: $_updateVersionName'
              : (l == AppLang.si ? 'ඔබ දැනටමත් නවතම අනුවාදය භාවිත කරයි!' : 'You are on the latest version!'),
          style: const TextStyle(fontSize: 13.5),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.of(ctx).pop(), child: Text(I18n.t(l, 'closeBtn'))),
          if (_hasAppUpdate)
            ElevatedButton.icon(
              onPressed: () {
                Navigator.of(ctx).pop();
                PlatformHelper.openUrl(_updateApkUrl);
              },
              style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF137333), foregroundColor: Colors.white),
              icon: const Icon(Icons.download, size: 17),
              label: Text(l == AppLang.si ? 'නව අනුවාදය බාගන්න' : 'Download Update'),
            ),
        ],
      ),
    );
  }

  void _listenForChatNotifications() {
    _chatNotifSub = FirebaseFirestore.instance
        .collection('public_chat')
        .orderBy('createdAt', descending: true)
        .limit(1)
        .snapshots()
        .listen((snap) {
      if (snap.docs.isEmpty || !mounted) return;
      final d = snap.docs.first.data();
      final ts = (d['createdAt'] as num?)?.toInt() ?? 0;
      final uid = d['uid'] as String?;
      if (ts > _lastChatNotifMs && uid != widget.user?.uid) {
        _lastChatNotifMs = ts;
        if (_activeTab != 14) {
          setState(() => _unreadChatCount++);
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              backgroundColor: const Color(0xFF131C3D),
              content: Text(
                '💬 ${d['senderName'] ?? 'User'}: ${d['text'] ?? ''}',
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(color: Color(0xFFFDE68A)),
              ),
              action: SnackBarAction(
                label: widget.lang == AppLang.si ? 'බලන්න' : 'View',
                textColor: const Color(0xFF38BDF8),
                onPressed: () => setState(() {
                  _activeTab = 14;
                  _unreadChatCount = 0;
                }),
              ),
            ),
          );
        }
      }
    });
  }

  Future<void> _registerUserOnline() async {
    if (widget.user == null) return;
    try {
      await FirebaseFirestore.instance.collection('users').doc(widget.user!.uid).set({
        'uid': widget.user!.uid,
        'displayName': widget.user!.displayName ?? widget.user!.email ?? 'User',
        'country': widget.detectedCountry,
        'online': true,
        'lastSeen': DateTime.now().millisecondsSinceEpoch,
      }, SetOptions(merge: true));
    } catch (_) {}
  }

  void _showMandatoryRatingPopup() {
    final l = widget.lang;
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => PopScope(
        canPop: false,
        child: StatefulBuilder(
          builder: (ctx, setDialogState) => AlertDialog(
            backgroundColor: const Color(0xFF101730),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
              side: const BorderSide(color: Color(0xFFF5C451), width: 1.5),
            ),
            title: Text(
              '⭐ ${I18n.t(l, 'rateAppTitle')}',
              textAlign: TextAlign.center,
              style: const TextStyle(color: Color(0xFFFDE68A), fontWeight: FontWeight.bold, fontSize: 17),
            ),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    l == AppLang.si
                        ? 'ඉදිරියට යාමට කරුණාකර Echo Lanka Horoscope ඇප් එක තරු වලින් අගයන්න (Rate).'
                        : l == AppLang.ta
                            ? 'தொடர Echo Lanka Horoscope செயலியை மதிப்பிடவும்.'
                            : 'Please rate Echo Lanka Horoscope to continue.',
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontSize: 13, color: Color(0xFF94A3B8)),
                  ),
                  const SizedBox(height: 14),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(5, (idx) {
                      final starNum = idx + 1;
                      return IconButton(
                        iconSize: 34,
                        onPressed: () {
                          setState(() => _selectedStars = starNum);
                          setDialogState(() {});
                        },
                        icon: Icon(
                          starNum <= _selectedStars ? Icons.star : Icons.star_border,
                          color: const Color(0xFFF5C451),
                        ),
                      );
                    }),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: _ratingCommentCtrl,
                    decoration: InputDecoration(
                      hintText: I18n.t(l, 'ratingCommentHint'),
                      filled: true,
                      fillColor: const Color(0xBF070B19),
                      isDense: true,
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                    ),
                  ),
                ],
              ),
            ),
            actions: [
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: () async {
                    await _submitRating();
                    PlatformHelper.setLocalStorage(_ratedKey, 'true');
                    if (ctx.mounted) Navigator.of(ctx).pop();
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFF5C451),
                    foregroundColor: const Color(0xFF090D1E),
                    padding: const EdgeInsets.symmetric(vertical: 13),
                  ),
                  icon: const Icon(Icons.thumb_up, size: 17),
                  label: Text(I18n.t(l, 'submitRating'), style: const TextStyle(fontWeight: FontWeight.bold)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _restoreLastInput() {
    try {
      final raw = PlatformHelper.getLocalStorage(_lastInputKey);
      if (raw != null) {
        final m = jsonDecode(raw) as Map<String, dynamic>;
        _nameCtrl.text = '${m['name'] ?? ''}';
        _dobCtrl.text = '${m['dob'] ?? ''}';
        _tobCtrl.text = '${m['tob'] ?? ''}';
        _placeCtrl.text = '${m['placeName'] ?? ''}';
        _latCtrl.text = '${m['lat'] ?? ''}';
        _lonCtrl.text = '${m['lon'] ?? ''}';
        _tzCtrl.text = '${m['tz'] ?? '5.5'}';
        if (_dobCtrl.text.isNotEmpty && _tobCtrl.text.isNotEmpty) {
          _generate();
        }
      }
    } catch (_) {}
  }

  void _loadShareCounts() {
    try {
      final rem = PlatformHelper.getLocalStorage('echo_lanka_remedies_fb_unlocked');
      if (rem == 'true') _remediesUnlocked = true;
      final raw = PlatformHelper.getLocalStorage('echo_lanka_shares');
      if (raw != null) {
        final m = jsonDecode(raw) as Map<String, dynamic>;
        _waShares = (m['wa'] ?? 0) as int;
        _fbShares = (m['fb'] ?? 0) as int;
        _ttShares = (m['tt'] ?? 0) as int;
        _xShares = (m['x'] ?? 0) as int;
        _igShares = (m['ig'] ?? 0) as int;
      }
    } catch (_) {}
  }

  void _saveShareCounts() {
    try {
      PlatformHelper.setLocalStorage(
        'echo_lanka_shares',
        jsonEncode({'wa': _waShares, 'fb': _fbShares, 'tt': _ttShares, 'x': _xShares, 'ig': _igShares}),
      );
    } catch (_) {}
  }

  Future<void> _generate() async {
    final uid = widget.user?.uid ?? 'guest';
    if (_plan.isBusiness && _plan.isBusinessExpired) {
      await showBusinessPaymentDialog(
        context: context,
        lang: widget.lang,
        userId: uid,
        isExpiredRenewal: _plan.businessPaidAt != null,
        onActivated: (paidAt) {
          if (mounted) {
            setState(() {
              _plan = AccountPlanState(type: 'business', chartCount: _plan.chartCount, businessPaidAt: paidAt);
            });
          }
        },
      );
      return;
    }
    if (_plan.isIndividualLimitReached) {
      final l = widget.lang;
      await showDialog(
        context: context,
        builder: (ctx) => AlertDialog(
          backgroundColor: const Color(0xFF101730),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
            side: const BorderSide(color: Color(0xFFF5C451)),
          ),
          title: Text(
            l == AppLang.si ? '⚠️ තනි ගිණුම් සීමාව අවසන් (3/3)' : '⚠️ Individual Account Limit Reached (3/3)',
            style: const TextStyle(color: Color(0xFFFDE68A), fontSize: 16, fontWeight: FontWeight.bold),
          ),
          content: Text(
            l == AppLang.si
                ? 'තනි ගිණුමකින් (Individual) උපරිම කේන්දර 3ක් පමණක් සෑදිය හැක. Unlimited කේන්දර සෑදීමට ව්‍යාපාරික ගිණුමකට (රු. 2,500/මස) මාරු වන්න.'
                : 'Individual accounts allow a maximum of 3 horoscopes. Upgrade to a Business Account (Rs. 2,500/month) for unlimited horoscopes.',
            style: const TextStyle(fontSize: 13.5, height: 1.5),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.of(ctx).pop(), child: Text(I18n.t(l, 'closeBtn'))),
            ElevatedButton(
              onPressed: () {
                Navigator.of(ctx).pop();
                showBusinessPaymentDialog(
                  context: context,
                  lang: l,
                  userId: uid,
                  isExpiredRenewal: false,
                  onActivated: (paidAt) {
                    if (mounted) {
                      setState(() {
                        _plan = AccountPlanState(type: 'business', chartCount: _plan.chartCount, businessPaidAt: paidAt);
                      });
                    }
                  },
                );
              },
              style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFF5C451), foregroundColor: const Color(0xFF090D1E)),
              child: Text(l == AppLang.si ? 'ව්‍යාපාරික ගිණුම ගන්න' : 'Upgrade to Business'),
            ),
          ],
        ),
      );
      return;
    }

    final dob = _dobCtrl.text.trim();
    final tob = _tobCtrl.text.trim();
    final dobOk = RegExp(r'^\d{4}-\d{2}-\d{2}$').hasMatch(dob);
    final tobOk = RegExp(r'^\d{2}:\d{2}$').hasMatch(tob);
    if (!dobOk || !tobOk) {
      final l = widget.lang;
      setState(() {
        _girlGuideMsg = l == AppLang.si
            ? 'හලෝ! 😊 ඔබ ඇතුළත් කළ උපන් දිනය හෝ වේලාව වැරදියි.\n\nනිවැරදි ආකාරය:\n• උපන් දිනය: 1995-08-21 (YYYY-MM-DD)\n• උපන් වේලාව: 07:30 (HH:MM)'
            : l == AppLang.ta
                ? 'வணக்கம்! 😊 பிறந்த திகதி அல்லது நேரம் தவறானது.\n\nசரியான வடிவம்:\n• திகதி: 1995-08-21 (YYYY-MM-DD)\n• நேரம்: 07:30 (HH:MM)'
                : 'Hi! 😊 The Birth Date or Time format is invalid.\n\nCorrect format:\n• Date: 1995-08-21 (YYYY-MM-DD)\n• Time: 07:30 (HH:MM)';
      });
      return;
    }
    if (_placeCtrl.text.trim().isEmpty) {
      final l = widget.lang;
      setState(() {
        _girlGuideMsg = l == AppLang.si
            ? 'හලෝ! 😊 කරුණාකර උපන් ස්ථානය (උදා: Colombo, Kandy, Mahiyanganaya) ටයිප් කරන්න. එවිට අක්ෂාංශ/දේශාංශ ස්වයංක්‍රීයව ලැබේ!'
            : l == AppLang.ta
                ? 'வணக்கம்! 😊 தயவுசெய்து பிறந்த இடத்தை தட்டச்சு செய்யவும் (எ.கா: Colombo, Jaffna).'
                : 'Hi! 😊 Please type your Birth Place (e.g. Colombo, London). Coordinates will auto-fill!';
      });
      return;
    }
    if (_girlGuideMsg != null) setState(() => _girlGuideMsg = null);
    setState(() => _loading = true);
    try {
      final lat = double.tryParse(_latCtrl.text.trim()) ?? 6.9271;
      final lon = double.tryParse(_lonCtrl.text.trim()) ?? 79.8612;
      final tz = _selectedTz;
      final tzNote = _tzLabelFor(tz);
      _tzCtrl.text = tz.toString();

      try {
        PlatformHelper.setLocalStorage(
          _lastInputKey,
          jsonEncode({
            'name': _nameCtrl.text.trim(),
            'dob': dob,
            'tob': tob,
            'placeName': _placeCtrl.text.trim(),
            'lat': lat.toString(),
            'lon': lon.toString(),
            'tz': tz.toString(),
          }),
        );
      } catch (_) {}

      final res = await AstrologyEngine.calculate(
        name: _nameCtrl.text.trim().isEmpty ? 'Guest' : _nameCtrl.text.trim(),
        dob: dob,
        tob: tob,
        placeName: _placeCtrl.text.trim(),
        lat: lat,
        lon: lon,
        tz: tz,
        tzNote: tzNote,
      );
      try {
        await FirebaseFirestore.instance.collection('stats').doc('app').set(
          {'horoscopesGenerated': FieldValue.increment(1)},
          SetOptions(merge: true),
        );
      } catch (_) {}
      final newCnt = await AccountPlanService.incrementChartCount(uid, _plan.chartCount);
      if (mounted) {
        setState(() {
          _chart = res;
          _plan = AccountPlanState(type: _plan.type, chartCount: newCnt, businessPaidAt: _plan.businessPaidAt);
        });
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _searchPlaces(String query) async {
    final q = query.trim().toLowerCase();
    final local = sriLankaPlaces
        .where((p) =>
            q.isEmpty ||
            p.name.toLowerCase().contains(q) ||
            p.nameSi.toLowerCase().contains(q) ||
            p.nameTa.toLowerCase().contains(q))
        .take(6)
        .toList();

    setState(() => _placeSuggestions = local);

    if (q.length >= 3) {
      try {
        final uri = Uri.https('nominatim.openstreetmap.org', '/search', {
          'q': query,
          'format': 'json',
          'limit': '4',
        });
        final resp = await http.get(uri, headers: {'User-Agent': 'EchoLankaHorascop/1.0'}).timeout(const Duration(seconds: 4));
        if (resp.statusCode == 200) {
          final items = jsonDecode(resp.body) as List<dynamic>;
          final remote = items.map((item) {
            final lat = double.parse(item['lat'] as String);
            final lon = double.parse(item['lon'] as String);
            final isSlOrIn = (lat >= 5.5 && lat <= 35.5 && lon >= 68.0 && lon <= 97.5);
            final tz = isSlOrIn ? 5.5 : (lon / 15.0 * 2).round() / 2.0;
            final disp = item['display_name'] as String;
            return PlacePreset(name: disp, nameSi: disp, nameTa: disp, lat: lat, lon: lon, tz: tz);
          }).toList();
          if (mounted) {
            setState(() => _placeSuggestions = [...local, ...remote].take(8).toList());
          }
        }
      } catch (_) {}
    }
  }

  Future<void> _loadSavedCharts() async {
    // Load per-user local saved charts first
    final localList = <Map<String, dynamic>>[];
    try {
      final raw = PlatformHelper.getLocalStorage(_storageKey);
      if (raw != null) {
        final decoded = jsonDecode(raw) as List<dynamic>;
        for (final item in decoded) {
          localList.add(Map<String, dynamic>.from(item as Map));
        }
      }
    } catch (_) {}

    if (widget.user != null) {
      try {
        final snap = await FirebaseFirestore.instance
            .collection('horoscopes')
            .where('uid', isEqualTo: widget.user!.uid)
            .get()
            .timeout(const Duration(seconds: 6));
        final cloudList = snap.docs.map((d) => {'id': d.id, ...d.data()}).toList();
        cloudList.sort((a, b) => ((b['createdAt'] ?? 0) as int).compareTo((a['createdAt'] ?? 0) as int));
        if (mounted) {
          setState(() => _savedCharts = cloudList.isNotEmpty ? cloudList : localList);
        }
        return;
      } catch (_) {}
    }

    if (mounted) setState(() => _savedCharts = localList);
  }

  Future<void> _saveCurrentChart() async {
    if (_chart == null) return;
    final rec = {
      'name': _chart!.name,
      'dob': _chart!.dob,
      'tob': _chart!.tob,
      'placeName': _chart!.placeName,
      'lat': _chart!.lat,
      'lon': _chart!.lon,
      'tz': _chart!.tz,
      'createdAt': DateTime.now().millisecondsSinceEpoch,
    };

    // Always save per-user in localStorage so it works offline & regardless of Firestore rules
    final localRec = {'id': 'local_${DateTime.now().millisecondsSinceEpoch}', ...rec};
    setState(() {
      _savedCharts.insert(0, localRec);
    });
    try {
      PlatformHelper.setLocalStorage(
        _storageKey,
        jsonEncode(_savedCharts.take(30).toList()),
      );
    } catch (_) {}

    bool savedCloud = false;
    String? cloudErr;
    if (widget.user != null) {
      try {
        await FirebaseFirestore.instance
            .collection('horoscopes')
            .add({'uid': widget.user!.uid, ...rec})
            .timeout(const Duration(seconds: 6));
        savedCloud = true;
        await _loadSavedCharts();
      } catch (e) {
        cloudErr = e.toString();
      }
    }

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            savedCloud
                ? '${I18n.t(widget.lang, 'savedSuccess')} (Cloud)'
                : cloudErr != null
                    ? '${I18n.t(widget.lang, 'savedSuccess')} (Local only: Firestore Rules check)'
                    : I18n.t(widget.lang, 'savedSuccess'),
          ),
        ),
      );
    }
  }

  Future<void> _checkPorondam() async {
    setState(() => _porondamLoading = true);
    try {
      final gLat = double.tryParse(_gLatCtrl.text.trim()) ?? 6.9186;
      final gLon = double.tryParse(_gLonCtrl.text.trim()) ?? 79.8690;
      final gHist = AstrologyEngine.isSriLankaCoord(gLat, gLon)
          ? AstrologyEngine.getSriLankaHistoricalTz(_gDobCtrl.text.trim(), _gTobCtrl.text.trim())
          : (tz: 5.5, note: 'UTC +5.5');

      final bLat = double.tryParse(_bLatCtrl.text.trim()) ?? 7.2870;
      final bLon = double.tryParse(_bLonCtrl.text.trim()) ?? 80.6315;
      final bHist = AstrologyEngine.isSriLankaCoord(bLat, bLon)
          ? AstrologyEngine.getSriLankaHistoricalTz(_bDobCtrl.text.trim(), _bTobCtrl.text.trim())
          : (tz: 5.5, note: 'UTC +5.5');

      final groom = await AstrologyEngine.calculate(
        name: _gNameCtrl.text.trim(),
        dob: _gDobCtrl.text.trim(),
        tob: _gTobCtrl.text.trim(),
        placeName: 'Sri Lanka',
        lat: gLat,
        lon: gLon,
        tz: gHist.tz,
        tzNote: gHist.note,
      );
      final bride = await AstrologyEngine.calculate(
        name: _bNameCtrl.text.trim(),
        dob: _bDobCtrl.text.trim(),
        tob: _bTobCtrl.text.trim(),
        placeName: 'Sri Lanka',
        lat: bLat,
        lon: bLon,
        tz: bHist.tz,
        tzNote: bHist.note,
      );
      final res = AstrologyEngine.calculatePorondam(groom, bride);
      if (mounted) setState(() => _porondam = res);
    } finally {
      if (mounted) setState(() => _porondamLoading = false);
    }
  }

  Future<void> _submitRating() async {
    final rec = {
      'stars': _selectedStars,
      'comment': _ratingCommentCtrl.text.trim(),
      'uid': widget.user?.uid ?? 'guest',
      'userName': widget.user?.displayName ?? 'Guest',
      'createdAt': DateTime.now().millisecondsSinceEpoch,
    };

    try {
      final raw = PlatformHelper.getLocalStorage('echo_lanka_local_ratings');
      final list = raw != null ? (jsonDecode(raw) as List<dynamic>) : <dynamic>[];
      list.add(rec);
      PlatformHelper.setLocalStorage('echo_lanka_local_ratings', jsonEncode(list));
    } catch (_) {}

    String? ratingErr;
    try {
      await FirebaseFirestore.instance
          .collection('ratings')
          .add(rec)
          .timeout(const Duration(seconds: 6));
    } catch (e) {
      ratingErr = e.toString();
    }

    if (mounted) {
      setState(() => _ratingSubmitted = true);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            ratingErr == null
                ? '${I18n.t(widget.lang, 'rateThankYou')} (Cloud)'
                : '${I18n.t(widget.lang, 'rateThankYou')} (Local)',
          ),
        ),
      );
    }
  }

  void _findMuhurthas() {
    final dob = _mDobCtrl.text.trim();
    final tob = _mTobCtrl.text.trim();
    if (dob.isEmpty || tob.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('කරුණාකර උපන් දිනය (YYYY-MM-DD) සහ උපන් වේලාව (HH:MM) ඇතුළත් කරන්න.')),
      );
      return;
    }
    final lat = double.tryParse(_mLatCtrl.text.trim()) ?? 6.9271;
    final lon = double.tryParse(_mLonCtrl.text.trim()) ?? 79.8612;
    final tz = AstrologyEngine.isSriLankaCoord(lat, lon)
        ? AstrologyEngine.getSriLankaHistoricalTz(dob, tob).tz
        : 5.5;
    DateTime startDt = DateTime.now();
    try {
      final p = _mStartCtrl.text.trim().split('-').map(int.parse).toList();
      if (p.length == 3) startDt = DateTime(p[0], p[1], p[2]);
    } catch (_) {}

    final res = AstrologyEngine.findSubhaMuhurthas(
      personDob: dob,
      personTob: tob,
      lat: lat,
      lon: lon,
      tz: tz,
      eventType: _muhurthaEvent,
      startDate: startDt,
    );
    setState(() => _muhurthas = res);
  }

  @override
  Widget build(BuildContext context) {
    final l = widget.lang;
    final isWide = MediaQuery.of(context).size.width >= 980;

    return Scaffold(
      drawer: isWide ? null : Drawer(backgroundColor: const Color(0xFF0A1229), child: SafeArea(child: _buildNavSidebar(l, isDrawer: true))),
      body: Stack(
        children: [
          Container(
            decoration: const BoxDecoration(
              gradient: RadialGradient(
                center: Alignment(-0.6, -0.8),
                radius: 1.5,
                colors: [Color(0xFF172047), Color(0xFF070B19), Color(0xFF04060F)],
              ),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (isWide)
                  Container(
                    width: 245,
                    height: MediaQuery.of(context).size.height,
                    decoration: const BoxDecoration(
                      color: Color(0xFF0A1432),
                      border: Border(right: BorderSide(color: Color(0x28F5C451))),
                    ),
                    child: _buildNavSidebar(l),
                  ),
                Expanded(
                  child: RefreshIndicator(
                    color: const Color(0xFFF5C451),
                    backgroundColor: const Color(0xFF101730),
                    onRefresh: () async {
                      await Future.wait([
                        _loadSavedCharts(),
                        _loadAccountPlan(),
                        _checkHomeAppUpdate(),
                      ]);
                    },
                    child: SingleChildScrollView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: EdgeInsets.fromLTRB(isWide ? 18 : 12, 16, isWide ? 18 : 12, 170),
                    child: Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 1180),
                        child: Column(
                          children: [
                            _buildTopBar(l, showMenuBtn: !isWide),
                            const SizedBox(height: 12),
                            _RajaYogaZoomBanner(
                              lang: l,
                              unlocked: _rajaYogaUnlocked,
                              onTap: () async {
                                final uid = widget.user?.uid ?? 'guest';
                                final paid = _rajaYogaUnlocked ||
                                    PlatformHelper.getLocalStorage('echo_lanka_rajayoga_paid_$uid') == 'true';
                                if (paid) {
                                  setState(() {
                                    _rajaYogaUnlocked = true;
                                    _activeTab = 0;
                                  });
                                  return;
                                }
                                if (_chart == null) {
                                  await _generate();
                                }
                                if (!mounted || _chart == null) return;
                                await showRajaYogaPayDialog(
                                  context: this.context,
                                  chart: _chart!,
                                  lang: l,
                                  userId: uid,
                                  onUnlocked: () {
                                    if (mounted) {
                                      setState(() {
                                        _rajaYogaUnlocked = true;
                                        _activeTab = 0;
                                      });
                                    }
                                  },
                                );
                              },
                            ),
                            const SizedBox(height: 16),
                            _buildActiveSection(l, isWide),
                            const SizedBox(height: 12),
                            _buildRatingCard(l),
                            const SizedBox(height: 12),
                            const Center(child: AdsterraBanner()),
                            const SizedBox(height: 12),
                            _LegalLinksRow(lang: l),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
                ),
              ],
            ),
          ),
          // Cute Girl Guide Assistant Pop-up for Validation Errors
          if (_girlGuideMsg != null)
            Positioned(
              left: 16,
              bottom: 18,
              child: Container(
                width: isWide ? 340 : MediaQuery.of(context).size.width - 32,
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xF218224A), Color(0xF20F1633)],
                  ),
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: const Color(0xFFF5C451), width: 1.5),
                  boxShadow: const [BoxShadow(color: Colors.black54, blurRadius: 18)],
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: const LinearGradient(colors: [Color(0xFFFDE68A), Color(0xFFF472B6)]),
                        border: Border.all(color: Colors.white, width: 1.5),
                      ),
                      child: const Center(child: Text('👩‍🏫', style: TextStyle(fontSize: 26))),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        _girlGuideMsg!,
                        style: const TextStyle(fontSize: 12.5, height: 1.45, color: Color(0xFFF8FAFC)),
                      ),
                    ),
                    IconButton(
                      onPressed: () => setState(() => _girlGuideMsg = null),
                      icon: const Icon(Icons.close, size: 18, color: Color(0xFFF5C451)),
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(),
                    ),
                  ],
                ),
              ),
            ),
          // Floating "Chat with Astrologer" button
          Positioned(
            right: 14,
            bottom: 14,
            child: FloatingActionButton.extended(
              backgroundColor: const Color(0xFFF5C451),
              foregroundColor: const Color(0xFF090D1E),
              onPressed: () {
                showDialog(
                  context: context,
                  builder: (_) => AstrologerChatDialog(lang: l, currentChart: _chart),
                );
              },
              icon: const Text('🧙', style: TextStyle(fontSize: 17)),
              label: Text(
                isWide
                    ? I18n.t(l, 'chatAstrologer')
                    : (l == AppLang.si
                        ? 'AI ජ්‍යෝතිෂ්‍ය'
                        : l == AppLang.ta
                            ? 'AI ஜோதிடர்'
                            : 'AI Chat'),
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActiveSection(AppLang l, bool isWide) {
    switch (_activeTab) {
      case 1:
        return _buildPorondamView(l);
      case 2:
        return _buildMuhurthaView(l);
      case 3:
        return ThathkalaView(lang: l);
      case 4:
        return PanchangaView(lang: l);
      case 5:
        return GocharaView(lang: l);
      case 6:
        return DailyHoroscopeView(lang: l);
      case 7:
        return YearlyForecastView(lang: l);
      case 8:
        return TodayLuckView(lang: l);
      case 9:
        return PalmistryView(lang: l);
      case 10:
        return NumerologyView(lang: l);
      case 11:
        return LotteryNumbersView(lang: l);
      case 12:
        return GemstoneView(lang: l);
      case 13:
        return TarotView(lang: l);
      case 14:
        return CommunityChatView(
          lang: l,
          user: widget.user,
          detectedCountry: widget.detectedCountry,
        );
      case 15:
        return ScanKendaraProView(lang: l);
      case 18:
        return Litha2027View(lang: l);
      case 19:
        return BabyNamingView(lang: l);
      case 20:
        return RitualsGuideView(lang: l);
      default:
        if (isWide) {
          return Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(width: 350, child: _buildSidebar(l)),
              const SizedBox(width: 20),
              Expanded(child: _buildResultsArea(l)),
            ],
          );
        }
        return Column(
          children: [
            _buildSidebar(l),
            const SizedBox(height: 20),
            _buildResultsArea(l),
          ],
        );
    }
  }

  Widget _buildNavSidebar(AppLang l, {bool isDrawer = false}) {
    Widget navItem(int idx, String emoji, String labelKey, {int badge = 0, String? directLabel}) {
      final active = _activeTab == idx;
      return InkWell(
        onTap: () {
          setState(() {
            _activeTab = idx;
            if (idx == 14) _unreadChatCount = 0;
          });
          if (idx == 1 && _porondam == null) _checkPorondam();
          if (isDrawer) Navigator.of(context).pop();
        },
        child: Container(
          margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          decoration: BoxDecoration(
            color: active ? const Color(0x28F5C451) : Colors.transparent,
            borderRadius: BorderRadius.circular(10),
            border: active ? const Border(left: BorderSide(color: Color(0xFFF5C451), width: 3)) : null,
          ),
          child: Row(
            children: [
              Text(emoji, style: const TextStyle(fontSize: 16)),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  directLabel ?? I18n.t(l, labelKey),
                  style: TextStyle(
                    fontSize: 13.5,
                    fontWeight: active ? FontWeight.bold : FontWeight.w500,
                    color: active ? const Color(0xFFFDE68A) : const Color(0xFFCBD5E1),
                  ),
                ),
              ),
              if (badge > 0)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFB7185),
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text('$badge', style: const TextStyle(fontSize: 10.5, fontWeight: FontWeight.bold, color: Colors.white)),
                ),
            ],
          ),
        ),
      );
    }

    return ListView(
      padding: const EdgeInsets.symmetric(vertical: 16),
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 6),
          child: Text(I18n.t(l, 'secAstrology'),
              style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.bold, color: Color(0xFFF5C451))),
        ),
        navItem(0, '📜', 'navKendara'),
        navItem(15, '📷', 'navScanKendara'),
        navItem(3, '🕒', 'navThathkala'),
        navItem(4, '📆', 'navPanchanga'),
        navItem(5, '🌍', 'navGochara'),
        navItem(6, '☀️', 'navDaily'),
        navItem(1, '💑', 'navPorondam'),
        navItem(2, '⭐', 'navMuhurtha'),
        navItem(7, '📅', 'navYearly'),
        navItem(8, '🌟', 'navLuck'),
        navItem(18, '📜', '', directLabel: l == AppLang.si ? 'Echo Lanka ලිත' : l == AppLang.ta ? 'Echo Lanka பஞ்சாங்கம்' : 'Echo Lanka Litha'),
        navItem(19, '👶', '', directLabel: l == AppLang.si ? 'දරුවන්ට නම් තැබීම' : l == AppLang.ta ? 'குழந்தை பெயர்' : 'Baby Naming (50)'),
        navItem(20, '🪔', '', directLabel: l == AppLang.si ? 'උත්සව චාරිත්‍ර' : l == AppLang.ta ? 'சடங்குகள்' : 'Rituals Guide'),
        const Divider(color: Color(0x1FFFFFFF), height: 24),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 6),
          child: Text(I18n.t(l, 'secOther'),
              style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.bold, color: Color(0xFFF5C451))),
        ),
        navItem(9, '🖐', 'navPalmistry'),
        navItem(10, '🔢', 'navNumerology'),
        navItem(11, '🎯', 'navLottery'),
        navItem(12, '💎', 'navGemstone'),
        navItem(13, '🃏', 'navTarot'),
        const Divider(color: Color(0x1FFFFFFF), height: 24),
        navItem(14, '💬', 'navCommunity', badge: _unreadChatCount),
        InkWell(
          onTap: () {
            if (isDrawer) Navigator.of(context).pop();
            _showUpdateAlertDialog(l);
          },
          child: Container(
            margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            child: Row(
              children: [
                const Text('🚀', style: TextStyle(fontSize: 16)),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    l == AppLang.si ? 'ඇප් අප්ඩේට්' : l == AppLang.ta ? 'செயலி புதுப்பிப்பு' : 'App Update',
                    style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w500, color: Color(0xFFCBD5E1)),
                  ),
                ),
                if (_hasAppUpdate)
                  Container(
                    width: 10,
                    height: 10,
                    decoration: const BoxDecoration(
                      color: Color(0xFFEF4444),
                      shape: BoxShape.circle,
                    ),
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildNotificationBell(AppLang l) {
    final totalCount = _unreadChatCount + (_hasAppUpdate ? 1 : 0) + (_plan.isBusiness && _plan.isBusinessExpired ? 1 : 0);
    return Stack(
      clipBehavior: Clip.none,
      children: [
        IconButton(
          onPressed: () {
            showDialog(
              context: context,
              builder: (ctx) => AlertDialog(
                backgroundColor: const Color(0xFF101730),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(18),
                  side: const BorderSide(color: Color(0x55F5C451)),
                ),
                title: Text(
                  l == AppLang.si ? '🔔 දැනුම්දීම් (Notifications)' : '🔔 Notifications',
                  style: const TextStyle(color: Color(0xFFFDE68A), fontSize: 16, fontWeight: FontWeight.bold),
                ),
                content: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ListTile(
                      dense: true,
                      leading: const Text('💬', style: TextStyle(fontSize: 18)),
                      title: Text(l == AppLang.si ? 'ප්‍රජා චැට් පණිවිඩ: $_unreadChatCount' : 'Unread Chat Messages: $_unreadChatCount'),
                      onTap: () {
                        Navigator.of(ctx).pop();
                        setState(() {
                          _activeTab = 14;
                          _unreadChatCount = 0;
                        });
                      },
                    ),
                    ListTile(
                      dense: true,
                      leading: const Text('🚀', style: TextStyle(fontSize: 18)),
                      title: Text(
                        _hasAppUpdate
                            ? (l == AppLang.si ? 'නව ඇප් අප්ඩේට් එකක් ඇත!' : 'New App Update Available!')
                            : (l == AppLang.si ? 'ඇප් අප්ඩේට් නැත (නවතම අනුවාදය)' : 'App is up to date'),
                      ),
                      onTap: () {
                        Navigator.of(ctx).pop();
                        _showUpdateAlertDialog(l);
                      },
                    ),
                    ListTile(
                      dense: true,
                      leading: Text(_plan.isBusiness ? '🏢' : '👤', style: const TextStyle(fontSize: 18)),
                      title: Text(
                        _plan.isBusiness
                            ? (_plan.isBusinessExpired
                                ? (l == AppLang.si ? 'ව්‍යාපාරික ගිණුම: කාලසීමාව අවසන්!' : 'Business Plan: Expired!')
                                : (l == AppLang.si ? 'ව්‍යාපාරික ගිණුම (දින ${_plan.daysRemaining} ඉතිරිය)' : 'Business Plan (${_plan.daysRemaining} days left)'))
                            : (l == AppLang.si ? 'තනි ගිණුම (${_plan.chartCount}/3 කේන්දර)' : 'Individual Plan (${_plan.chartCount}/3 Charts)'),
                      ),
                      onTap: () {
                        Navigator.of(ctx).pop();
                        if (_plan.isBusiness && _plan.isBusinessExpired) {
                          showBusinessPaymentDialog(
                            context: context,
                            lang: l,
                            userId: widget.user?.uid ?? 'guest',
                            isExpiredRenewal: _plan.businessPaidAt != null,
                            onActivated: (paidAt) {
                              if (mounted) {
                                setState(() {
                                  _plan = AccountPlanState(type: 'business', chartCount: _plan.chartCount, businessPaidAt: paidAt);
                                });
                              }
                            },
                          );
                        }
                      },
                    ),
                  ],
                ),
                actions: [
                  TextButton(onPressed: () => Navigator.of(ctx).pop(), child: Text(I18n.t(l, 'closeBtn'))),
                ],
              ),
            );
          },
          icon: const Icon(Icons.notifications_active, color: Color(0xFFFDE68A)),
          tooltip: 'Notifications',
        ),
        if (totalCount > 0)
          Positioned(
            right: 4,
            top: 4,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
              decoration: BoxDecoration(
                color: const Color(0xFFEF4444),
                borderRadius: BorderRadius.circular(999),
              ),
              constraints: const BoxConstraints(minWidth: 18, minHeight: 18),
              child: Text(
                '$totalCount',
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.white, fontSize: 10.5, fontWeight: FontWeight.bold),
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildTopBar(AppLang l, {bool showMenuBtn = false}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      decoration: BoxDecoration(
        color: const Color(0xD1101730),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0x47F5C451)),
      ),
      child: Wrap(
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: 14,
        runSpacing: 12,
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (showMenuBtn)
                Builder(
                  builder: (ctx) => IconButton(
                    icon: const Icon(Icons.menu, color: Color(0xFFFDE68A)),
                    onPressed: () => Scaffold.of(ctx).openDrawer(),
                  ),
                ),
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.asset('assets/logo.png', width: 48, height: 48, fit: BoxFit.cover),
              ),
              const SizedBox(width: 12),
              Flexible(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      I18n.t(l, 'appTitle'),
                      style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFFFDE68A)),
                    ),
                    Text(
                      I18n.t(l, 'appSubtitle'),
                      style: const TextStyle(fontSize: 11.5, color: Color(0xFF94A3B8)),
                    ),
                  ],
                ),
              ),
            ],
          ),
          Wrap(
            spacing: 10,
            runSpacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              _buildNotificationBell(l),
              _LangSwitcher(lang: l, onChanged: widget.onLangChange),
              if (widget.user != null)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(
                    color: const Color(0x1F38BDF8),
                    borderRadius: BorderRadius.circular(999),
                    border: Border.all(color: const Color(0x4D38BDF8)),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Flexible(
                        child: Text(
                          widget.user!.displayName ?? widget.user!.email ?? 'User',
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600),
                        ),
                      ),
                      const SizedBox(width: 8),
                      TextButton(
                        onPressed: widget.onSignOut,
                        style: TextButton.styleFrom(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                          minimumSize: Size.zero,
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        ),
                        child: Text(I18n.t(l, 'signOut'), style: const TextStyle(fontSize: 12)),
                      ),
                    ],
                  ),
                )
              else
                ElevatedButton.icon(
                  onPressed: widget.onSignOut,
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.white, foregroundColor: Colors.black87),
                  icon: const Icon(Icons.login, size: 16),
                  label: Text(I18n.t(l, 'signInGoogle'), style: const TextStyle(fontSize: 12.5)),
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _card({required Widget child}) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 18),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xD1101730),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0x47F5C451)),
      ),
      child: child,
    );
  }

  Widget _buildSidebar(AppLang l) {
    return Column(
      children: [
        _card(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('🪐 ${I18n.t(l, 'birthDetailsTitle')}',
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFFFDE68A))),
              const SizedBox(height: 14),
              _field(I18n.t(l, 'fullName'), _nameCtrl),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(child: _dateField(I18n.t(l, 'dob'), _dobCtrl)),
                  const SizedBox(width: 10),
                  Expanded(child: _field(I18n.t(l, 'tob'), _tobCtrl)),
                ],
              ),
              const SizedBox(height: 10),
              PlaceSearchField(
                lang: l,
                label: I18n.t(l, 'placeOfBirth'),
                placeCtrl: _placeCtrl,
                latCtrl: _latCtrl,
                lonCtrl: _lonCtrl,
                tzCtrl: _tzCtrl,
              ),
              const SizedBox(height: 10),
              _tzDropdown(l),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(child: _field('🔒 ${I18n.t(l, 'latitude')}', _latCtrl, readOnly: true)),
                  const SizedBox(width: 8),
                  Expanded(child: _field('🔒 ${I18n.t(l, 'longitude')}', _lonCtrl, readOnly: true)),
                ],
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _loading ? null : _generate,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFF5C451),
                    foregroundColor: const Color(0xFF090D1E),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                  child: Text(
                    _loading ? I18n.t(l, 'calculating') : '✨ ${I18n.t(l, 'generateBtn')}',
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
              ),
            ],
          ),
        ),
        _card(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('📜 ${I18n.t(l, 'savedChartsTitle')}',
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFFFDE68A))),
              const SizedBox(height: 10),
              if (_savedCharts.isEmpty)
                Text(I18n.t(l, 'noSavedCharts'), style: const TextStyle(fontSize: 12.5, color: Color(0xFF94A3B8)))
              else
                ..._savedCharts.map((item) => ListTile(
                      dense: true,
                      contentPadding: EdgeInsets.zero,
                      title: Text('${item['name']}', style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                      subtitle: Text('${item['dob']} · ${item['tob']}', style: const TextStyle(fontSize: 11.5)),
                      trailing: IconButton(
                        icon: const Icon(Icons.visibility, size: 18, color: Color(0xFFF5C451)),
                        onPressed: () {
                          _nameCtrl.text = '${item['name']}';
                          _dobCtrl.text = '${item['dob']}';
                          _tobCtrl.text = '${item['tob']}';
                          _placeCtrl.text = '${item['placeName'] ?? ''}';
                          _latCtrl.text = '${item['lat']}';
                          _lonCtrl.text = '${item['lon']}';
                          _tzCtrl.text = '${item['tz']}';
                          _generate();
                        },
                      ),
                    )),
            ],
          ),
        ),
      ],
    );
  }

  String _tzLabelFor(double tz) {
    if (tz == 5.5) return 'UTC +5:30 (SLST Standard / Current)';
    if (tz == 6.0) return 'UTC +6:00 (SLST 1996 Oct – 2006 Apr)';
    if (tz == 6.5) return 'UTC +6:30 (SLST 1996 May – 1996 Oct)';
    return 'UTC ${tz >= 0 ? "+" : ""}$tz';
  }

  Widget _tzDropdown(AppLang l) {
    final options = <Map<String, dynamic>>[
      {
        'v': 5.5,
        'si': 'UTC +5:30 — වත්මන් සම්මත වේලාව (2006 අප්‍රේල් පසු / 1996 පෙර)',
        'en': 'UTC +5:30 — Current / Standard SLST',
        'ta': 'UTC +5:30 — தற்போதைய நிலையான நேரம்',
      },
      {
        'v': 6.0,
        'si': 'UTC +6:00 — 1996 ඔක්. – 2006 අප්‍රේල් (පැය භාගයක වෙනස)',
        'en': 'UTC +6:00 — 1996 Oct – 2006 Apr (+30 min shift)',
        'ta': 'UTC +6:00 — 1996–2006 (+30 நிமிட மாற்றம்)',
      },
      {
        'v': 6.5,
        'si': 'UTC +6:30 — 1996 මැයි – 1996 ඔක්. (පැයක වෙනස)',
        'en': 'UTC +6:30 — 1996 May – 1996 Oct (+60 min shift)',
        'ta': 'UTC +6:30 — 1996 மே–அக். (+60 நிமிட மாற்றம்)',
      },
      {'v': 0.0, 'si': 'UTC +0:00 (London / GMT)', 'en': 'UTC +0:00 (London / GMT)', 'ta': 'UTC +0:00 (London)'},
      {'v': 1.0, 'si': 'UTC +1:00 (Europe CET)', 'en': 'UTC +1:00 (Europe CET)', 'ta': 'UTC +1:00 (Europe)'},
      {'v': 3.0, 'si': 'UTC +3:00 (Saudi / Qatar)', 'en': 'UTC +3:00 (Saudi / Qatar)', 'ta': 'UTC +3:00 (Middle East)'},
      {'v': 4.0, 'si': 'UTC +4:00 (UAE / Dubai)', 'en': 'UTC +4:00 (UAE / Dubai)', 'ta': 'UTC +4:00 (Dubai)'},
      {'v': 5.0, 'si': 'UTC +5:00 (Pakistan / Maldives)', 'en': 'UTC +5:00 (Pakistan / Maldives)', 'ta': 'UTC +5:00 (Maldives)'},
      {'v': 8.0, 'si': 'UTC +8:00 (Singapore / Malaysia)', 'en': 'UTC +8:00 (Singapore / Malaysia)', 'ta': 'UTC +8:00 (Singapore)'},
      {'v': 10.0, 'si': 'UTC +10:00 (Australia AEST)', 'en': 'UTC +10:00 (Australia AEST)', 'ta': 'UTC +10:00 (Australia)'},
      {'v': -5.0, 'si': 'UTC -5:00 (USA EST / Canada)', 'en': 'UTC -5:00 (USA EST)', 'ta': 'UTC -5:00 (USA EST)'},
      {'v': -8.0, 'si': 'UTC -8:00 (USA PST)', 'en': 'UTC -8:00 (USA PST)', 'ta': 'UTC -8:00 (USA PST)'},
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l == AppLang.si ? 'වේලා කලාපය තෝරන්න (2006 වෙනස / වත්මන් වේලාව)' : l == AppLang.ta ? 'நேர வலயம் (Timezone)' : 'Timezone (SLST 1996-2006 / Current)',
          style: const TextStyle(fontSize: 12, color: Color(0xFF94A3B8)),
        ),
        const SizedBox(height: 5),
        DropdownButtonFormField<double>(
          initialValue: _selectedTz,
          isExpanded: true,
          dropdownColor: const Color(0xFF131C3D),
          decoration: InputDecoration(
            filled: true,
            fillColor: const Color(0xBF070B19),
            isDense: true,
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
          ),
          items: options
              .map((o) => DropdownMenuItem<double>(
                    value: o['v'] as double,
                    child: Text(
                      o[l.name] as String,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 12),
                    ),
                  ))
              .toList(),
          onChanged: (v) {
            if (v != null) {
              setState(() {
                _selectedTz = v;
                _tzCtrl.text = v.toString();
              });
            }
          },
        ),
      ],
    );
  }

  Widget _dateField(String label, TextEditingController ctrl) {
    Future<void> pickDate() async {
      DateTime init = DateTime(1995, 8, 14);
      try {
        final p = ctrl.text.trim().split('-').map(int.parse).toList();
        if (p.length == 3) init = DateTime(p[0], p[1], p[2]);
      } catch (_) {}
      final picked = await showDatePicker(
        context: context,
        initialDate: init,
        firstDate: DateTime(1900),
        lastDate: DateTime.now().add(const Duration(days: 365)),
      );
      if (picked != null) {
        final d = '${picked.year}-${picked.month.toString().padLeft(2, '0')}-${picked.day.toString().padLeft(2, '0')}';
        setState(() => ctrl.text = d);
      }
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontSize: 12, color: Color(0xFF94A3B8))),
        const SizedBox(height: 5),
        TextField(
          controller: ctrl,
          onTap: pickDate,
          decoration: InputDecoration(
            hintText: 'YYYY-MM-DD',
            filled: true,
            fillColor: const Color(0xBF070B19),
            isDense: true,
            suffixIcon: IconButton(
              icon: const Icon(Icons.calendar_month, size: 18, color: Color(0xFFF5C451)),
              onPressed: pickDate,
            ),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
          ),
        ),
      ],
    );
  }

  Widget _field(String label, TextEditingController ctrl, {bool readOnly = false}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontSize: 12, color: Color(0xFF94A3B8))),
        const SizedBox(height: 5),
        TextField(
          controller: ctrl,
          readOnly: readOnly,
          decoration: InputDecoration(
            filled: true,
            fillColor: const Color(0xBF070B19),
            isDense: true,
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
          ),
        ),
      ],
    );
  }

  Widget _buildResultsArea(AppLang l) {
    final c = _chart;
    if (_loading) {
      return const Center(child: Padding(padding: EdgeInsets.all(40), child: CircularProgressIndicator()));
    }
    if (c == null) {
      return _card(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 48, horizontal: 20),
          child: Column(
            children: [
              const Text('☸', style: TextStyle(fontSize: 48, color: Color(0xFFF5C451))),
              const SizedBox(height: 12),
              Text(
                I18n.t(l, 'birthDetailsTitle'),
                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFFFDE68A)),
              ),
              const SizedBox(height: 8),
              Text(
                l == AppLang.si
                    ? 'වම් පස ඇති පෝරමයේ නම, උපන් දිනය (YYYY-MM-DD), උපන් වේලාව (HH:MM) සහ උපන් ස්ථානය ඇතුළත් කර "කේන්දරය සාදන්න" බොත්තම ඔබන්න.'
                    : l == AppLang.ta
                        ? 'பிறப்பு விவரங்களை உள்ளிட்டு "ஜாதகம் கணிக்கவும்" என்பதைக் கிளிக் செய்யவும்.'
                        : 'Enter Name, Date of Birth (YYYY-MM-DD), Time of Birth (HH:MM), and Place of Birth, then click Generate Horoscope.',
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 13.5, color: Color(0xFF94A3B8)),
              ),
            ],
          ),
        ),
      );
    }

    final lagnaRashi = I18n.rashis[c.lagna.rashiIdx];
    final moonRashi = I18n.rashis[c.planets['Moon']!.rashiIdx];
    final sunRashi = I18n.rashis[c.planets['Sun']!.rashiIdx];
    final moonNak = I18n.nakshatras[c.planets['Moon']!.nakIdx];
    final vara = I18n.varas[c.varaIdx];

    return Column(
      children: [
        _card(
          child: Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 10,
            runSpacing: 10,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: c.usedJpl ? const Color(0x2834D399) : const Color(0x28F5C451),
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(color: c.usedJpl ? const Color(0xFF34D399) : const Color(0xFFF5C451)),
                ),
                child: Text(
                  c.usedJpl
                      ? '🛰 ${I18n.t(l, 'dataSourceJpl')} (${c.jplLiveCount})'
                      : '📐 ${I18n.t(l, 'dataSourceFallback')}',
                  style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
                ),
              ),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  ElevatedButton.icon(
                    onPressed: _saveCurrentChart,
                    icon: const Icon(Icons.save, size: 16),
                    label: Text(I18n.t(l, 'saveChartBtn')),
                  ),
                  OutlinedButton.icon(
                    onPressed: _handlePdfDownload,
                    icon: Icon(_pdfUnlocked ? Icons.picture_as_pdf : Icons.lock_outline, size: 16),
                    label: Text('PDF (${_totalShares >= 10 && _pdfUnlocked ? "Unlocked" : "$_totalShares/10"})'),
                  ),
                ],
              ),
            ],
          ),
        ),
        _card(
          child: LayoutBuilder(
            builder: (context, constraints) {
              final twoCols = constraints.maxWidth >= 620;
              if (twoCols) {
                return Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('☸ ${I18n.t(l, 'lagnaChartTitle')}',
                              style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFFFDE68A))),
                          const SizedBox(height: 10),
                          KendaraChartWidget(chart: c, lang: l, isNavamsa: false),
                        ],
                      ),
                    ),
                    const SizedBox(width: 18),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('🔮 ${I18n.t(l, 'navamsaChartTitle')}',
                              style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFFFDE68A))),
                          const SizedBox(height: 10),
                          KendaraChartWidget(chart: c, lang: l, isNavamsa: true),
                        ],
                      ),
                    ),
                  ],
                );
              }
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('☸ ${I18n.t(l, 'lagnaChartTitle')}',
                      style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFFFDE68A))),
                  const SizedBox(height: 10),
                  KendaraChartWidget(chart: c, lang: l, isNavamsa: false),
                  const SizedBox(height: 18),
                  Text('🔮 ${I18n.t(l, 'navamsaChartTitle')}',
                      style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFFFDE68A))),
                  const SizedBox(height: 10),
                  KendaraChartWidget(chart: c, lang: l, isNavamsa: true),
                ],
              );
            },
          ),
        ),
        _card(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('🌙 ${I18n.t(l, 'panchangaTitle')}',
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFFFDE68A))),
              const SizedBox(height: 12),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: [
                  _infoTile(I18n.t(l, 'ascendant'), '${lagnaRashi[l.name]} (${c.lagna.degFormatted})'),
                  _infoTile(I18n.t(l, 'moonSign'), '${moonRashi[l.name]}'),
                  _infoTile(I18n.t(l, 'sunSign'), '${sunRashi[l.name]}'),
                  _infoTile(I18n.t(l, 'nakshatraPada'), '${moonNak[l.name]} - ${c.planets['Moon']!.pada}'),
                  _infoTile(I18n.t(l, 'vara'), '${vara[l.name]}'),
                  _infoTile(I18n.t(l, 'tithi'), c.tithi),
                  _infoTile(I18n.t(l, 'gana'), I18n.gana(l, moonNak['gana']!)),
                  _infoTile(I18n.t(l, 'nadi'), I18n.nadi(l, moonNak['nadi']!)),
                  _infoTile(I18n.t(l, 'yoni'), moonNak['yoni']!),
                  _infoTile(I18n.t(l, 'ayanamsaVal'), c.ayanamsa),
                  _infoTile(I18n.t(l, 'timezone'), c.tzNote.isNotEmpty ? c.tzNote : 'UTC +${c.tz}'),
                  _infoTile(I18n.t(l, 'utcTime'), c.utcTime),
                  _infoTile(I18n.t(l, 'currentDasha'), I18n.planetName(l, c.currentMaha.planet)),
                ],
              ),
            ],
          ),
        ),
        _card(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('🔭 ${I18n.t(l, 'planetsTitle')}',
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFFFDE68A))),
              const SizedBox(height: 10),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: DataTable(
                  columns: [
                    DataColumn(label: Text(I18n.t(l, 'colPlanet'))),
                    DataColumn(label: Text(I18n.t(l, 'colRashi'))),
                    DataColumn(label: Text(I18n.t(l, 'colDegree'))),
                    DataColumn(label: Text(I18n.t(l, 'colTropical'))),
                    DataColumn(label: Text(I18n.t(l, 'colNakshatra'))),
                    DataColumn(label: Text(I18n.t(l, 'colHouse'))),
                    DataColumn(label: Text(I18n.t(l, 'colStatus'))),
                  ],
                  rows: [c.lagna, ...c.planets.values].map((p) {
                    return DataRow(cells: [
                      DataCell(Text(I18n.planetName(l, p.name), style: const TextStyle(fontWeight: FontWeight.bold))),
                      DataCell(Text(I18n.rashis[p.rashiIdx][l.name]!)),
                      DataCell(Text(p.degFormatted)),
                      DataCell(Text(p.tropFormatted)),
                      DataCell(Text('${I18n.nakshatras[p.nakIdx][l.name]} (${p.pada})')),
                      DataCell(Text('${p.house}')),
                      DataCell(Text(p.isLagna
                          ? '—'
                          : '${I18n.t(l, p.dignity)} · ${p.retrograde ? I18n.t(l, 'retrograde') : I18n.t(l, 'direct')}')),
                    ]);
                  }).toList(),
                ),
              ),
            ],
          ),
        ),
        _card(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('⚡ ${I18n.t(l, 'yogasTitle')}',
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFFFDE68A))),
              const SizedBox(height: 10),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0x0FFFFFFF),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: c.kujaDosha ? const Color(0x73FB7185) : const Color(0x6634D399)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${c.kujaDosha ? '⚠' : '✔'} ${I18n.t(l, 'kujaDosha')} (${I18n.t(l, 'housePrefix')} ${c.marsHouse})',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: c.kujaDosha ? const Color(0xFFFDA4AF) : const Color(0xFF6EE7B7),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(I18n.t(l, c.kujaDosha ? 'kujaDoshaYes' : 'kujaDoshaNo')),
                  ],
                ),
              ),
              ...c.yogas.map((y) => Container(
                    width: double.infinity,
                    margin: const EdgeInsets.only(top: 8),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: const Color(0x0FFFFFFF),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text('✨ ${y[l]}'),
                  )),
            ],
          ),
        ),
        _buildGrahaDoshaRemediesCard(c, l),
        _card(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('⏳ ${I18n.t(l, 'dashaTitle')}',
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFFFDE68A))),
              const SizedBox(height: 10),
              ...c.dashas.map((d) {
                final isCur = d.planet == c.currentMaha.planet && d.start == c.currentMaha.start;
                return ExpansionTile(
                  initiallyExpanded: isCur,
                  title: Text(
                    '${isCur ? "▶ " : ""}${I18n.planetName(l, d.planet)} (${d.fullYears}y)',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: isCur ? const Color(0xFFFDE68A) : Colors.white,
                    ),
                  ),
                  subtitle: Text(
                    '${d.start.toIso8601String().substring(0, 10)} — ${d.end.toIso8601String().substring(0, 10)}',
                    style: const TextStyle(fontSize: 12, color: Color(0xFF94A3B8)),
                  ),
                  children: [
                    Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: d.antardashas.map((a) {
                          final isAntar = isCur && a.planet == c.currentAntar.planet && a.start == c.currentAntar.start;
                          return Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: isAntar ? const Color(0x2238BDF8) : const Color(0x33000000),
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(
                                  color: isAntar ? const Color(0xFF38BDF8) : const Color(0x14FFFFFF)),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(I18n.planetName(l, a.planet), style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                                Text(
                                  '${a.start.toIso8601String().substring(0, 10)} → ${a.end.toIso8601String().substring(0, 10)}',
                                  style: const TextStyle(fontSize: 10.5, color: Color(0xFF94A3B8)),
                                ),
                              ],
                            ),
                          );
                        }).toList(),
                      ),
                    )
                  ],
                );
              }),
            ],
          ),
        ),
        RajaYogaSection(
          chart: c,
          lang: l,
          userId: widget.user?.uid ?? 'guest',
          externalUnlocked: _rajaYogaUnlocked,
          onUnlocked: () => setState(() => _rajaYogaUnlocked = true),
        ),
        _card(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('📖 ${I18n.t(l, 'predictionsTitle')} (10 Pages)',
                  style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold, color: Color(0xFFFDE68A))),
              const SizedBox(height: 14),
              ...c.tenPageReport.map((page) => Container(
                    width: double.infinity,
                    margin: const EdgeInsets.only(bottom: 14),
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: const Color(0x0AFFFFFF),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: const Color(0x33F5C451)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                              decoration: BoxDecoration(
                                color: const Color(0xFFF5C451),
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Text(
                                '${page.pageNumber}/10',
                                style: const TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.bold,
                                  color: Color(0xFF090D1E),
                                ),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                page.title[l] ?? '',
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 14.5,
                                  color: Color(0xFFFDE68A),
                                ),
                              ),
                            ),
                          ],
                        ),
                        const Divider(color: Color(0x1FFFFFFF), height: 18),
                        Text(
                          page.body[l] ?? '',
                          style: const TextStyle(fontSize: 13.5, height: 1.6),
                        ),
                      ],
                    ),
                  )),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildGrahaDoshaRemediesCard(HoroscopeResult c, AppLang l) {
    final lagnaRashi = I18n.rashis[c.lagna.rashiIdx];
    final sat = c.planets['Saturn']!;
    final rahu = c.planets['Rahu']!;
    final ketu = c.planets['Ketu']!;
    final moon = c.planets['Moon']!;
    final mahaPlanet = c.currentMaha.planet;

    final satFromMoon = ((sat.rashiIdx - moon.rashiIdx + 12) % 12) + 1;
    final hasErashtaka = [12, 1, 2, 8].contains(satFromMoon);
    final gem = l == AppLang.si ? lagnaRashi['gemSi']! : l == AppLang.ta ? lagnaRashi['gemTa']! : lagnaRashi['gemEn']!;
    final col = l == AppLang.si ? lagnaRashi['colSi']! : l == AppLang.ta ? lagnaRashi['colTa']! : lagnaRashi['colEn']!;

    final itemsSi = <String>[
      if (c.kujaDosha)
        '🔴 කුජ දෝෂ පිළියම් (කුජ ${c.marsHouse} වන භාවයේ): සෑම අඟහරුවාදා දිනකම රතු මල්/රතු පහන් දල්වා බෝධි පූජා පවත්වන්න, කතරගම දෙවියන්ට පින් දෙන්න, සහ ඉවසීමෙන් කටයුතු කරන්න.'
      else
        '✅ කුජ දෝෂය නොමැත: නමුත් ශක්තිය වර්ධනයට අඟහරුවාදා පින්කම් කිරීම සුබයි.',
      if (hasErashtaka)
        '🪐 ශනි ඒරාෂ්ටක / අෂ්ටම අපල පිළියම් (ශනි චන්ද්‍රයාගෙන් $satFromMoon වන භාවයේ): සෑම සෙනසුරාදා දිනකම නුග හෝ බෝධියක් වටා නිල් මල්/තල තෙල් පහන් 7ක් දල්වන්න. කපුටන්ට හා දුගී මිනිසුන්ට ආහාර දන් දෙන්න.'
      else
        '🪐 සෙනසුරු ශාන්තිකර්මය: සෙනසුරාදා දිනවල වැඩිහිටියන්ට හා ආබාධිත අයට උපකාර කිරීම සුබදායකයි.',
      '🌑 රාහු / කේතු අපල පිළියම් (රාහු ${rahu.house}, කේතු ${ketu.house}): බදාදා හා සෙනසුරාදා රතන සූත්‍රය/කරණීය මෙත්ත සූත්‍රය ශ්‍රවණය කරන්න. විෂ්ණු දෙවියන්ට පින් දෙන්න.',
      '⏳ වර්තමාන ${I18n.planetName(AppLang.si, mahaPlanet)} මහා දශා ශාන්තිකර්මය: දිනපතා මෛත්‍රී භාවනාව, දෙමාපියන්ට ගෞරව කිරීම, සහ මාසිකව සංඝගත දක්ෂිණාවක් හෝ දන්දීමක් සිදු කරන්න.',
      '💎 සුබ රත්න & වර්ණ: "$gem" මැණික රන්/රිදී මුදුවකින් පැළඳීමත්, "$col" වර්ණ වැඩිපුර භාවිතා කිරීමත් (සුබ අංක: ${lagnaRashi['nums']}) ග්‍රහ අපල දුරු කරයි.',
    ];

    final itemsEn = <String>[
      if (c.kujaDosha)
        '🔴 Kuja Dosha Remedies (Mars in House ${c.marsHouse}): Offer red flowers & lamps on Tuesdays, practice patience, and engage in charity.'
      else
        '✅ No Kuja Dosha: Charitable acts on Tuesdays maintain vitality and courage.',
      if (hasErashtaka)
        '🪐 Saturn Transit / Erashtaka Remedy (House $satFromMoon from Moon): Light sesame-oil lamps on Saturdays, offer food to the needy, and maintain strict discipline.'
      else
        '🪐 Saturn Remedy: Help elders and practice patience on Saturdays for lasting stability.',
      '🌑 Rahu / Ketu Remedy (Rahu H${rahu.house}, Ketu H${ketu.house}): Listen to Pirith/mantras on Wednesdays and Saturdays and practice daily meditation.',
      '⏳ Current ${I18n.planetName(AppLang.en, mahaPlanet)} Dasha Remedy: Honor parents, practice compassion, and donate to charity once a month.',
      '💎 Lucky Gemstone & Colors: Wearing $gem and using $col (Lucky Numbers: ${lagnaRashi['nums']}) balances planetary energies.',
    ];

    final itemsTa = <String>[
      if (c.kujaDosha)
        '🔴 செவ்வாய் தோஷ பரிகாரம் (வீடு ${c.marsHouse}): செவ்வாய்க்கிழமைகளில் சிவப்பு மலர் அர்ச்சனை மற்றும் முருகன் வழிபாடு செய்யவும்.'
      else
        '✅ செவ்வாய் தோஷம் இல்லை: செவ்வாய் கிழமைகளில் தர்மம் செய்வது நன்று.',
      if (hasErashtaka)
        '🪐 சனி ஏழரை / அஷ்டம பரிகாரம் (ராசியிலிருந்து $satFromMoon-வது வீடு): சனிக்கிழமைகளில் எள் தீபம் ஏற்றி ஏழைகளுக்கு அன்னதானம் செய்யவும்.'
      else
        '🪐 சனி பரிகாரம்: சனிக்கிழமைகளில் பெரியோருக்கு உதவி செய்யவும்.',
      '🌑 ராகு / கேது பரிகாரம் (ராகு ${rahu.house}, கேது ${ketu.house}): புதன் மற்றும் சனிக்கிழமைகளில் தியானம் மற்றும் கோவில் வழிபாடு செய்யவும்.',
      '💎 அதிர்ஷ்ட ரத்தினம் & நிறம்: $gem மற்றும் $col (அதிர்ஷ்ட எண்கள்: ${lagnaRashi['nums']}).',
    ];

    final list = l == AppLang.si ? itemsSi : l == AppLang.ta ? itemsTa : itemsEn;

    return _card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Text('🛡️ ', style: TextStyle(fontSize: 18)),
              Expanded(
                child: Text(
                  l == AppLang.si
                      ? 'ග්‍රහ දෝෂ, අපල සහ නිවැරදි පිළියම්'
                      : l == AppLang.ta
                          ? 'கிரக தோஷங்கள் மற்றும் பரிகாரங்கள்'
                          : 'Graha Dosha, Apala & Personalized Remedies',
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFFFDE68A)),
                ),
              ),
              if (!_remediesUnlocked)
                const Icon(Icons.lock, color: Color(0xFFFB7185), size: 20)
              else
                const Icon(Icons.lock_open, color: Color(0xFF6EE7B7), size: 20),
            ],
          ),
          const SizedBox(height: 10),
          if (!_remediesUnlocked)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0x221877F2),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0x881877F2)),
              ),
              child: Column(
                children: [
                  Text(
                    l == AppLang.si
                        ? '🔒 ඔබේ කේන්දරයට අදාළ ග්‍රහ දෝෂ, අපල සහ නිවැරදි ශාන්තිකර්ම/පිළියම් සම්පූර්ණයෙන් බැලීමට Facebook Public Group එකක Share කරන්න.'
                        : l == AppLang.ta
                            ? '🔒 உங்கள் ஜாதக தோஷ பரிகாரங்களைப் பார்க்க Facebook Public Group இல் பகிரவும்.'
                            : '🔒 Share in a Facebook Public Group to unlock your personalized Graha Dosha & Apala remedies.',
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontSize: 13.5, height: 1.45),
                  ),
                  const SizedBox(height: 14),
                  ElevatedButton.icon(
                    onPressed: () {
                      final appUrl = Uri.encodeComponent(PlatformHelper.getCurrentUrl());
                      final quote = Uri.encodeComponent(
                        'Echo Lanka Horoscope - NASA JPL Vedic Astrology, Porondam & Apala Remedies!',
                      );
                      PlatformHelper.openUrl(
                        'https://www.facebook.com/sharer/sharer.php?u=$appUrl&quote=$quote',
                      );
                      setState(() => _remediesUnlocked = true);
                      PlatformHelper.setLocalStorage('echo_lanka_remedies_fb_unlocked', 'true');
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            l == AppLang.si
                                ? '✅ පිළියම් අගුළු හැරියා! දැන් ඔබේ සියලුම ග්‍රහ අපල පිළියම් බලන්න.'
                                : '✅ Remedies unlocked!',
                          ),
                        ),
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF1877F2),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 13),
                    ),
                    icon: const Icon(Icons.share, size: 18),
                    label: Text(
                      l == AppLang.si
                          ? 'Facebook Public Group එකක Share කර Unlock කරන්න'
                          : l == AppLang.ta
                              ? 'Facebook இல் பகிர்ந்து திறக்கவும்'
                              : 'Share on Facebook Public Group to Unlock',
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                    ),
                  ),
                ],
              ),
            )
          else
            Column(
              children: list
                  .map(
                    (item) => Container(
                      width: double.infinity,
                      margin: const EdgeInsets.only(bottom: 10),
                      padding: const EdgeInsets.all(13),
                      decoration: BoxDecoration(
                        color: const Color(0x0DFFFFFF),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: const Color(0x3334D399)),
                      ),
                      child: Text(item, style: const TextStyle(fontSize: 13.2, height: 1.5)),
                    ),
                  )
                  .toList(),
            ),
        ],
      ),
    );
  }

  void _handlePdfDownload() {
    if (_pdfUnlocked) {
      PlatformHelper.printPage();
      return;
    }
    final l = widget.lang;
    final appUrl = PlatformHelper.getCurrentUrl();
    final shareText = Uri.encodeComponent(
      'Echo Lanka Horoscope - NASA JPL Vedic Astrology & Marriage Porondam! Check yours: $appUrl',
    );
    final encodedUrl = Uri.encodeComponent(appUrl);

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) {
          void triggerShare(String platform, String url) {
            PlatformHelper.openUrl(url);
            setState(() {
              if (platform == 'wa') _waShares++;
              if (platform == 'fb') _fbShares++;
              if (platform == 'tt') _ttShares++;
              if (platform == 'x') _xShares++;
              if (platform == 'ig') _igShares++;
            });
            _saveShareCounts();
            setDialogState(() {});
          }

          Widget shareTile(String label, int count, int target, Color color, VoidCallback onTap) {
            final done = count >= target;
            return Container(
              margin: const EdgeInsets.only(bottom: 8),
              child: ElevatedButton(
                onPressed: onTap,
                style: ElevatedButton.styleFrom(
                  backgroundColor: done ? const Color(0x3334D399) : color.withValues(alpha: 0.2),
                  foregroundColor: Colors.white,
                  side: BorderSide(color: done ? const Color(0xFF34D399) : color),
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(label, style: const TextStyle(fontWeight: FontWeight.w600)),
                    Text(
                      target > 0 ? '${count.clamp(0, target)}/$target ${done ? "✔" : ""}' : '$count',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: done ? const Color(0xFF6EE7B7) : const Color(0xFFFDE68A),
                      ),
                    ),
                  ],
                ),
              ),
            );
          }

          return AlertDialog(
            backgroundColor: const Color(0xFF101730),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(18),
              side: const BorderSide(color: Color(0x47F5C451)),
            ),
            title: Text(
              '🔒 ${I18n.t(l, 'shareUnlockTitle')}',
              style: const TextStyle(color: Color(0xFFFDE68A), fontSize: 16.5, fontWeight: FontWeight.bold),
            ),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(I18n.t(l, 'shareUnlockDesc'), style: const TextStyle(fontSize: 12.5, color: Color(0xFF94A3B8))),
                  const SizedBox(height: 14),
                  shareTile(
                    I18n.t(l, 'shareWhatsApp'),
                    _waShares,
                    4,
                    const Color(0xFF25D366),
                    () => triggerShare('wa', 'https://wa.me/?text=$shareText'),
                  ),
                  shareTile(
                    I18n.t(l, 'shareFacebook'),
                    _fbShares,
                    3,
                    const Color(0xFF1877F2),
                    () => triggerShare('fb', 'https://www.facebook.com/sharer/sharer.php?u=$encodedUrl'),
                  ),
                  shareTile(
                    I18n.t(l, 'shareTikTok'),
                    _ttShares,
                    3,
                    const Color(0xFFEE1D52),
                    () => triggerShare('tt', 'https://www.tiktok.com/'),
                  ),
                  shareTile(
                    I18n.t(l, 'shareX'),
                    _xShares,
                    0,
                    const Color(0xFF38BDF8),
                    () => triggerShare('x', 'https://twitter.com/intent/tweet?text=$shareText'),
                  ),
                  shareTile(
                    I18n.t(l, 'shareInstagram'),
                    _igShares,
                    0,
                    const Color(0xFFE1306C),
                    () => triggerShare('ig', 'https://www.instagram.com/'),
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(ctx).pop(),
                child: Text(I18n.t(l, 'closeBtn')),
              ),
              ElevatedButton.icon(
                onPressed: _pdfUnlocked
                    ? () {
                        Navigator.of(ctx).pop();
                        PlatformHelper.printPage();
                      }
                    : null,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFF5C451),
                  foregroundColor: const Color(0xFF090D1E),
                ),
                icon: const Icon(Icons.picture_as_pdf, size: 16),
                label: Text(I18n.t(l, 'downloadPdfNow')),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildModeTabs(AppLang l) {
    Widget tabBtn(int idx, IconData icon, String label) {
      final active = _activeTab == idx;
      return ElevatedButton.icon(
        onPressed: () {
          setState(() => _activeTab = idx);
          if (idx == 1 && _porondam == null) _checkPorondam();
        },
        style: ElevatedButton.styleFrom(
          backgroundColor: active ? const Color(0xFFF5C451) : const Color(0xD1101730),
          foregroundColor: active ? const Color(0xFF090D1E) : const Color(0xFFFDE68A),
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
            side: const BorderSide(color: Color(0x47F5C451)),
          ),
        ),
        icon: Icon(icon, size: 18),
        label: Text(label, style: const TextStyle(fontWeight: FontWeight.bold)),
      );
    }

    return Wrap(
      spacing: 12,
      runSpacing: 10,
      children: [
        tabBtn(0, Icons.auto_awesome, I18n.t(l, 'tabKendara')),
        tabBtn(1, Icons.favorite, I18n.t(l, 'tabPorondam')),
        tabBtn(2, Icons.event_available, I18n.t(l, 'tabMuhurtha')),
      ],
    );
  }

  Widget _buildMuhurthaView(AppLang l) {
    final events = {
      'house': l == AppLang.si
          ? 'නිවසක් තැනීම / අත්තිවාරම් දැමීම / ගෙවැදීම'
          : l == AppLang.ta
              ? 'வீடு கட்டுதல் / அடிக்கல் / புதுமனை புகுதல்'
              : 'House Construction / Foundation / Housewarming',
      'marriage': l == AppLang.si
          ? 'විවාහ මංගල්‍යය / පෝරුවේ චාරිත්‍ර'
          : l == AppLang.ta
              ? 'திருமணம் / சுப முகூர்த்தம்'
              : 'Marriage / Poruwa Ceremony',
      'business': l == AppLang.si
          ? 'නව ව්‍යාපාර ආරම්භය / ගිවිසුම්'
          : l == AppLang.ta
              ? 'புதிய தொழில் தொடக்கம்'
              : 'New Business Opening / Signing',
      'vehicle': l == AppLang.si
          ? 'වාහන මිලදී ගැනීම / දුර ගමන්'
          : l == AppLang.ta
              ? 'வாகனம் வாங்குதல் / பயணம்'
              : 'Vehicle Purchase / Auspicious Travel',
      'education': l == AppLang.si
          ? 'අධ්‍යාපන ආරම්භය / අකුරු කියවීම'
          : l == AppLang.ta
              ? 'கல்வி தொடக்கம் / ஏடு தொடக்கல்'
              : 'Education Start / Akuru Kiyawima',
    };

    return Column(
      children: [
        _card(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('🗓 ${I18n.t(l, 'muhurthaTitle')}',
                  style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold, color: Color(0xFFFDE68A))),
              const SizedBox(height: 14),
              Text(I18n.t(l, 'eventType'), style: const TextStyle(fontSize: 12, color: Color(0xFF94A3B8))),
              const SizedBox(height: 6),
              DropdownButtonFormField<String>(
                initialValue: _muhurthaEvent,
                dropdownColor: const Color(0xFF131C3D),
                decoration: InputDecoration(
                  filled: true,
                  fillColor: const Color(0xBF070B19),
                  isDense: true,
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                ),
                items: events.entries
                    .map((e) => DropdownMenuItem(value: e.key, child: Text(e.value, style: const TextStyle(fontSize: 13))))
                    .toList(),
                onChanged: (v) {
                  if (v != null) setState(() => _muhurthaEvent = v);
                },
              ),
              const SizedBox(height: 10),
              _field(
                l == AppLang.si
                    ? 'නැතහොත් ඔබේ සුබ කාරණාව මෙහි ටයිප් කරන්න (විකල්ප)'
                    : l == AppLang.ta
                        ? 'அல்லது உங்கள் சுப காரியத்தை இங்கே தட்டச்சு செய்க'
                        : 'Or type your custom auspicious purpose (optional)',
                _mCustomEventCtrl,
              ),
              const SizedBox(height: 12),
              LayoutBuilder(
                builder: (context, constraints) {
                  final wide = constraints.maxWidth >= 650;
                  final fields1 = [
                    Expanded(child: _field(I18n.t(l, 'fullName'), _mNameCtrl)),
                    const SizedBox(width: 10),
                    Expanded(child: _field('${I18n.t(l, 'dob')} (YYYY-MM-DD)', _mDobCtrl)),
                    const SizedBox(width: 10),
                    Expanded(child: _field('${I18n.t(l, 'tob')} (HH:MM)', _mTobCtrl)),
                  ];
                  final fields2 = [
                    Expanded(
                      child: PlaceSearchField(
                        lang: l,
                        label: I18n.t(l, 'placeOfBirth'),
                        placeCtrl: _mPlaceCtrl,
                        latCtrl: _mLatCtrl,
                        lonCtrl: _mLonCtrl,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(child: _field(I18n.t(l, 'targetStartDate'), _mStartCtrl)),
                  ];
                  if (wide) {
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(children: fields1),
                        const SizedBox(height: 10),
                        Row(crossAxisAlignment: CrossAxisAlignment.start, children: fields2),
                      ],
                    );
                  }
                  return Column(
                    children: [
                      _field(I18n.t(l, 'fullName'), _mNameCtrl),
                      const SizedBox(height: 8),
                      Row(children: [
                        Expanded(child: _field(I18n.t(l, 'dob'), _mDobCtrl)),
                        const SizedBox(width: 8),
                        Expanded(child: _field(I18n.t(l, 'tob'), _mTobCtrl)),
                      ]),
                      const SizedBox(height: 8),
                      PlaceSearchField(
                        lang: l,
                        label: I18n.t(l, 'placeOfBirth'),
                        placeCtrl: _mPlaceCtrl,
                        latCtrl: _mLatCtrl,
                        lonCtrl: _mLonCtrl,
                      ),
                      const SizedBox(height: 8),
                      _field(I18n.t(l, 'targetStartDate'), _mStartCtrl),
                    ],
                  );
                },
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: _findMuhurthas,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFF5C451),
                    foregroundColor: const Color(0xFF090D1E),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                  icon: const Icon(Icons.event_available),
                  label: Text(I18n.t(l, 'findMuhurthaBtn'), style: const TextStyle(fontWeight: FontWeight.bold)),
                ),
              ),
            ],
          ),
        ),
        if (_muhurthas.isNotEmpty)
          _card(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _mCustomEventCtrl.text.trim().isNotEmpty
                      ? '✨ ${I18n.t(l, 'bestMuhurthaTimes')} — ${_mCustomEventCtrl.text.trim()}'
                      : '✨ ${I18n.t(l, 'bestMuhurthaTimes')}',
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFFFDE68A)),
                ),
                const SizedBox(height: 4),
                Text(I18n.t(l, 'avoidRahu'), style: const TextStyle(fontSize: 12, color: Color(0xFF6EE7B7))),
                const SizedBox(height: 14),
                ..._muhurthas.map((m) => Container(
                      margin: const EdgeInsets.only(bottom: 10),
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: const Color(0x0AFFFFFF),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: const Color(0x44F5C451)),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                '${m.dateStr} · ${I18n.varas[m.varaIdx][l.name]}',
                                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14.5, color: Color(0xFFFDE68A)),
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                                decoration: BoxDecoration(
                                  color: const Color(0x3334D399),
                                  borderRadius: BorderRadius.circular(999),
                                ),
                                child: Text('${m.score}%', style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF6EE7B7))),
                              ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          Text(
                            '⏰ ${m.bestTimeWindow}  |  🧭 ${m.direction[l]}  |  ⚠ ${I18n.t(l, 'todayRahuKalaya')}: ${m.rahuKalaya}',
                            style: const TextStyle(fontSize: 12.5, color: Color(0xFF38BDF8), fontWeight: FontWeight.w600),
                          ),
                          const SizedBox(height: 6),
                          Text(m.guidance[l] ?? '', style: const TextStyle(fontSize: 13, height: 1.45)),
                        ],
                      ),
                    )),
              ],
            ),
          ),
      ],
    );
  }

  Widget _buildPorondamView(AppLang l) {
    final p = _porondam;
    return Column(
      children: [
        _card(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('💍 ${I18n.t(l, 'porondamTitle')}',
                  style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold, color: Color(0xFFFDE68A))),
              const SizedBox(height: 16),
              LayoutBuilder(
                builder: (context, constraints) {
                  final twoCols = constraints.maxWidth >= 700;
                  final groomBox = Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('🤵 ${I18n.t(l, 'groomDetails')}',
                          style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF38BDF8))),
                      const SizedBox(height: 10),
                      _field(I18n.t(l, 'fullName'), _gNameCtrl),
                      const SizedBox(height: 8),
                      Row(children: [
                        Expanded(child: _field(I18n.t(l, 'dob'), _gDobCtrl)),
                        const SizedBox(width: 8),
                        Expanded(child: _field(I18n.t(l, 'tob'), _gTobCtrl)),
                      ]),
                      const SizedBox(height: 8),
                      Row(children: [
                        Expanded(child: _field(I18n.t(l, 'latitude'), _gLatCtrl)),
                        const SizedBox(width: 8),
                        Expanded(child: _field(I18n.t(l, 'longitude'), _gLonCtrl)),
                      ]),
                    ],
                  );
                  final brideBox = Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('👰 ${I18n.t(l, 'brideDetails')}',
                          style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFFFB7185))),
                      const SizedBox(height: 10),
                      _field(I18n.t(l, 'fullName'), _bNameCtrl),
                      const SizedBox(height: 8),
                      Row(children: [
                        Expanded(child: _field(I18n.t(l, 'dob'), _bDobCtrl)),
                        const SizedBox(width: 8),
                        Expanded(child: _field(I18n.t(l, 'tob'), _bTobCtrl)),
                      ]),
                      const SizedBox(height: 8),
                      Row(children: [
                        Expanded(child: _field(I18n.t(l, 'latitude'), _bLatCtrl)),
                        const SizedBox(width: 8),
                        Expanded(child: _field(I18n.t(l, 'longitude'), _bLonCtrl)),
                      ]),
                    ],
                  );
                  if (twoCols) {
                    return Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(child: groomBox),
                        const SizedBox(width: 24),
                        Expanded(child: brideBox),
                      ],
                    );
                  }
                  return Column(children: [groomBox, const SizedBox(height: 20), brideBox]);
                },
              ),
              const SizedBox(height: 18),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: _porondamLoading ? null : _checkPorondam,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFF5C451),
                    foregroundColor: const Color(0xFF090D1E),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                  icon: const Icon(Icons.favorite),
                  label: Text(
                    _porondamLoading ? I18n.t(l, 'calculating') : I18n.t(l, 'checkPorondamBtn'),
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
              ),
            ],
          ),
        ),
        if (p != null) ...[
          _card(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(I18n.t(l, 'porondamScore'),
                        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFFFDE68A))),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF5C451),
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        '${p.totalScore.toStringAsFixed(1)} / ${p.maxScore.toInt()}',
                        style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF090D1E), fontSize: 15),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Text(p.verdict[l] ?? '', style: const TextStyle(fontSize: 14.5, fontWeight: FontWeight.w600, color: Color(0xFF6EE7B7))),
                const SizedBox(height: 14),
                ...p.items.map((item) => Container(
                      margin: const EdgeInsets.only(bottom: 8),
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: const Color(0x0AFFFFFF),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: item.passed ? const Color(0x4434D399) : const Color(0x44FB7185)),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(item.title[l] ?? '', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13.5)),
                                const SizedBox(height: 3),
                                Text(item.detail[l] ?? '', style: const TextStyle(fontSize: 12.5, color: Color(0xFF94A3B8))),
                              ],
                            ),
                          ),
                          Text(
                            '${item.score}/${item.maxScore.toInt()}',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: item.passed ? const Color(0xFF6EE7B7) : const Color(0xFFFDA4AF),
                            ),
                          ),
                        ],
                      ),
                    )),
              ],
            ),
          ),
          _card(
            child: LayoutBuilder(
              builder: (context, constraints) {
                final twoCols = constraints.maxWidth >= 620;
                final gChart = Column(
                  children: [
                    Text('🤵 ${p.groom.name} (${p.groom.tzNote})', style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF38BDF8))),
                    const SizedBox(height: 8),
                    KendaraChartWidget(chart: p.groom, lang: l),
                  ],
                );
                final bChart = Column(
                  children: [
                    Text('👰 ${p.bride.name} (${p.bride.tzNote})', style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFFFB7185))),
                    const SizedBox(height: 8),
                    KendaraChartWidget(chart: p.bride, lang: l),
                  ],
                );
                if (twoCols) {
                  return Row(children: [Expanded(child: gChart), const SizedBox(width: 18), Expanded(child: bChart)]);
                }
                return Column(children: [gChart, const SizedBox(height: 18), bChart]);
              },
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildVideoAdPopup({
    required AppLang l,
    required int adIndex,
    required double width,
    required double height,
    required VoidCallback onNext,
    required VoidCallback onSkip,
  }) {
    return Material(
      color: Colors.transparent,
      child: Container(
        width: width,
        height: height,
        decoration: BoxDecoration(
          color: const Color(0xFF090D1E),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: const Color(0xFFF5C451), width: 1.5),
          boxShadow: const [BoxShadow(color: Colors.black87, blurRadius: 20)],
        ),
        child: Stack(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: AdVideoPlayer(
                key: ValueKey('ad_$adIndex'),
                videoSrc: 'ads/ad$adIndex.mp4',
              ),
            ),
            Positioned(
              top: 6,
              left: 6,
              child: InkWell(
                onTap: onNext,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.black87,
                    borderRadius: BorderRadius.circular(999),
                    border: Border.all(color: const Color(0x55F5C451)),
                  ),
                  child: Text(
                    'Ad $adIndex/6 ⏭',
                    style: const TextStyle(color: Color(0xFFFDE68A), fontSize: 10.5, fontWeight: FontWeight.bold),
                  ),
                ),
              ),
            ),
            Positioned(
              top: 6,
              right: 6,
              child: InkWell(
                onTap: onSkip,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: const Color(0xD9FB7185),
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    l == AppLang.si ? 'ස්කිප් ✕' : l == AppLang.ta ? 'தவிர் ✕' : 'Skip ✕',
                    style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRatingCard(AppLang l) {
    return _card(
      child: Column(
        children: [
          Text('⭐ ${I18n.t(l, 'rateAppTitle')}',
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFFFDE68A))),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(5, (idx) {
              final starNum = idx + 1;
              return IconButton(
                iconSize: 34,
                onPressed: () => setState(() => _selectedStars = starNum),
                icon: Icon(
                  starNum <= _selectedStars ? Icons.star : Icons.star_border,
                  color: const Color(0xFFF5C451),
                ),
              );
            }),
          ),
          const SizedBox(height: 10),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: TextField(
              controller: _ratingCommentCtrl,
              decoration: InputDecoration(
                hintText: I18n.t(l, 'ratingCommentHint'),
                filled: true,
                fillColor: const Color(0xBF070B19),
                isDense: true,
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
              ),
            ),
          ),
          const SizedBox(height: 12),
          ElevatedButton.icon(
            onPressed: _submitRating,
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFF5C451),
              foregroundColor: const Color(0xFF090D1E),
            ),
            icon: const Icon(Icons.thumb_up, size: 16),
            label: Text(I18n.t(l, 'submitRating'), style: const TextStyle(fontWeight: FontWeight.bold)),
          ),
          if (_ratingSubmitted) ...[
            const SizedBox(height: 8),
            Text(
              '${I18n.t(l, 'rateThankYou')} ($_selectedStars/5 ★)',
              style: const TextStyle(color: Color(0xFF6EE7B7), fontWeight: FontWeight.w600),
            ),
          ],
        ],
      ),
    );
  }

  Widget _infoTile(String label, String val) {
    return Container(
      width: 195,
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: const Color(0x0AFFFFFF),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0x14FFFFFF)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: const TextStyle(fontSize: 11, color: Color(0xFF94A3B8))),
          const SizedBox(height: 2),
          Text(val, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}

class _RatingSummaryWidget extends StatefulWidget {
  final AppLang lang;
  const _RatingSummaryWidget({required this.lang});

  @override
  State<_RatingSummaryWidget> createState() => _RatingSummaryWidgetState();
}

class _RatingSummaryWidgetState extends State<_RatingSummaryWidget> {
  Map<int, int> _counts = {5: 0, 4: 0, 3: 0, 2: 0, 1: 0};
  List<Map<String, dynamic>> _reviews = [];

  @override
  void initState() {
    super.initState();
    _loadRatings();
  }

  Future<void> _loadRatings() async {
    final counts = {5: 0, 4: 0, 3: 0, 2: 0, 1: 0};
    final reviews = <Map<String, dynamic>>[];
    bool loadedCloud = false;
    try {
      final snap = await FirebaseFirestore.instance
          .collection('ratings')
          .orderBy('createdAt', descending: true)
          .limit(50)
          .get()
          .timeout(const Duration(seconds: 5));
      for (final doc in snap.docs) {
        final d = doc.data();
        final s = (d['stars'] as num?)?.toInt() ?? 5;
        if (counts.containsKey(s)) counts[s] = counts[s]! + 1;
        reviews.add(d);
      }
      loadedCloud = snap.docs.isNotEmpty;
    } catch (_) {}

    if (!loadedCloud) {
      try {
        final raw = PlatformHelper.getLocalStorage('echo_lanka_local_ratings');
        if (raw != null) {
          final list = jsonDecode(raw) as List<dynamic>;
          for (final item in list) {
            final m = Map<String, dynamic>.from(item as Map);
            final s = (m['stars'] as num?)?.toInt() ?? 5;
            if (counts.containsKey(s)) counts[s] = counts[s]! + 1;
            reviews.add(m);
          }
        }
      } catch (_) {}
    }

    if (mounted) {
      setState(() {
        _counts = counts;
        _reviews = reviews;
      });
    }
  }

  void _showReviewsDialog(AppLang l) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF101730),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: const BorderSide(color: Color(0x47F5C451)),
        ),
        title: Text('💬 ${I18n.t(l, 'userReviewsTitle')}',
            style: const TextStyle(color: Color(0xFFFDE68A), fontSize: 16, fontWeight: FontWeight.bold)),
        content: SizedBox(
          width: 460,
          height: 380,
          child: _reviews.isEmpty
              ? Center(
                  child: Text(
                    l == AppLang.si ? 'තවම අදහස් ලියා නැත.' : 'No reviews yet.',
                    style: const TextStyle(color: Color(0xFF94A3B8)),
                  ),
                )
              : ListView.builder(
                  itemCount: _reviews.length,
                  itemBuilder: (_, i) {
                    final r = _reviews[i];
                    final stars = (r['stars'] as num?)?.toInt() ?? 5;
                    final comment = '${r['comment'] ?? ''}'.trim();
                    return Container(
                      margin: const EdgeInsets.only(bottom: 10),
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: const Color(0x0DFFFFFF),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: const Color(0x22F5C451)),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text('${r['userName'] ?? 'User'}',
                                  style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFFFDE68A), fontSize: 13)),
                              Text('★' * stars, style: const TextStyle(color: Color(0xFFF5C451), fontSize: 13)),
                            ],
                          ),
                          if (comment.isNotEmpty) ...[
                            const SizedBox(height: 5),
                            Text(comment, style: const TextStyle(fontSize: 12.8)),
                          ],
                        ],
                      ),
                    );
                  },
                ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.of(ctx).pop(), child: Text(I18n.t(l, 'closeBtn'))),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = widget.lang;
    final total = _counts.values.fold<int>(0, (a, b) => a + b);
    final weighted = _counts.entries.fold<int>(0, (acc, e) => acc + e.key * e.value);
    final avg = total > 0 ? (weighted / total) : 0.0;
    final maxCount = _counts.values.fold<int>(1, (a, b) => a > b ? a : b);

    const barColors = {
      5: Color(0xFF137333),
      4: Color(0xFF689F38),
      3: Color(0xFFFDD835),
      2: Color(0xFFFB8C00),
      1: Color(0xFFF4511E),
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: const Color(0x55070B19),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0x1FFFFFFF)),
      ),
      child: Column(
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Text(
                        avg.toStringAsFixed(1),
                        style: const TextStyle(
                          fontSize: 38,
                          fontWeight: FontWeight.w400,
                          color: Colors.white,
                          height: 1.0,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: List.generate(5, (i) {
                              final starVal = i + 1;
                              IconData icon;
                              if (avg >= starVal) {
                                icon = Icons.star;
                              } else if (avg >= starVal - 0.5) {
                                icon = Icons.star_half;
                              } else {
                                icon = Icons.star_border;
                              }
                              return Icon(icon, size: 14, color: const Color(0xFFF5C451));
                            }),
                          ),
                          const SizedBox(height: 3),
                          Row(
                            children: [
                              Text('$total', style: const TextStyle(fontSize: 12, color: Color(0xFF94A3B8))),
                              const SizedBox(width: 4),
                              const Icon(Icons.person, size: 13, color: Color(0xFF94A3B8)),
                            ],
                          ),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  children: [5, 4, 3, 2, 1].map((star) {
                    final count = _counts[star] ?? 0;
                    final frac = total > 0 ? (count / maxCount) : 0.0;
                    return Padding(
                      padding: const EdgeInsets.symmetric(vertical: 2),
                      child: Align(
                        alignment: Alignment.centerLeft,
                        child: FractionallySizedBox(
                          widthFactor: frac.clamp(0.04, 1.0),
                          child: Container(
                            height: 8,
                            decoration: BoxDecoration(
                              color: barColors[star],
                              borderRadius: BorderRadius.circular(2),
                            ),
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: () => _showReviewsDialog(l),
              style: OutlinedButton.styleFrom(
                foregroundColor: const Color(0xFFFDE68A),
                side: const BorderSide(color: Color(0x44F5C451)),
                padding: const EdgeInsets.symmetric(vertical: 8),
              ),
              icon: const Icon(Icons.reviews, size: 16),
              label: Text(I18n.t(l, 'viewReviewsBtn'), style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600)),
            ),
          ),
        ],
      ),
    );
  }
}

class _LiveAppStatsRow extends StatefulWidget {
  final AppLang lang;
  const _LiveAppStatsRow({required this.lang});

  @override
  State<_LiveAppStatsRow> createState() => _LiveAppStatsRowState();
}

class _LiveAppStatsRowState extends State<_LiveAppStatsRow> {
  int _downloads = 0;
  int _users = 0;
  int _charts = 0;

  @override
  void initState() {
    super.initState();
    _loadStats();
  }

  Future<void> _loadStats() async {
    try {
      final statDoc = await FirebaseFirestore.instance.collection('stats').doc('app').get().timeout(const Duration(seconds: 5));
      if (statDoc.exists) {
        final d = statDoc.data()!;
        _downloads = (d['androidDownloads'] as num?)?.toInt() ?? 0;
        _charts = (d['horoscopesGenerated'] as num?)?.toInt() ?? 0;
      }
      final usersAgg = await FirebaseFirestore.instance.collection('users').count().get().timeout(const Duration(seconds: 5));
      _users = usersAgg.count ?? 0;
      if (mounted) setState(() {});
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    final l = widget.lang;
    Widget statBox(IconData icon, String label, int val, Color col) => Expanded(
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
            decoration: BoxDecoration(
              color: const Color(0x55070B19),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: col.withValues(alpha: 0.35)),
            ),
            child: Column(
              children: [
                Icon(icon, size: 18, color: col),
                const SizedBox(height: 4),
                Text('$val', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: col)),
                const SizedBox(height: 2),
                Text(label, textAlign: TextAlign.center, style: const TextStyle(fontSize: 10.5, color: Color(0xFF94A3B8))),
              ],
            ),
          ),
        );

    return Row(
      children: [
        statBox(Icons.android, I18n.t(l, 'statDownloads'), _downloads, const Color(0xFF34D399)),
        const SizedBox(width: 8),
        statBox(Icons.people, I18n.t(l, 'statUsers'), _users, const Color(0xFF38BDF8)),
        const SizedBox(width: 8),
        statBox(Icons.auto_awesome, I18n.t(l, 'statCharts'), _charts, const Color(0xFFF5C451)),
      ],
    );
  }
}

class _LegalLinksRow extends StatelessWidget {
  final AppLang lang;
  const _LegalLinksRow({required this.lang});

  @override
  Widget build(BuildContext context) {
    return Wrap(
      alignment: WrapAlignment.center,
      spacing: 12,
      runSpacing: 6,
      children: [
        TextButton(
          onPressed: () => showLegalPolicyDialog(context, lang, 'terms'),
          child: Text(I18n.t(lang, 'legalTerms'), style: const TextStyle(fontSize: 12, color: Color(0xFF94A3B8))),
        ),
        TextButton(
          onPressed: () => showLegalPolicyDialog(context, lang, 'privacy'),
          child: Text(I18n.t(lang, 'legalPrivacy'), style: const TextStyle(fontSize: 12, color: Color(0xFF94A3B8))),
        ),
        TextButton(
          onPressed: () => showLegalPolicyDialog(context, lang, 'refund'),
          child: Text(I18n.t(lang, 'legalRefund'), style: const TextStyle(fontSize: 12, color: Color(0xFF94A3B8))),
        ),
      ],
    );
  }
}

class _LangSwitcher extends StatelessWidget {
  final AppLang lang;
  final ValueChanged<AppLang> onChanged;

  const _LangSwitcher({required this.lang, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: const Color(0x0FFFFFFF),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0x1FFFFFFF)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _btn(AppLang.si, 'සිංහල'),
          _btn(AppLang.en, 'English'),
          _btn(AppLang.ta, 'தமிழ்'),
        ],
      ),
    );
  }

  Widget _btn(AppLang target, String label) {
    final active = lang == target;
    return GestureDetector(
      onTap: () => onChanged(target),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
        decoration: BoxDecoration(
          color: active ? const Color(0xFFF5C451) : Colors.transparent,
          borderRadius: BorderRadius.circular(7),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12.5,
            fontWeight: FontWeight.w600,
            color: active ? const Color(0xFF0B1022) : const Color(0xFF94A3B8),
          ),
        ),
      ),
    );
  }
}

class _RajaYogaZoomBanner extends StatefulWidget {
  final AppLang lang;
  final bool unlocked;
  final VoidCallback onTap;

  const _RajaYogaZoomBanner({
    required this.lang,
    required this.unlocked,
    required this.onTap,
  });

  @override
  State<_RajaYogaZoomBanner> createState() => _RajaYogaZoomBannerState();
}

class _RajaYogaZoomBannerState extends State<_RajaYogaZoomBanner>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  late final Animation<double> _scale;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1100),
    )..repeat(reverse: true);
    _scale = Tween<double>(begin: 0.96, end: 1.035).animate(
      CurvedAnimation(parent: _ctrl, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = widget.lang;
    final label = widget.unlocked
        ? (l == AppLang.si
            ? '👑 ඔබේ රාජයෝග සම්පූර්ණ විග්‍රහය බලන්න ✔'
            : l == AppLang.ta
                ? '👑 உங்கள் ராஜயோக முழு விளக்கத்தைப் பார்க்கவும் ✔'
                : '👑 View Your Unlocked Raja Yoga Report ✔')
        : (l == AppLang.si
            ? '👑 ඔබේ කේන්දරයේ රාජයෝග බලන්න — රු. 400.00 (Pay & Unlock)'
            : l == AppLang.ta
                ? '👑 உங்கள் ராஜயோகங்களைப் பார்க்கவும் — ரூ. 400.00'
                : '👑 Discover Your Raja Yogas — Rs. 400.00 (Pay & Unlock)');

    return Center(
      child: ScaleTransition(
        scale: _scale,
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: widget.onTap,
            borderRadius: BorderRadius.circular(999),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 12),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFFFDE68A), Color(0xFFF5C451), Color(0xFFD97706)],
                ),
                borderRadius: BorderRadius.circular(999),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x66F5C451),
                    blurRadius: 18,
                    spreadRadius: 1,
                  ),
                ],
                border: Border.all(color: const Color(0xFFFFFBEB), width: 1.2),
              ),
              child: Text(
                label,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: Color(0xFF090D1E),
                  fontWeight: FontWeight.w800,
                  fontSize: 13.5,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
