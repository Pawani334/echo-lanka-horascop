import 'dart:async';
import 'dart:convert';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

import 'ad_video_widget.dart';
import 'astrology_engine.dart';
import 'community_chat.dart';
import 'extra_views.dart';
import 'firebase_options.dart';
import 'i18n.dart';
import 'kendara_chart.dart';
import 'platform_helper.dart';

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

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Echo Lanka Horascop',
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
              onLangChange: (l) => setState(() => _lang = l),
              onGuestContinue: () => setState(() => _guestMode = true),
            );
          }
          return HoroscopeHomeScreen(
            lang: _lang,
            user: user,
            onLangChange: (l) => setState(() => _lang = l),
            onSignOut: () async {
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
  final ValueChanged<AppLang> onLangChange;
  final VoidCallback onGuestContinue;

  const LoginGateScreen({
    super.key,
    required this.lang,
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

  static const int _currentAppVersionCode = 4;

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
      final uri = Uri.parse('https://pawani334.github.io/echo-lanka-horascop/version.json');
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
        await FirebaseAuth.instance.signInWithProvider(GoogleAuthProvider());
      }
    } catch (e) {
      setState(() => _error = e.toString());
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
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: RadialGradient(
            center: Alignment(-0.5, -0.7),
            radius: 1.4,
            colors: [Color(0xFF172047), Color(0xFF070B19), Color(0xFF04060F)],
          ),
        ),
        child: Stack(
          children: [
            Center(
              child: SingleChildScrollView(
                padding: EdgeInsets.fromLTRB(24, kIsWeb ? 72 : 24, 24, 24),
                child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 460),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 34),
                decoration: BoxDecoration(
                  color: const Color(0xD1101730),
                  borderRadius: BorderRadius.circular(22),
                  border: Border.all(color: const Color(0x47F5C451)),
                  boxShadow: const [BoxShadow(color: Colors.black54, blurRadius: 40)],
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _LangSwitcher(lang: l, onChanged: widget.onLangChange),
                    const SizedBox(height: 22),
                    Container(
                      width: 72,
                      height: 72,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(20),
                        gradient: const LinearGradient(
                          colors: [Color(0xFFF5C451), Color(0xFFD97706)],
                        ),
                      ),
                      child: const Center(
                        child: Text('☸', style: TextStyle(fontSize: 36, color: Color(0xFF090D1E))),
                      ),
                    ),
                    const SizedBox(height: 18),
                    Text(
                      I18n.t(l, 'loginWelcomeTitle'),
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFFFDE68A),
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      I18n.t(l, 'loginWelcomeDesc'),
                      textAlign: TextAlign.center,
                      style: const TextStyle(fontSize: 13.5, color: Color(0xFF94A3B8)),
                    ),
                    const SizedBox(height: 16),
                    // Animated Astrological Date, Time, Rahu Kalaya & Subha Hora
                    _buildAstroClockCard(l),
                    const SizedBox(height: 12),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: () => _showDailyLagnaDialog(l),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0x28F5C451),
                          foregroundColor: const Color(0xFFFDE68A),
                          side: const BorderSide(color: Color(0x88F5C451)),
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                        ),
                        icon: const Icon(Icons.auto_awesome, size: 18),
                        label: Text(
                          I18n.t(l, 'dailyLagnaBtn'),
                          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13.5),
                        ),
                      ),
                    ),
                    const SizedBox(height: 18),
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
                            ? const SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(strokeWidth: 2),
                              )
                            : const Icon(Icons.login, color: Color(0xFF4285F4)),
                        label: Text(
                          I18n.t(l, 'signInGoogle'),
                          style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
                        ),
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
                    const SizedBox(height: 22),
                    const Divider(color: Color(0x1FFFFFFF)),
                    const SizedBox(height: 14),
                    const _RatingSummaryWidget(),
                  ],
                ),
              ),
            ),
          ),
        ),
            if (kIsWeb)
              Positioned(
                top: 16,
                right: 16,
              child: SafeArea(
                child: ElevatedButton.icon(
                  onPressed: () => PlatformHelper.openUrl('downloads/echo-lanka-horascop.apk'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF137333),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(999)),
                    elevation: 6,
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
              ),
            ),
          ],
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
  final ValueChanged<AppLang> onLangChange;
  final VoidCallback onSignOut;

  const HoroscopeHomeScreen({
    super.key,
    required this.lang,
    required this.user,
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
  bool _locationDetected = false; // tracks whether auto-location already ran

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

  String get _storageKey => 'echo_lanka_saved_${widget.user?.uid ?? "guest"}';
  String get _lastInputKey => 'echo_lanka_last_${widget.user?.uid ?? "guest"}';
  String get _ratedKey => 'echo_lanka_rated_${widget.user?.uid ?? "guest"}';

  bool _showBottomAd = true;
  bool _showSideAd = true;
  int _bottomAdIdx = 1;
  int _sideAdIdx = 2;

  @override
  void initState() {
    super.initState();
    _loadShareCounts();
    _restoreLastInput();
    _loadSavedCharts();
    // Auto-detect location on first open if no saved input exists
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && PlatformHelper.getLocalStorage(_ratedKey) != 'true') {
        _showMandatoryRatingPopup();
      }
      // Only auto-detect if place/lat fields are still empty (no saved data)
      if (_placeCtrl.text.isEmpty && _latCtrl.text.isEmpty) {
        _autoDetectLocation();
      }
    });
  }

  /// Auto-detect user country, lat, lon and timezone via ip-api.com (free, no key).
  /// Only runs once per session and only if the place/lat fields are empty.
  Future<void> _autoDetectLocation() async {
    if (_locationDetected) return;
    _locationDetected = true;
    try {
      final uri = Uri.parse('http://ip-api.com/json/?fields=status,city,country,lat,lon,timezone,offset');
      final resp = await http.get(uri).timeout(const Duration(seconds: 5));
      if (resp.statusCode != 200 || !mounted) return;
      final data = jsonDecode(resp.body) as Map<String, dynamic>;
      if ((data['status'] as String?) != 'success') return;

      final city = (data['city'] as String?) ?? '';
      final country = (data['country'] as String?) ?? '';
      final lat = (data['lat'] as num?)?.toDouble();
      final lon = (data['lon'] as num?)?.toDouble();
      final offsetSec = (data['offset'] as num?)?.toInt() ?? 0;
      final tz = offsetSec / 3600.0;

      if (lat == null || lon == null || !mounted) return;

      // Only fill if still empty (user hasn't typed anything)
      if (_placeCtrl.text.isEmpty) {
        setState(() {
          _placeCtrl.text = city.isNotEmpty && country.isNotEmpty
              ? '$city, $country'
              : country.isNotEmpty
                  ? country
                  : 'Detected Location';
          _latCtrl.text = lat.toStringAsFixed(4);
          _lonCtrl.text = lon.toStringAsFixed(4);
          _tzCtrl.text = tz.toString();
        });
      }
    } catch (_) {
      // Silently ignore — network unavailable etc.
    }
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
                        ? 'ඉදිරියට යාමට කරුණාකර Echo Lanka Horascop ඇප් එක තරු වලින් අගයන්න (Rate).'
                        : l == AppLang.ta
                            ? 'தொடர Echo Lanka Horascop செயலியை மதிப்பிடவும்.'
                            : 'Please rate Echo Lanka Horascop to continue.',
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
    final dob = _dobCtrl.text.trim();
    final tob = _tobCtrl.text.trim();
    if (dob.isEmpty || tob.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('කරුණාකර උපන් දිනය (YYYY-MM-DD) සහ උපන් වේලාව (HH:MM) ඇතුළත් කරන්න.')),
      );
      return;
    }
    setState(() => _loading = true);
    try {
      final lat = double.tryParse(_latCtrl.text.trim()) ?? 6.9271;
      final lon = double.tryParse(_lonCtrl.text.trim()) ?? 79.8612;
      double tz = double.tryParse(_tzCtrl.text.trim()) ?? 5.5;
      String tzNote = 'UTC +$tz';

      if (AstrologyEngine.isSriLankaCoord(lat, lon)) {
        final hist = AstrologyEngine.getSriLankaHistoricalTz(dob, tob);
        tz = hist.tz;
        tzNote = hist.note;
        _tzCtrl.text = tz.toString();
      }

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
      if (mounted) setState(() => _chart = res);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  /// Estimate UTC offset from longitude when no accurate timezone is known.
  static double _estimateTzFromLon(double lat, double lon) {
    // Sri Lanka / India band
    if (lat >= 5.5 && lat <= 35.5 && lon >= 68.0 && lon <= 97.5) return 5.5;
    // Nepal
    if (lat >= 26.0 && lat <= 30.5 && lon >= 79.0 && lon <= 88.5) return 5.75;
    // Myanmar
    if (lat >= 10.0 && lat <= 28.5 && lon >= 92.0 && lon <= 101.5) return 6.5;
    // Iran
    if (lat >= 25.0 && lat <= 40.0 && lon >= 44.0 && lon <= 64.0) return 3.5;
    // General longitude estimate (rounded to nearest 0.5h)
    return (lon / 15.0 * 2).round() / 2.0;
  }

  Future<void> _searchPlaces(String query) async {
    final q = query.trim().toLowerCase();

    // Phase 1: instant local filter — searches all 3 language name fields
    final local = sriLankaPlaces
        .where((p) =>
            q.isEmpty ||
            p.name.toLowerCase().contains(q) ||
            p.nameSi.toLowerCase().contains(q) ||
            p.nameTa.toLowerCase().contains(q))
        .take(8)
        .toList();

    setState(() => _placeSuggestions = local);

    // Phase 2: Nominatim OSM free geocoding (fires at 2+ chars for speed)
    if (q.length >= 2) {
      try {
        final uri = Uri.https('nominatim.openstreetmap.org', '/search', {
          'q': query,
          'format': 'json',
          'limit': '6',
          'addressdetails': '0',
          'accept-language': 'en',
        });
        final resp = await http
            .get(uri, headers: {
              'User-Agent': 'EchoLankaHorascop/1.0 (contact@echolanka.app)',
              'Accept-Language': 'en',
            })
            .timeout(const Duration(seconds: 5));
        if (resp.statusCode == 200) {
          final items = jsonDecode(resp.body) as List<dynamic>;
          final remote = items.map((item) {
            final lat = double.parse(item['lat'] as String);
            final lon = double.parse(item['lon'] as String);
            final tz = _estimateTzFromLon(lat, lon);
            final disp = item['display_name'] as String;
            // Trim very long display names to keep the dropdown readable
            final shortDisp = disp.length > 80 ? '${disp.substring(0, 77)}…' : disp;
            return PlacePreset(
              name: shortDisp,
              nameSi: shortDisp,
              nameTa: shortDisp,
              lat: lat,
              lon: lon,
              tz: tz,
            );
          }).toList();

          if (mounted) {
            // Local presets first (they have proper tri-lingual names),
            // then Nominatim results, capped at 10 total.
            final merged = [...local];
            for (final r in remote) {
              final duplicate = merged.any(
                (p) => (p.lat - r.lat).abs() < 0.01 && (p.lon - r.lon).abs() < 0.01,
              );
              if (!duplicate) merged.add(r);
              if (merged.length >= 10) break;
            }
            setState(() => _placeSuggestions = merged);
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
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(18, 18, 18, 170),
                    child: Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 1180),
                        child: Column(
                          children: [
                            _buildTopBar(l, showMenuBtn: !isWide),
                            const SizedBox(height: 16),
                            _buildActiveSection(l, isWide),
                            const SizedBox(height: 12),
                            _buildRatingCard(l),
                            const SizedBox(height: 20),
                            _buildFooterLinks(l),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          // Side Video Ad Pop-up (Right Side)
          if (_showSideAd && isWide)
            Positioned(
              right: 16,
              top: 100,
              child: _buildVideoAdPopup(
                l: l,
                adIndex: _sideAdIdx,
                width: 230,
                height: 300,
                onNext: () => setState(() => _sideAdIdx = (_sideAdIdx % 6) + 1),
                onSkip: () => setState(() => _showSideAd = false),
              ),
            ),
          // Bottom Video Ad Pop-up
          if (_showBottomAd)
            Positioned(
              left: 16,
              bottom: 14,
              child: _buildVideoAdPopup(
                l: l,
                adIndex: _bottomAdIdx,
                width: isWide ? 320 : MediaQuery.of(context).size.width - 32,
                height: 160,
                onNext: () => setState(() => _bottomAdIdx = (_bottomAdIdx % 6) + 1),
                onSkip: () => setState(() => _showBottomAd = false),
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
        // Community chat — requires login
        if (widget.user != null) {
          return CommunityChatView(lang: l, user: widget.user!);
        }
        return _buildLoginRequiredCard(l);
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
    Widget navItem(int idx, String emoji, String labelKey) {
      final active = _activeTab == idx;
      return InkWell(
        onTap: () {
          setState(() => _activeTab = idx);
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
                  I18n.t(l, labelKey),
                  style: TextStyle(
                    fontSize: 13.5,
                    fontWeight: active ? FontWeight.bold : FontWeight.w500,
                    color: active ? const Color(0xFFFDE68A) : const Color(0xFFCBD5E1),
                  ),
                ),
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
        navItem(3, '🕒', 'navThathkala'),
        navItem(4, '📆', 'navPanchanga'),
        navItem(5, '🌍', 'navGochara'),
        navItem(6, '☀️', 'navDaily'),
        navItem(1, '💑', 'navPorondam'),
        navItem(2, '⭐', 'navMuhurtha'),
        navItem(7, '📅', 'navYearly'),
        navItem(8, '🌟', 'navLuck'),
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
        navItem(14, '💬', 'navChat'),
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
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  gradient: const LinearGradient(colors: [Color(0xFFF5C451), Color(0xFFD97706)]),
                ),
                child: const Center(child: Text('☸', style: TextStyle(fontSize: 22, color: Color(0xFF090D1E)))),
              ),
              const SizedBox(width: 12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    I18n.t(l, 'appTitle'),
                    style: const TextStyle(fontSize: 19, fontWeight: FontWeight.bold, color: Color(0xFFFDE68A)),
                  ),
                  Text(
                    I18n.t(l, 'appSubtitle'),
                    style: const TextStyle(fontSize: 11.5, color: Color(0xFF94A3B8)),
                  ),
                ],
              ),
            ],
          ),
          Wrap(
            spacing: 10,
            runSpacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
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
                      Text(
                        widget.user!.displayName ?? widget.user!.email ?? 'User',
                        style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600),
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
                  Expanded(child: _field(I18n.t(l, 'dob'), _dobCtrl)),
                  const SizedBox(width: 10),
                  Expanded(child: _field(I18n.t(l, 'tob'), _tobCtrl)),
                ],
              ),
              const SizedBox(height: 10),
              Text(I18n.t(l, 'placeOfBirth'), style: const TextStyle(fontSize: 12, color: Color(0xFF94A3B8))),
              const SizedBox(height: 5),
              TextField(
                controller: _placeCtrl,
                onChanged: _searchPlaces,
                onTap: () => _searchPlaces(_placeCtrl.text),
                style: const TextStyle(fontSize: 13),
                decoration: InputDecoration(
                  filled: true,
                  fillColor: const Color(0xBF070B19),
                  isDense: true,
                  hintText: I18n.t(l, 'placeSearchHint'),
                  hintStyle: const TextStyle(fontSize: 12, color: Color(0x88FFFFFF)),
                  prefixIcon: const Icon(Icons.search, size: 18, color: Color(0xFF94A3B8)),
                  suffixIcon: _placeCtrl.text.isNotEmpty
                      ? IconButton(
                          icon: const Icon(Icons.clear, size: 16, color: Color(0xFF94A3B8)),
                          onPressed: () {
                            _placeCtrl.clear();
                            setState(() => _placeSuggestions = []);
                          },
                        )
                      : null,
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                ),
              ),
              if (_placeSuggestions.isNotEmpty)
                Container(
                  margin: const EdgeInsets.only(top: 4),
                  constraints: const BoxConstraints(maxHeight: 260),
                  decoration: BoxDecoration(
                    color: const Color(0xFF131C3D),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: const Color(0x47F5C451)),
                    boxShadow: const [BoxShadow(color: Color(0x66000000), blurRadius: 12, offset: Offset(0, 4))],
                  ),
                  child: ListView.separated(
                    shrinkWrap: true,
                    itemCount: _placeSuggestions.length,
                    separatorBuilder: (_, __) => const Divider(height: 1, color: Color(0x22FFFFFF)),
                    itemBuilder: (_, idx) {
                      final p = _placeSuggestions[idx];
                      final labelText = p.label(l);
                      // Detect if this is a world (non-local) preset vs. a Sri Lanka entry
                      final isSriLanka = p.tz == 5.5 && p.lat >= 5.5 && p.lat <= 10.0 && p.lon >= 79.5 && p.lon <= 82.0;
                      final tzLabel = p.tz >= 0 ? 'UTC+${p.tz}' : 'UTC${p.tz}';
                      return InkWell(
                        onTap: () {
                          _placeCtrl.text = labelText;
                          _latCtrl.text = p.lat.toStringAsFixed(4);
                          _lonCtrl.text = p.lon.toStringAsFixed(4);
                          _tzCtrl.text = p.tz.toString();
                          setState(() => _placeSuggestions = []);
                        },
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Icon(
                                isSriLanka ? Icons.local_hospital_outlined : Icons.location_on_outlined,
                                size: 15,
                                color: const Color(0xFFF5C451),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      labelText,
                                      style: const TextStyle(fontSize: 12.5, color: Color(0xFFE2E8F0)),
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      '${p.lat.toStringAsFixed(4)}, ${p.lon.toStringAsFixed(4)}  ·  $tzLabel',
                                      style: const TextStyle(fontSize: 10.5, color: Color(0xFF94A3B8)),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(child: _field(I18n.t(l, 'latitude'), _latCtrl)),
                  const SizedBox(width: 8),
                  Expanded(child: _field(I18n.t(l, 'longitude'), _lonCtrl)),
                  const SizedBox(width: 8),
                  Expanded(child: _field(I18n.t(l, 'timezone'), _tzCtrl)),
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

  Widget _field(String label, TextEditingController ctrl) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontSize: 12, color: Color(0xFF94A3B8))),
        const SizedBox(height: 5),
        TextField(
          controller: ctrl,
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
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  ElevatedButton.icon(
                    onPressed: _saveCurrentChart,
                    icon: const Icon(Icons.save, size: 16),
                    label: Text(I18n.t(l, 'saveChartBtn')),
                  ),
                  const SizedBox(width: 8),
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

  void _handlePdfDownload() {
    if (_pdfUnlocked) {
      PlatformHelper.printPage();
      return;
    }
    final l = widget.lang;
    final appUrl = PlatformHelper.getCurrentUrl();
    final shareText = Uri.encodeComponent(
      'Echo Lanka Horascop - NASA JPL Vedic Astrology & Marriage Porondam! Check yours: $appUrl',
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
                    Expanded(child: _field(I18n.t(l, 'placeOfBirth'), _mPlaceCtrl)),
                    const SizedBox(width: 10),
                    Expanded(child: _field(I18n.t(l, 'targetStartDate'), _mStartCtrl)),
                  ];
                  if (wide) {
                    return Column(
                      children: [
                        Row(children: fields1),
                        const SizedBox(height: 10),
                        Row(children: fields2),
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
                      _field(I18n.t(l, 'placeOfBirth'), _mPlaceCtrl),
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
                Text('✨ ${I18n.t(l, 'bestMuhurthaTimes')}',
                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFFFDE68A))),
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

  Widget _buildLoginRequiredCard(AppLang l) {
    return Container(
      padding: const EdgeInsets.all(28),
      decoration: BoxDecoration(
        color: const Color(0xD1101730),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0x47F5C451)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text('💬', style: TextStyle(fontSize: 48)),
          const SizedBox(height: 14),
          Text(
            l == AppLang.si
                ? 'ජ්‍යෝතිෂ් කතාබහ ශාලාව'
                : l == AppLang.ta
                    ? 'ஜோதிட அரட்டை அரங்கம்'
                    : 'Astrology Community Chat',
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFFFDE68A)),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 10),
          Text(
            l == AppLang.si
                ? 'Chat ශාලාවට ඇතුළු වීමට Google ගිණුමෙන් ලොගින් වන්න.'
                : l == AppLang.ta
                    ? 'அரட்டை அரங்கில் நுழைய Google கணக்கு மூலம் உள்நுழைவும்.'
                    : 'Please sign in with Google to join the community chat.',
            style: const TextStyle(fontSize: 13.5, color: Color(0xFF94A3B8)),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 20),
          ElevatedButton.icon(
            onPressed: widget.onSignOut, // triggers sign-in flow
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.white,
              foregroundColor: Colors.black87,
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            ),
            icon: const Icon(Icons.login, size: 18),
            label: Text(I18n.t(l, 'signInGoogle'), style: const TextStyle(fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  Widget _buildFooterLinks(AppLang l) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 20),
      decoration: BoxDecoration(
        color: const Color(0xCC070B19),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0x22F5C451)),
      ),
      child: Column(
        children: [
          Text(
            '© 2026 Echo Lanka Horascop · v1.0.2',
            style: const TextStyle(fontSize: 11, color: Color(0xFF64748B)),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 18,
            runSpacing: 8,
            alignment: WrapAlignment.center,
            children: [
              _footerLink(
                label: l == AppLang.si
                    ? '🔒 රහස්‍යතා ප්‍රතිපත්තිය'
                    : l == AppLang.ta
                        ? '🔒 தனியுரிமைக் கொள்கை'
                        : '🔒 Privacy Policy',
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => PrivacyPolicyPage(lang: l)),
                ),
              ),
              _footerLink(
                label: l == AppLang.si
                    ? '📜 කොන්දේසි & ගිවිසුම්'
                    : l == AppLang.ta
                        ? '📜 விதிமுறைகள்'
                        : '📜 Terms & Conditions',
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => TermsAndConditionsPage(lang: l)),
                ),
              ),
              _footerLink(
                label: '📧 Contact',
                onTap: () => PlatformHelper.openUrl('mailto:support@echolanka.app'),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _footerLink({required String label, required VoidCallback onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: Text(
        label,
        style: const TextStyle(
          fontSize: 12,
          color: Color(0xFF38BDF8),
          decoration: TextDecoration.underline,
          decorationColor: Color(0x6638BDF8),
        ),
      ),
    );
  }
}

class _RatingSummaryWidget extends StatefulWidget {
  const _RatingSummaryWidget();

  @override
  State<_RatingSummaryWidget> createState() => _RatingSummaryWidgetState();
}

class _RatingSummaryWidgetState extends State<_RatingSummaryWidget> {
  Map<int, int> _counts = {5: 0, 4: 0, 3: 0, 2: 0, 1: 0};

  @override
  void initState() {
    super.initState();
    _loadRatings();
  }

  Future<void> _loadRatings() async {
    final counts = {5: 0, 4: 0, 3: 0, 2: 0, 1: 0};
    bool loadedCloud = false;
    try {
      final snap = await FirebaseFirestore.instance
          .collection('ratings')
          .get()
          .timeout(const Duration(seconds: 5));
      for (final doc in snap.docs) {
        final s = (doc.data()['stars'] as num?)?.toInt() ?? 5;
        if (counts.containsKey(s)) counts[s] = counts[s]! + 1;
      }
      loadedCloud = snap.docs.isNotEmpty;
    } catch (_) {}

    if (!loadedCloud) {
      try {
        final raw = PlatformHelper.getLocalStorage('echo_lanka_local_ratings');
        if (raw != null) {
          final list = jsonDecode(raw) as List<dynamic>;
          for (final item in list) {
            final s = ((item as Map)['stars'] as num?)?.toInt() ?? 5;
            if (counts.containsKey(s)) counts[s] = counts[s]! + 1;
          }
        }
      } catch (_) {}
    }

    if (mounted) setState(() => _counts = counts);
  }

  @override
  Widget build(BuildContext context) {
    final total = _counts.values.fold<int>(0, (a, b) => a + b);
    final weighted = _counts.entries.fold<int>(0, (sum, e) => sum + e.key * e.value);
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
      child: Row(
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
                          Text(
                            '$total',
                            style: const TextStyle(fontSize: 12, color: Color(0xFF94A3B8)),
                          ),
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
