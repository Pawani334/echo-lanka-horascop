import 'dart:async';
import 'package:flutter/material.dart';
import 'astrology_engine.dart';
import 'i18n.dart';
import 'kendara_chart.dart';

Widget _sectionCard({required Widget child}) {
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

class ThathkalaView extends StatefulWidget {
  final AppLang lang;
  const ThathkalaView({super.key, required this.lang});

  @override
  State<ThathkalaView> createState() => _ThathkalaViewState();
}

class _ThathkalaViewState extends State<ThathkalaView> {
  HoroscopeResult? _chart;
  bool _loading = false;

  // Daily listening panel
  int _listeningLagnaIdx = 0;
  AppLang _listeningLang = AppLang.si;

  // Which rashi is expanded in the 12-rashi grid
  int _expandedRashiIdx = -1;

  // Email subscription
  final _emailCtrl = TextEditingController();
  int _subLagnaIdx = 0;
  bool _subSent = false;

  late Timer _clockTimer;
  DateTime _now = DateTime.now();

  @override
  void initState() {
    super.initState();
    _calcNow();
    _listeningLang = widget.lang;
    _clockTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() => _now = DateTime.now());
    });
  }

  @override
  void dispose() {
    _clockTimer.cancel();
    _emailCtrl.dispose();
    super.dispose();
  }

  Future<void> _calcNow() async {
    setState(() => _loading = true);
    final now = DateTime.now();
    final dob = '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
    final tob = '${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}';
    final res = await AstrologyEngine.calculate(
      name: 'තත්කාල කේන්දරය',
      dob: dob,
      tob: tob,
      placeName: 'Colombo, Sri Lanka',
      lat: 6.9271,
      lon: 79.8612,
      tz: 5.5,
      tzNote: 'SLST UTC +5:30',
    );
    if (mounted) setState(() { _chart = res; _loading = false; });
  }

  String _fmtDate(DateTime d) =>
      '${_weekdaySi(d.weekday)} - ${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}/${d.year}';

  String _weekdaySi(int w) {
    const si = ['', 'සඳුදා', 'අඟහරුවාදා', 'බදාදා', 'බ්‍රහස්පතින්දා', 'සිකුරාදා', 'සෙනසුරාදා', 'ඉරිදා'];
    const en = ['', 'Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday'];
    const ta = ['', 'திங்கள்', 'செவ்வாய்', 'புதன்', 'வியாழன்', 'வெள்ளி', 'சனி', 'ஞாயிறு'];
    final l = widget.lang;
    return l == AppLang.si ? si[w] : l == AppLang.ta ? ta[w] : en[w];
  }

  String _fmtTime(DateTime d) =>
      '${d.hour.toString().padLeft(2, '0')}:${d.minute.toString().padLeft(2, '0')}';

  @override
  Widget build(BuildContext context) {
    final l = widget.lang;
    final preds = AstrologyEngine.getDailyLagnaPredictions(_now);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // ── HERO HEADER ─────────────────────────────────────────────
        _buildHeroHeader(l),
        const SizedBox(height: 18),

        // ── DAILY LISTENING PANEL ───────────────────────────────────
        _buildDailyListeningPanel(l, preds),
        const SizedBox(height: 18),

        // ── 12 RASHI GRID ───────────────────────────────────────────
        _buildRashiGrid(l, preds),
        const SizedBox(height: 18),

        // ── THATHKALA CHART SECTION ─────────────────────────────────
        _buildThathkalaChartSection(l),
        const SizedBox(height: 18),

        // ── SHARE WITH FRIENDS ──────────────────────────────────────
        _buildShareSection(l),
        const SizedBox(height: 18),

        // ── PROMO BANNER ────────────────────────────────────────────
        _buildPromoBanner(l),
        const SizedBox(height: 18),

        // ── EMAIL SUBSCRIPTION ──────────────────────────────────────
        _buildEmailSubscription(l),
        const SizedBox(height: 10),
      ],
    );
  }

  // ════════════════════════════════════════════════════════════════
  // HERO HEADER
  // ════════════════════════════════════════════════════════════════
  Widget _buildHeroHeader(AppLang l) {
    final title = l == AppLang.si
        ? 'දේනික ලග්න පලාපල'
        : l == AppLang.ta
            ? 'தினசரி ராசி பலன்கள்'
            : 'Daily Lagna Forecast';
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 28, horizontal: 20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF1A2550), Color(0xFF0F1935), Color(0xFF070B19)],
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0x60F5C451)),
      ),
      child: Column(
        children: [
          Text(
            title,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 26,
              fontWeight: FontWeight.bold,
              color: Color(0xFFFDE68A),
              letterSpacing: 0.5,
            ),
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.calendar_today, size: 14, color: Color(0xFF94A3B8)),
              const SizedBox(width: 6),
              Text(
                _fmtDate(_now),
                style: const TextStyle(fontSize: 14, color: Color(0xFF94A3B8)),
              ),
              const SizedBox(width: 16),
              const Icon(Icons.access_time, size: 14, color: Color(0xFF94A3B8)),
              const SizedBox(width: 6),
              Text(
                _fmtTime(_now),
                style: const TextStyle(fontSize: 14, color: Color(0xFF94A3B8), fontFamily: 'monospace'),
              ),
            ],
          ),
          const SizedBox(height: 14),
          ElevatedButton.icon(
            onPressed: _loading ? null : _calcNow,
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF1E40AF),
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
            ),
            icon: _loading
                ? const SizedBox(width: 14, height: 14, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                : const Icon(Icons.refresh, size: 16),
            label: Text(
              l == AppLang.si
                  ? 'සිරස් කරවා'
                  : l == AppLang.ta
                      ? 'புதுப்பிக்கவும்'
                      : 'Refresh',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }

  // ════════════════════════════════════════════════════════════════
  // DAILY LISTENING PANEL
  // ════════════════════════════════════════════════════════════════
  Widget _buildDailyListeningPanel(AppLang l, List<DailyRashiPrediction> preds) {
    final rashiIcons = ['♈', '♉', '♊', '♋', '♌', '♍', '♎', '♏', '♐', '♑', '♒', '♓'];
    final p = preds[_listeningLagnaIdx];
    final now = _now;
    final dateStr = '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';

    // Build detailed forecast sections matching reference site layout
    final sections = _buildForecastSections(p, _listeningLang);

    return _sectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header label
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: const Color(0x33F5C451),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(
                  l == AppLang.si
                      ? 'දිනෙස අවිස් අදන · DAILY LISTENING'
                      : l == AppLang.ta
                          ? 'தினசரி கேட்கவும் · DAILY LISTENING'
                          : 'TODAY\'S FORECAST · DAILY LISTENING',
                  style: const TextStyle(fontSize: 11, color: Color(0xFFF5C451), fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                l == AppLang.si
                    ? 'පලාපල අසන්න'
                    : l == AppLang.ta
                        ? 'பலன் கேட்கவும்'
                        : 'Daily Forecast',
                style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white),
              ),
              const SizedBox(width: 10),
              Text(
                l == AppLang.si
                    ? 'ලග්න 12 සඳහා සම්පූර්ණ දෛනික පලාපල'
                    : l == AppLang.ta
                        ? '12 ராசிகளுக்கான முழுமையான தினசரி பலன்கள்'
                        : 'Complete daily forecasts for all 12 lagnas',
                style: const TextStyle(fontSize: 11.5, color: Color(0xFF94A3B8)),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Dropdowns row
          LayoutBuilder(builder: (ctx, cst) {
            final row = cst.maxWidth >= 500;
            final lagnaDD = _buildDropdown<int>(
              label: l == AppLang.si ? 'ලග්නය' : l == AppLang.ta ? 'ராசி' : 'Lagna',
              value: _listeningLagnaIdx,
              items: List.generate(12, (i) => DropdownMenuItem(
                value: i,
                child: Text('${rashiIcons[i]} ${I18n.rashis[i][l.name]!}'),
              )),
              onChanged: (v) => setState(() => _listeningLagnaIdx = v!),
            );
            final langDD = _buildDropdown<AppLang>(
              label: l == AppLang.si ? 'භාෂාව' : l == AppLang.ta ? 'மொழி' : 'Language',
              value: _listeningLang,
              items: const [
                DropdownMenuItem(value: AppLang.si, child: Text('සිංහල')),
                DropdownMenuItem(value: AppLang.en, child: Text('English')),
                DropdownMenuItem(value: AppLang.ta, child: Text('தமிழ்')),
              ],
              onChanged: (v) => setState(() => _listeningLang = v!),
            );
            if (row) {
              return Row(children: [Expanded(child: lagnaDD), const SizedBox(width: 12), Expanded(child: langDD)]);
            }
            return Column(children: [lagnaDD, const SizedBox(height: 10), langDD]);
          }),
          const SizedBox(height: 16),

          // Forecast card
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: const Color(0x0AFFFFFF),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: const Color(0x33F5C451)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        Text(rashiIcons[_listeningLagnaIdx], style: const TextStyle(fontSize: 22)),
                        const SizedBox(width: 10),
                        Text(
                          I18n.rashis[_listeningLagnaIdx][_listeningLang.name]!,
                          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFFFDE68A)),
                        ),
                      ],
                    ),
                    Text(dateStr, style: const TextStyle(fontSize: 11.5, color: Color(0xFF64748B))),
                  ],
                ),
                const SizedBox(height: 16),
                // Detailed sections
                ...sections.map((sec) => _buildForecastSection(sec['icon']!, sec['title']!, sec['body']!)),
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: const Color(0x0AFFFFFF),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: const Color(0x22FFFFFF)),
                  ),
                  child: Text(
                    _listeningLang == AppLang.si
                        ? 'මෙය සාමාන්‍ය ලග්න පදනම් කරගෙන දෙනු ලබන දෛනික පලාපල පමණි. පූර්ණ ජීවිත සිරස සෙනෙහස සොයා ගන්නට ඔබේ ජාතකය ලිපිගෝෂ්ඨිය ලෙස ලබාගන්න.'
                        : _listeningLang == AppLang.ta
                            ? 'இது சாமான்ய ராசி அடிப்படையிலான தினசரி பலன்கள் மட்டுமே. முழுமையான ஜாதக பலன்களுக்கு உங்கள் ஜாதகம் உருவாக்கவும்.'
                            : 'This is a general Lagna-based daily forecast. For a complete personalised reading, generate your birth chart above.',
                    style: const TextStyle(fontSize: 11.5, color: Color(0xFF64748B), height: 1.5, fontStyle: FontStyle.italic),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),

          // "Generate full forecast" button
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: _calcNow,
              style: OutlinedButton.styleFrom(
                side: const BorderSide(color: Color(0xFFF5C451)),
                foregroundColor: const Color(0xFFF5C451),
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              ),
              icon: const Icon(Icons.auto_awesome, size: 16),
              label: Text(
                l == AppLang.si
                    ? 'සම්පූර්ණ කේන්දරය සාදන්න →'
                    : l == AppLang.ta
                        ? 'முழு ஜாதகம் உருவாக்கு →'
                        : 'Generate full forecast →',
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
          ),
        ],
      ),
    );
  }

  List<Map<String, String>> _buildForecastSections(DailyRashiPrediction p, AppLang l) {
    return [
      {
        'icon': '🌟',
        'title': l == AppLang.si ? 'දවස් සමස්ත හස්ත්‍ය' : l == AppLang.ta ? 'இன்றைய ஒட்டுமொத்த நிலை' : 'Overall Day',
        'body': p.summary[l] ?? '',
      },
      {
        'icon': '💼',
        'title': l == AppLang.si ? 'රකිකාව' : l == AppLang.ta ? 'தொழில் வளர்ச்சி' : 'Career & Finance',
        'body': p.careerFinance[l] ?? '',
      },
      {
        'icon': '💰',
        'title': l == AppLang.si ? 'මිදල්' : l == AppLang.ta ? 'பண நிலை' : 'Wealth & Money',
        'body': l == AppLang.si
            ? 'ආදායම් ලබා ගැනීමට නවීන ක්‍රම ගැන සිතීම ලාභදායකය. ණය ගැනීමෙන් හැකිතරම් වළකින්න.'
            : l == AppLang.ta
                ? 'வருமானத்திற்கான புதிய வழிகளை ஆராயுங்கள். கடன் வாங்குவதை தவிர்க்கவும்.'
                : 'Exploring new income streams is worthwhile today. Avoid borrowing if possible.',
      },
      {
        'icon': '🤝',
        'title': l == AppLang.si ? 'සබ්දාස' : l == AppLang.ta ? 'உறவுகள்' : 'Relationships',
        'body': p.loveFamily[l] ?? '',
      },
      {
        'icon': '🧘',
        'title': l == AppLang.si ? 'මානසික සුවාසව' : l == AppLang.ta ? 'மன ஆரோக்கியம்' : 'Mental Wellbeing',
        'body': l == AppLang.si
            ? 'දිනය පුරා ශාන්ත හිතකින් ගෙවා ගන්න. මනස ශාන්ත කිරීමට කෙටි භාවනාවක් ඉතාම ලාභදායකය.'
            : l == AppLang.ta
                ? 'மன அமைதிக்கு தியானம் செய்யுங்கள். நேர்மறை சிந்தனை வலிமையைத் தரும்.'
                : 'Meditation and positive thinking bring inner strength today.',
      },
      {
        'icon': '🩺',
        'title': l == AppLang.si ? 'සෞඛ්‍යය' : l == AppLang.ta ? 'உடல் நலம்' : 'Health',
        'body': p.health[l] ?? '',
      },
      {
        'icon': '🌈',
        'title': l == AppLang.si ? 'දවස් උපදෙස' : l == AppLang.ta ? 'இன்றைய ஆலோசனை' : "Day's Advice",
        'body': '${p.remedyTip[l] ?? ''}\n\n🎨 ${l == AppLang.si ? 'සුබ වර්ණය' : l == AppLang.ta ? 'அதிர்ஷ்ட நிறம்' : 'Lucky Color'}: ${p.luckyColor[l] ?? ''}  |  🔢 ${l == AppLang.si ? 'සුබ අංකය' : 'Lucky Number'}: ${p.luckyNumber}  |  ⏰ ${l == AppLang.si ? 'සුබ වේලාව' : 'Lucky Time'}: ${p.luckyTime}',
      },
    ];
  }

  Widget _buildForecastSection(String icon, String title, String body) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(icon, style: const TextStyle(fontSize: 15)),
            const SizedBox(width: 6),
            Text(
              title,
              style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.bold, color: Color(0xFFF5C451)),
            ),
          ],
        ),
        const SizedBox(height: 5),
        Padding(
          padding: const EdgeInsets.only(left: 24),
          child: Text(body, style: const TextStyle(fontSize: 13, height: 1.55, color: Color(0xFFCBD5E1))),
        ),
        const SizedBox(height: 14),
      ],
    );
  }

  Widget _buildDropdown<T>({
    required String label,
    required T value,
    required List<DropdownMenuItem<T>> items,
    required ValueChanged<T?> onChanged,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontSize: 11.5, color: Color(0xFF94A3B8))),
        const SizedBox(height: 4),
        DropdownButtonFormField<T>(
          value: value,
          dropdownColor: const Color(0xFF131C3D),
          decoration: InputDecoration(
            filled: true,
            fillColor: const Color(0xBF070B19),
            isDense: true,
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
            contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          ),
          items: items,
          onChanged: onChanged,
        ),
      ],
    );
  }

  // ════════════════════════════════════════════════════════════════
  // 12 RASHI GRID
  // ════════════════════════════════════════════════════════════════
  Widget _buildRashiGrid(AppLang l, List<DailyRashiPrediction> preds) {
    final rashiIcons = ['♈', '♉', '♊', '♋', '♌', '♍', '♎', '♏', '♐', '♑', '♒', '♓'];
    final rashiEnglish = ['Aries', 'Taurus', 'Gemini', 'Cancer', 'Leo', 'Virgo',
        'Libra', 'Scorpio', 'Sagittarius', 'Capricorn', 'Aquarius', 'Pisces'];

    return _sectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                l == AppLang.si ? '🌟 ලග්න 12 සඳහා දෛනික පලාපල' : l == AppLang.ta ? '🌟 12 ராசி தினசரி பலன்கள்' : '🌟 Daily Forecast — All 12 Lagnas',
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFFFDE68A)),
              ),
            ],
          ),
          const SizedBox(height: 14),
          LayoutBuilder(builder: (ctx, cst) {
            final cols = cst.maxWidth >= 700 ? 2 : 1;
            final children = List.generate(12, (i) {
              final p = preds[i];
              final isExpanded = _expandedRashiIdx == i;
              final good = p.rating >= 4;
              final sections = _buildForecastSections(p, l);
              return Container(
                margin: const EdgeInsets.only(bottom: 10),
                decoration: BoxDecoration(
                  color: const Color(0x0DFFFFFF),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: isExpanded ? const Color(0xFFF5C451) : const Color(0x33FFFFFF),
                    width: isExpanded ? 1.5 : 1,
                  ),
                ),
                child: Column(
                  children: [
                    // Card header
                    InkWell(
                      borderRadius: BorderRadius.circular(14),
                      onTap: () => setState(() => _expandedRashiIdx = isExpanded ? -1 : i),
                      child: Padding(
                        padding: const EdgeInsets.all(14),
                        child: Row(
                          children: [
                            Container(
                              width: 42,
                              height: 42,
                              decoration: BoxDecoration(
                                color: const Color(0x22F5C451),
                                shape: BoxShape.circle,
                                border: Border.all(color: const Color(0x60F5C451)),
                              ),
                              child: Center(
                                child: Text(rashiIcons[i], style: const TextStyle(fontSize: 20)),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Text(
                                        I18n.rashis[i][l.name]!,
                                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14.5, color: Color(0xFFFDE68A)),
                                      ),
                                      const SizedBox(width: 6),
                                      Text(
                                        rashiEnglish[i],
                                        style: const TextStyle(fontSize: 11, color: Color(0xFF64748B)),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    p.summary[l] ?? '',
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(fontSize: 12, color: Color(0xFF94A3B8)),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 10),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                  decoration: BoxDecoration(
                                    color: good ? const Color(0x3334D399) : const Color(0x33FB7185),
                                    borderRadius: BorderRadius.circular(999),
                                  ),
                                  child: Text(
                                    good
                                        ? (l == AppLang.si ? 'සුබ' : l == AppLang.ta ? 'நல்லது' : 'Good')
                                        : (l == AppLang.si ? 'මධ්‍යම' : l == AppLang.ta ? 'சராசரி' : 'Avg'),
                                    style: TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.bold,
                                      color: good ? const Color(0xFF34D399) : const Color(0xFFFB7185),
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Row(
                                  children: List.generate(5, (s) => Icon(
                                    Icons.star,
                                    size: 11,
                                    color: s < p.rating ? const Color(0xFFF5C451) : const Color(0x33FFFFFF),
                                  )),
                                ),
                                const SizedBox(height: 4),
                                Icon(
                                  isExpanded ? Icons.expand_less : Icons.expand_more,
                                  size: 18,
                                  color: const Color(0xFF94A3B8),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                    // Expanded detail
                    if (isExpanded)
                      Container(
                        padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Divider(color: Color(0x33F5C451)),
                            const SizedBox(height: 8),
                            ...sections.map((sec) => _buildForecastSection(sec['icon']!, sec['title']!, sec['body']!)),
                            const SizedBox(height: 4),
                            SizedBox(
                              width: double.infinity,
                              child: OutlinedButton.icon(
                                onPressed: () {
                                  setState(() {
                                    _listeningLagnaIdx = i;
                                    _expandedRashiIdx = -1;
                                  });
                                },
                                style: OutlinedButton.styleFrom(
                                  side: const BorderSide(color: Color(0xFFF5C451)),
                                  foregroundColor: const Color(0xFFF5C451),
                                  padding: const EdgeInsets.symmetric(vertical: 10),
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                                ),
                                icon: const Icon(Icons.visibility, size: 15),
                                label: Text(
                                  l == AppLang.si ? 'කිය කොළව' : l == AppLang.ta ? 'முழுமையாக காண்க' : 'Read More',
                                  style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.bold),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              );
            });

            if (cols == 2) {
              final leftItems = <Widget>[];
              final rightItems = <Widget>[];
              for (var i = 0; i < 12; i++) {
                if (i.isEven) leftItems.add(children[i]);
                else rightItems.add(children[i]);
              }
              return Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(child: Column(children: leftItems)),
                  const SizedBox(width: 10),
                  Expanded(child: Column(children: rightItems)),
                ],
              );
            }
            return Column(children: children);
          }),
        ],
      ),
    );
  }

  // ════════════════════════════════════════════════════════════════
  // THATHKALA CHART SECTION
  // ════════════════════════════════════════════════════════════════
  Widget _buildThathkalaChartSection(AppLang l) {
    return _sectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '🕒 ${l == AppLang.si ? 'තත්කාල කේන්දරය' : l == AppLang.ta ? 'தத்கால ஜாதகம்' : 'Instant Birth Chart (Now)'}',
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFFFDE68A)),
              ),
              ElevatedButton.icon(
                onPressed: _loading ? null : _calcNow,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFF5C451),
                  foregroundColor: const Color(0xFF090D1E),
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                ),
                icon: const Icon(Icons.refresh, size: 15),
                label: Text(
                  l == AppLang.si ? 'දැන් සාදන්න' : l == AppLang.ta ? 'இப்போது' : 'Now',
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            l == AppLang.si
                ? 'දැනට ${_fmtDate(_now)} · ${_fmtTime(_now)} SLST ට කොළඹ ලග්නය'
                : l == AppLang.ta
                    ? '${_fmtDate(_now)} · ${_fmtTime(_now)} SLST — கொழும்பு இலக்கினம்'
                    : 'Colombo lagna as of ${_fmtDate(_now)} · ${_fmtTime(_now)} SLST',
            style: const TextStyle(fontSize: 12, color: Color(0xFF64748B)),
          ),
          const SizedBox(height: 16),
          if (_loading)
            const Center(child: Padding(padding: EdgeInsets.all(28), child: CircularProgressIndicator()))
          else if (_chart != null) ...[
            LayoutBuilder(builder: (ctx, cst) {
              final wide = cst.maxWidth >= 600;
              final d1 = KendaraChartWidget(chart: _chart!, lang: l, isNavamsa: false);
              final d9 = KendaraChartWidget(chart: _chart!, lang: l, isNavamsa: true);
              if (wide) {
                return Row(children: [Expanded(child: d1), const SizedBox(width: 16), Expanded(child: d9)]);
              }
              return Column(children: [d1, const SizedBox(height: 16), d9]);
            }),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: const Color(0x0DFFFFFF),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0x44F5C451)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${I18n.t(l, 'ascendant')}: ${I18n.rashis[_chart!.lagna.rashiIdx][l.name]} (${_chart!.lagna.degFormatted})',
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: Color(0xFFFDE68A)),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    _chart!.tenPageReport.first.body[l] ?? '',
                    style: const TextStyle(fontSize: 13, height: 1.5),
                  ),
                ],
              ),
            ),
          ] else
            Center(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: ElevatedButton.icon(
                  onPressed: _calcNow,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFF5C451),
                    foregroundColor: const Color(0xFF090D1E),
                  ),
                  icon: const Icon(Icons.auto_awesome),
                  label: Text(l == AppLang.si ? 'කේන්දරය සාදන්න' : 'Generate Chart'),
                ),
              ),
            ),
        ],
      ),
    );
  }

  // ════════════════════════════════════════════════════════════════
  // SHARE SECTION
  // ════════════════════════════════════════════════════════════════
  Widget _buildShareSection(AppLang l) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: const Color(0xD1101730),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0x47F5C451)),
      ),
      child: Column(
        children: [
          Text(
            l == AppLang.si
                ? 'මෙම සෙල්ලිය ඔබේ මිතුරාට ද දන්වා විශ්‍රාමය ගෙනහැස්ස ළිහිල් ජ්‍යෝතිෂ් ශෛලිය ප්‍රවෙශ ලෙසින් ඉදිරිපත් කරන්න.'
                : l == AppLang.ta
                    ? 'இந்த ஜோதிட செயலியை உங்கள் நண்பர்களுடன் பகிர்ந்துகொள்ளுங்கள்.'
                    : 'Share this horoscope with your friends and family.',
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 13, color: Color(0xFF94A3B8)),
          ),
          const SizedBox(height: 14),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                l == AppLang.si ? 'මිතුරු සමඟ බෙදාගන්න | Share with friends' : 'Share with friends',
                style: const TextStyle(fontSize: 12.5, color: Color(0xFF64748B)),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 12,
            runSpacing: 10,
            alignment: WrapAlignment.center,
            children: [
              _shareBtn('💬 WhatsApp', const Color(0xFF25D366), 'https://wa.me/?text=Echo+Lanka+Horascop+%7C+https://pawani334.github.io/echo-lanka-horascop'),
              _shareBtn('📘 Facebook', const Color(0xFF1877F2), 'https://www.facebook.com/sharer/sharer.php?u=https://pawani334.github.io/echo-lanka-horascop'),
              _shareBtn('🎵 TikTok', const Color(0xFF010101), 'https://www.tiktok.com'),
              _shareBtn('🐦 X/Twitter', const Color(0xFF1DA1F2), 'https://twitter.com/intent/tweet?text=Echo+Lanka+Horascop&url=https://pawani334.github.io/echo-lanka-horascop'),
            ],
          ),
        ],
      ),
    );
  }

  Widget _shareBtn(String label, Color color, String url) {
    return ElevatedButton(
      onPressed: () {},
      style: ElevatedButton.styleFrom(
        backgroundColor: color.withValues(alpha: 0.15),
        foregroundColor: color,
        side: BorderSide(color: color.withValues(alpha: 0.5)),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        elevation: 0,
      ),
      child: Text(label, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
    );
  }

  // ════════════════════════════════════════════════════════════════
  // PROMO BANNER
  // ════════════════════════════════════════════════════════════════
  Widget _buildPromoBanner(AppLang l) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF1A3A1A), Color(0xFF0A1F0A)],
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFF34D399)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: const BoxDecoration(
              color: Color(0x3334D399),
              shape: BoxShape.circle,
            ),
            child: const Text('💎', style: TextStyle(fontSize: 24)),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l == AppLang.si
                      ? 'ජ්‍යෝතිෂ් ශාස්ත්‍රයෙන් ඔබේ සුභ ලොතරැයි අංකය දැනගෙන ජය ගැනීමේ හැකියාව වැඩිකරගන්න.'
                      : l == AppLang.ta
                          ? 'உங்கள் அதிர்ஷ்ட எண்ணை கண்டுபிடித்து லாட்டரி வெல்லுங்கள்.'
                          : 'Find your lucky lottery number and win big.',
                          ? 'உங்கள் அதிர்ஷ்ட எண்ணை கண்டுபிடித்து லாட்டரி வெல்லுங்கள்.'
                          : 'Find your lucky lottery number and win big.',
                  style: const TextStyle(fontSize: 13.5, color: Color(0xFF6EE7B7), fontWeight: FontWeight.w600, height: 1.4),
                ),
                const SizedBox(height: 8),
                Text(
                  l == AppLang.si
                      ? 'ශ්‍රී ජ්‍යෝතිෂ් ශාස්ත්‍රයට අනුව ඔබේ සුභ ලොතරැයි අංකය දැනගෙන ජය ගැනීමේ හැකියාව වැඩිකරගන්නා.'
                      : l == AppLang.ta
                          ? 'ஒரு சிறிய முதலீட்டில் லாட்டரி டிக்கெட் வாங்கி அதிர்ஷ்டத்தை சோதியுங்கள்.'
                          : 'Try your luck with a small investment. Check lucky lottery numbers in the app.',
                  style: const TextStyle(fontSize: 12, color: Color(0xFF94A3B8)),
                ),
                const SizedBox(height: 10),
                OutlinedButton.icon(
                  onPressed: () {},
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(color: Color(0xFF34D399)),
                    foregroundColor: const Color(0xFF34D399),
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                  ),
                  icon: const Icon(Icons.arrow_forward, size: 14),
                  label: Text(
                    l == AppLang.si ? 'පුස් ඇස බලන්න →' : l == AppLang.ta ? 'காண்க →' : 'View →',
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12.5),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ════════════════════════════════════════════════════════════════
  // EMAIL SUBSCRIPTION
  // ════════════════════════════════════════════════════════════════
  Widget _buildEmailSubscription(AppLang l) {
    final rashiIcons = ['♈', '♉', '♊', '♋', '♌', '♍', '♎', '♏', '♐', '♑', '♒', '♓'];
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xD1101730),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0x47F5C451)),
      ),
      child: Column(
        children: [
          const Icon(Icons.email_outlined, size: 32, color: Color(0xFFF5C451)),
          const SizedBox(height: 10),
          Text(
            l == AppLang.si
                ? 'දේනික ලග්න පලාපල නොමිලේ Email මගින් ලබා ගන්න.'
                : l == AppLang.ta
                    ? 'தினசரி ராசி பலன்களை இலவசமாக Email மூலம் பெறுங்கள்.'
                    : 'Get daily lagna forecasts free via Email.',
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: Color(0xFFFDE68A)),
          ),
          const SizedBox(height: 6),
          Text(
            l == AppLang.si
                ? 'සෑම දිනකම රාත්‍රී 1:00 ට ඔබේ ලග්නයේ දෛනික පලාපල ඔබේ Email Inbox වෙතල ලැබේ'
                : l == AppLang.ta
                    ? 'ஒவ்வொரு நாளும் இரவு 1:00 மணிக்கு உங்கள் ராசி பலன் மின்னஞ்சல் மூலம் வரும்'
                    : 'Every day at 1:00 AM your lagna forecast lands in your inbox.',
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 12, color: Color(0xFF94A3B8)),
          ),
          const SizedBox(height: 16),
          if (!_subSent) ...[
            TextField(
              controller: _emailCtrl,
              keyboardType: TextInputType.emailAddress,
              decoration: InputDecoration(
                hintText: l == AppLang.si ? 'ඔබේ Email ලිපිනය' : l == AppLang.ta ? 'உங்கள் மின்னஞ்சல்' : 'Your Email Address',
                filled: true,
                fillColor: const Color(0xBF070B19),
                isDense: true,
                prefixIcon: const Icon(Icons.email, size: 18, color: Color(0xFF94A3B8)),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
              ),
            ),
            const SizedBox(height: 10),
            _buildDropdown<int>(
              label: l == AppLang.si ? 'ඔබේ ලග්නය තෝරන්න' : l == AppLang.ta ? 'உங்கள் ராசி தேர்ந்தெடுக்கவும்' : 'Select Your Lagna',
              value: _subLagnaIdx,
              items: List.generate(12, (i) => DropdownMenuItem(
                value: i,
                child: Text('${rashiIcons[i]} ${I18n.rashis[i][l.name]!}'),
              )),
              onChanged: (v) => setState(() => _subLagnaIdx = v!),
            ),
            const SizedBox(height: 14),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () {
                  if (_emailCtrl.text.trim().contains('@')) {
                    setState(() => _subSent = true);
                  }
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFF5C451),
                  foregroundColor: const Color(0xFF090D1E),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                ),
                icon: const Icon(Icons.notifications_active, size: 17),
                label: Text(
                  l == AppLang.si ? 'ලැයිස්තුවේ ලෙස ලබාගන්න' : l == AppLang.ta ? 'பதிவு செய்யவும்' : 'Subscribe',
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              l == AppLang.si
                  ? 'Unsubscribe link ඊමේල් ළඟ ඇත · Spam නොකෙරේ.'
                  : l == AppLang.ta
                      ? 'Unsubscribe link மின்னஞ்சலில் உள்ளது · spam ஏதும் இல்லை'
                      : 'Unsubscribe link in every email · No spam, ever.',
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 11, color: Color(0xFF64748B)),
            ),
          ] else ...[
            const Icon(Icons.check_circle, size: 48, color: Color(0xFF34D399)),
            const SizedBox(height: 10),
            Text(
              l == AppLang.si
                  ? '✅ ලියාපදිංචිය සාර්ථකයි! ඔබේ email confirm කරන්නය.'
                  : l == AppLang.ta
                      ? '✅ பதிவு வெற்றிகரமாக முடிந்தது! உங்கள் மின்னஞ்சலை உறுதிப்படுத்தவும்.'
                      : '✅ Subscribed! Check your email to confirm.',
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 14, color: Color(0xFF34D399), fontWeight: FontWeight.bold),
            ),
          ],
        ],
      ),
    );
  }
}

class PanchangaView extends StatefulWidget {
  final AppLang lang;
  const PanchangaView({super.key, required this.lang});

  @override
  State<PanchangaView> createState() => _PanchangaViewState();
}

class _PanchangaViewState extends State<PanchangaView> {
  DateTime _selectedDate = DateTime.now();

  @override
  Widget build(BuildContext context) {
    final l = widget.lang;
    final p = AstrologyEngine.getFullPanchangaForDate(_selectedDate);
    final vara = I18n.varas[p['varaIdx'] as int][l.name]!;
    final nak = I18n.nakshatras[p['nakIdx'] as int][l.name]!;
    final horas = p['subhaHoras'] as List<String>;

    Widget tile(String k, String v, Color accent) => Container(
          width: 210,
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: const Color(0x0DFFFFFF),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: accent.withValues(alpha: 0.4)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(k, style: TextStyle(fontSize: 11.5, color: accent, fontWeight: FontWeight.bold)),
              const SizedBox(height: 4),
              Text(v, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
            ],
          ),
        );

    return _sectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('📆 ${I18n.t(l, 'navPanchanga')}',
                  style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold, color: Color(0xFFFDE68A))),
              OutlinedButton.icon(
                onPressed: () async {
                  final picked = await showDatePicker(
                    context: context,
                    initialDate: _selectedDate,
                    firstDate: DateTime(1950),
                    lastDate: DateTime(2050),
                  );
                  if (picked != null) setState(() => _selectedDate = picked);
                },
                icon: const Icon(Icons.calendar_today, size: 15),
                label: Text('${_selectedDate.year}-${_selectedDate.month.toString().padLeft(2, '0')}-${_selectedDate.day.toString().padLeft(2, '0')}'),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              tile(I18n.t(l, 'vara'), vara, const Color(0xFFF5C451)),
              tile(I18n.t(l, 'tithi'), p['tithi'] as String, const Color(0xFF38BDF8)),
              tile(I18n.t(l, 'todayNakshatra'), nak, const Color(0xFF6EE7B7)),
              tile('Yoga / Karana', 'Yoga ${p['yogaNum']} · ${p['karana']}', const Color(0xFFA78BFA)),
              tile(I18n.t(l, 'todayRahuKalaya'), p['rahuKalaya'] as String, const Color(0xFFFB7185)),
              tile('Yamagandaya', p['yamaganda'] as String, const Color(0xFFFB8C00)),
              tile('Gulika Kalaya', p['gulika'] as String, const Color(0xFFFDD835)),
              tile('Abhijit Muhurtha', p['abhijit'] as String, const Color(0xFF34D399)),
            ],
          ),
          const SizedBox(height: 18),
          Text('✨ ${I18n.t(l, 'todaySubhaHora')}',
              style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF6EE7B7))),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: horas
                .map((h) => Chip(
                      backgroundColor: const Color(0x2234D399),
                      side: const BorderSide(color: Color(0x6634D399)),
                      label: Text(h, style: const TextStyle(fontSize: 12)),
                    ))
                .toList(),
          ),
        ],
      ),
    );
  }
}

class GocharaView extends StatefulWidget {
  final AppLang lang;
  const GocharaView({super.key, required this.lang});

  @override
  State<GocharaView> createState() => _GocharaViewState();
}

class _GocharaViewState extends State<GocharaView> {
  int _selectedMoonRashi = 0;

  @override
  Widget build(BuildContext context) {
    final l = widget.lang;
    final transits = AstrologyEngine.getGocharaTransits(_selectedMoonRashi);

    return _sectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('🌍 ${I18n.t(l, 'navGochara')}',
              style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold, color: Color(0xFFFDE68A))),
          const SizedBox(height: 12),
          DropdownButtonFormField<int>(
            initialValue: _selectedMoonRashi,
            dropdownColor: const Color(0xFF131C3D),
            decoration: InputDecoration(
              labelText: I18n.t(l, 'moonSign'),
              filled: true,
              fillColor: const Color(0xBF070B19),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
            ),
            items: List.generate(
              12,
              (i) => DropdownMenuItem(value: i, child: Text(I18n.rashis[i][l.name]!)),
            ),
            onChanged: (v) {
              if (v != null) setState(() => _selectedMoonRashi = v);
            },
          ),
          const SizedBox(height: 16),
          ...transits.map((t) {
            final good = t['good'] as bool;
            final pName = I18n.planetName(l, t['planet'] as String);
            final rName = I18n.rashis[t['rashiIdx'] as int][l.name]!;
            final h = t['houseFromMoon'] as int;
            return Container(
              margin: const EdgeInsets.only(bottom: 8),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0x0AFFFFFF),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: good ? const Color(0x5534D399) : const Color(0x55FB7185)),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('$pName → $rName (${t['deg']})',
                            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13.5)),
                        Text(
                          l == AppLang.si
                              ? 'ජන්ම රාශියෙන් $h වන භාවයේ ගමන් කරයි'
                              : l == AppLang.ta
                                  ? 'ராசியிலிருந்து $h-வது வீட்டில் சஞ்சாரம்'
                                  : 'Transiting House $h from your Moon Sign',
                          style: const TextStyle(fontSize: 12, color: Color(0xFF94A3B8)),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: good ? const Color(0x3334D399) : const Color(0x33FB7185),
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      good
                          ? (l == AppLang.si ? 'සුබයි' : l == AppLang.ta ? 'நன்று' : 'Favorable')
                          : (l == AppLang.si ? 'මධ්‍යමයි' : l == AppLang.ta ? 'கவனம்' : 'Moderate'),
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 11.5,
                        color: good ? const Color(0xFF6EE7B7) : const Color(0xFFFDA4AF),
                      ),
                    ),
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }
}

class DailyHoroscopeView extends StatefulWidget {
  final AppLang lang;
  const DailyHoroscopeView({super.key, required this.lang});

  @override
  State<DailyHoroscopeView> createState() => _DailyHoroscopeViewState();
}

class _DailyHoroscopeViewState extends State<DailyHoroscopeView> {
  int _selectedRashi = 0;

  @override
  Widget build(BuildContext context) {
    final l = widget.lang;
    final preds = AstrologyEngine.getDailyLagnaPredictions(DateTime.now());
    final selected = preds[_selectedRashi];

    return Column(
      children: [
        _sectionCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('☀️ ${I18n.t(l, 'dailyLagnaTitle')}',
                  style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold, color: Color(0xFFFDE68A))),
              const SizedBox(height: 12),
              DropdownButtonFormField<int>(
                initialValue: _selectedRashi,
                dropdownColor: const Color(0xFF131C3D),
                decoration: InputDecoration(
                  labelText: I18n.t(l, 'ascendant'),
                  filled: true,
                  fillColor: const Color(0xBF070B19),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                ),
                items: List.generate(
                  12,
                  (i) => DropdownMenuItem(value: i, child: Text(I18n.rashis[i][l.name]!)),
                ),
                onChanged: (v) {
                  if (v != null) setState(() => _selectedRashi = v);
                },
              ),
              const SizedBox(height: 14),
              _buildSingleRashiCard(selected, l),
            ],
          ),
        ),
        _sectionCard(
          child: Wrap(
            spacing: 12,
            runSpacing: 12,
            children: preds.map((p) {
              return SizedBox(
                width: 270,
                child: InkWell(
                  onTap: () => setState(() => _selectedRashi = p.rashiIdx),
                  child: Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: p.rashiIdx == _selectedRashi ? const Color(0x22F5C451) : const Color(0x0AFFFFFF),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: p.rashiIdx == _selectedRashi ? const Color(0xFFF5C451) : const Color(0x22FFFFFF),
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(I18n.rashis[p.rashiIdx][l.name]!,
                                style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFFFDE68A))),
                            Text('★ ${p.rating}/5', style: const TextStyle(color: Color(0xFFF5C451), fontSize: 12)),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Text(p.summary[l] ?? '', maxLines: 3, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 12)),
                      ],
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ),
      ],
    );
  }

  Widget _buildSingleRashiCard(DailyRashiPrediction p, AppLang l) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0x0DFFFFFF),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0x44F5C451)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(I18n.rashis[p.rashiIdx][l.name]!,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFFFDE68A))),
          const SizedBox(height: 8),
          Text('🌟 ${p.summary[l]}', style: const TextStyle(fontSize: 13.2, height: 1.45)),
          const SizedBox(height: 6),
          Text('💼 ${p.careerFinance[l]}', style: const TextStyle(fontSize: 13.2, height: 1.45)),
          const SizedBox(height: 6),
          Text('❤️ ${p.loveFamily[l]}', style: const TextStyle(fontSize: 13.2, height: 1.45)),
          const SizedBox(height: 6),
          Text('🩺 ${p.health[l]}', style: const TextStyle(fontSize: 13.2, height: 1.45)),
          const SizedBox(height: 6),
          Text('🙏 ${p.remedyTip[l]}', style: const TextStyle(fontSize: 12.8, color: Color(0xFF6EE7B7))),
          const SizedBox(height: 8),
          Text('🎨 ${p.luckyColor[l]}  |  🔢 ${p.luckyNumber}  |  ⏰ ${p.luckyTime}',
              style: const TextStyle(fontSize: 12.5, color: Color(0xFFFDE68A), fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}

class YearlyForecastView extends StatelessWidget {
  final AppLang lang;
  const YearlyForecastView({super.key, required this.lang});

  @override
  Widget build(BuildContext context) {
    final l = lang;
    return _sectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('📅 ${I18n.t(l, 'navYearly')} (2026 – 2027)',
              style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold, color: Color(0xFFFDE68A))),
          const SizedBox(height: 14),
          ...List.generate(12, (i) {
            final rName = I18n.rashis[i][l.name]!;
            final desc = l == AppLang.si
                ? '$rName ලග්න හිමියන්ට 2026–2027 වසර තුළ ගුරු හා ශනි ගෝචර බලපෑම අනුව රැකියා උසස්වීම්, ඉඩකඩම්/දේපළ දියුණුව සහ පවුලේ සමගිය වර්ධනය වේ. වසරේ මැද භාගයේදී විදේශ සම්බන්ධතා හා නව ආයෝජන සාර්ථක වේ.'
                : l == AppLang.ta
                    ? '$rName ராசிக்காரர்களுக்கு 2026–2027 ஆண்டில் குரு மற்றும் சனி பெயர்ச்சி மூலம் தொழில் வளர்ச்சி, நிதி நிலைத்தன்மை மற்றும் குடும்ப மகிழ்ச்சி உண்டாகும்.'
                    : 'For $rName, 2026–2027 brings steady Jupiter and Saturn support for career advancement, property stability, and meaningful family milestones.';
            return Container(
              margin: const EdgeInsets.only(bottom: 10),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: const Color(0x0AFFFFFF),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0x22F5C451)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(rName, style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFFFDE68A))),
                  const SizedBox(height: 4),
                  Text(desc, style: const TextStyle(fontSize: 13, height: 1.45)),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }
}

class TodayLuckView extends StatefulWidget {
  final AppLang lang;
  const TodayLuckView({super.key, required this.lang});

  @override
  State<TodayLuckView> createState() => _TodayLuckViewState();
}

class _TodayLuckViewState extends State<TodayLuckView> {
  int _rashiIdx = 0;

  @override
  Widget build(BuildContext context) {
    final l = widget.lang;
    final preds = AstrologyEngine.getDailyLagnaPredictions(DateTime.now());
    final p = preds[_rashiIdx];
    final pct = p.rating == 5 ? 92 : p.rating == 4 ? 78 : 64;

    return _sectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('🌟 ${I18n.t(l, 'navLuck')}',
              style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold, color: Color(0xFFFDE68A))),
          const SizedBox(height: 12),
          DropdownButtonFormField<int>(
            initialValue: _rashiIdx,
            dropdownColor: const Color(0xFF131C3D),
            decoration: InputDecoration(
              filled: true,
              fillColor: const Color(0xBF070B19),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
            ),
            items: List.generate(12, (i) => DropdownMenuItem(value: i, child: Text(I18n.rashis[i][l.name]!))),
            onChanged: (v) { if (v != null) setState(() => _rashiIdx = v); },
          ),
          const SizedBox(height: 18),
          Center(
            child: Column(
              children: [
                Text('$pct%', style: const TextStyle(fontSize: 46, fontWeight: FontWeight.bold, color: Color(0xFF6EE7B7))),
                Text(I18n.rashis[_rashiIdx][l.name]!, style: const TextStyle(fontSize: 16, color: Color(0xFFFDE68A))),
                const SizedBox(height: 10),
                Text('🎨 ${p.luckyColor[l]}  |  🔢 ${p.luckyNumber}  |  ⏰ ${p.luckyTime}',
                    style: const TextStyle(fontWeight: FontWeight.w600)),
                const SizedBox(height: 10),
                Text(p.remedyTip[l] ?? '', textAlign: TextAlign.center, style: const TextStyle(fontSize: 13.5)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class NumerologyView extends StatefulWidget {
  final AppLang lang;
  const NumerologyView({super.key, required this.lang});

  @override
  State<NumerologyView> createState() => _NumerologyViewState();
}

class _NumerologyViewState extends State<NumerologyView> {
  final _nameCtrl = TextEditingController();
  final _dobCtrl = TextEditingController(text: '1995-08-14');
  Map<String, dynamic>? _res;

  @override
  void initState() {
    super.initState();
    _calc();
  }

  void _calc() {
    setState(() => _res = AstrologyEngine.calculateNumerology(_nameCtrl.text, _dobCtrl.text));
  }

  @override
  Widget build(BuildContext context) {
    final l = widget.lang;
    return _sectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('🔢 ${I18n.t(l, 'navNumerology')}',
              style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold, color: Color(0xFFFDE68A))),
          const SizedBox(height: 12),
          TextField(
            controller: _nameCtrl,
            decoration: InputDecoration(
              labelText: I18n.t(l, 'fullName'),
              filled: true,
              fillColor: const Color(0xBF070B19),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
            ),
          ),
          const SizedBox(height: 10),
          TextField(
            controller: _dobCtrl,
            decoration: InputDecoration(
              labelText: '${I18n.t(l, 'dob')} (YYYY-MM-DD)',
              filled: true,
              fillColor: const Color(0xBF070B19),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
            ),
          ),
          const SizedBox(height: 12),
          ElevatedButton(
            onPressed: _calc,
            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFF5C451), foregroundColor: const Color(0xFF090D1E)),
            child: Text(l == AppLang.si ? 'අංක ගණනය කරන්න' : 'Calculate Numbers'),
          ),
          if (_res != null) ...[
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(color: const Color(0x14FFFFFF), borderRadius: BorderRadius.circular(12)),
                    child: Column(
                      children: [
                        Text(l == AppLang.si ? 'ජීවන මාර්ග අංකය' : 'Life Path Number', style: const TextStyle(fontSize: 12, color: Color(0xFF94A3B8))),
                        Text('${_res!['lifePath']}', style: const TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: Color(0xFFF5C451))),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(color: const Color(0x14FFFFFF), borderRadius: BorderRadius.circular(12)),
                    child: Column(
                      children: [
                        Text(l == AppLang.si ? 'නාම / දෛව අංකය' : 'Destiny Number', style: const TextStyle(fontSize: 12, color: Color(0xFF94A3B8))),
                        Text('${_res!['destiny']}', style: const TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: Color(0xFF38BDF8))),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class LotteryNumbersView extends StatefulWidget {
  final AppLang lang;
  const LotteryNumbersView({super.key, required this.lang});

  @override
  State<LotteryNumbersView> createState() => _LotteryNumbersViewState();
}

class _LotteryNumbersViewState extends State<LotteryNumbersView> {
  final _dobCtrl = TextEditingController(text: '1995-08-14');
  List<int> _nums = [];

  @override
  void initState() {
    super.initState();
    _nums = AstrologyEngine.generateLotteryNumbers(_dobCtrl.text);
  }

  @override
  Widget build(BuildContext context) {
    final l = widget.lang;
    return _sectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('🎯 ${I18n.t(l, 'navLottery')}',
              style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold, color: Color(0xFFFDE68A))),
          const SizedBox(height: 12),
          TextField(
            controller: _dobCtrl,
            decoration: InputDecoration(
              labelText: '${I18n.t(l, 'dob')} (YYYY-MM-DD)',
              filled: true,
              fillColor: const Color(0xBF070B19),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
            ),
          ),
          const SizedBox(height: 12),
          ElevatedButton(
            onPressed: () => setState(() => _nums = AstrologyEngine.generateLotteryNumbers(_dobCtrl.text)),
            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFF5C451), foregroundColor: const Color(0xFF090D1E)),
            child: Text(l == AppLang.si ? 'අද සුභ අංක සාදන්න' : 'Generate Lucky Numbers'),
          ),
          const SizedBox(height: 18),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: _nums
                .map((n) => CircleAvatar(
                      radius: 24,
                      backgroundColor: const Color(0xFFF5C451),
                      child: Text('$n', style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF090D1E), fontSize: 18)),
                    ))
                .toList(),
          ),
        ],
      ),
    );
  }
}

class GemstoneView extends StatefulWidget {
  final AppLang lang;
  const GemstoneView({super.key, required this.lang});

  @override
  State<GemstoneView> createState() => _GemstoneViewState();
}

class _GemstoneViewState extends State<GemstoneView> {
  int _rashiIdx = 0;

  @override
  Widget build(BuildContext context) {
    final l = widget.lang;
    final r = I18n.rashis[_rashiIdx];
    final gem = l == AppLang.si ? r['gemSi']! : l == AppLang.ta ? r['gemTa']! : r['gemEn']!;
    final col = l == AppLang.si ? r['colSi']! : l == AppLang.ta ? r['colTa']! : r['colEn']!;

    return _sectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('💎 ${I18n.t(l, 'navGemstone')}',
              style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold, color: Color(0xFFFDE68A))),
          const SizedBox(height: 12),
          DropdownButtonFormField<int>(
            initialValue: _rashiIdx,
            dropdownColor: const Color(0xFF131C3D),
            decoration: InputDecoration(
              labelText: I18n.t(l, 'ascendant'),
              filled: true,
              fillColor: const Color(0xBF070B19),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
            ),
            items: List.generate(12, (i) => DropdownMenuItem(value: i, child: Text(I18n.rashis[i][l.name]!))),
            onChanged: (v) { if (v != null) setState(() => _rashiIdx = v); },
          ),
          const SizedBox(height: 16),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: const Color(0x14FFFFFF),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: const Color(0x5538BDF8)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('💎 $gem', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Color(0xFF38BDF8))),
                const SizedBox(height: 8),
                Text('${I18n.t(l, 'luckyColors')}: $col'),
                Text('${I18n.t(l, 'luckyNumbers')}: ${r['nums']}'),
                const SizedBox(height: 6),
                Text(
                  l == AppLang.si
                      ? 'ලග්නාධිපති (${I18n.planetName(l, r['lord']!)}) බලවත් කිරීම සඳහා රන් හෝ රිදී මුදුවකින් පැළඳීම සුදුසුයි.'
                      : 'Wear set in gold or silver to strengthen your Lagna Lord (${I18n.planetName(l, r['lord']!)}).',
                  style: const TextStyle(fontSize: 13, color: Color(0xFF94A3B8)),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class TarotView extends StatefulWidget {
  final AppLang lang;
  const TarotView({super.key, required this.lang});

  @override
  State<TarotView> createState() => _TarotViewState();
}

class _TarotViewState extends State<TarotView> {
  List<Map<String, dynamic>> _cards = AstrologyEngine.drawTarotCards();

  @override
  Widget build(BuildContext context) {
    final l = widget.lang;
    final labels = l == AppLang.si
        ? ['අතීතය (Past)', 'වර්තමානය (Present)', 'අනාගතය (Future)']
        : l == AppLang.ta
            ? ['கடந்த காலம்', 'நிகழ்காலம்', 'எதிர்காலம்']
            : ['Past', 'Present', 'Future'];

    return _sectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('🃏 ${I18n.t(l, 'navTarot')}',
                  style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold, color: Color(0xFFFDE68A))),
              ElevatedButton.icon(
                onPressed: () => setState(() => _cards = AstrologyEngine.drawTarotCards()),
                style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFF5C451), foregroundColor: const Color(0xFF090D1E)),
                icon: const Icon(Icons.shuffle, size: 16),
                label: Text(l == AppLang.si ? 'නව කාඩ්පත් 3ක් අදින්න' : 'Draw 3 Cards'),
              ),
            ],
          ),
          const SizedBox(height: 16),
          ...List.generate(3, (i) {
            final c = _cards[i];
            final title = l == AppLang.si ? c['nameSi'] : l == AppLang.ta ? c['nameTa'] : c['nameEn'];
            return Container(
              width: double.infinity,
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: const Color(0x14FFFFFF),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0x44F5C451)),
              ),
              child: Row(
                children: [
                  Text('${c['icon']}', style: const TextStyle(fontSize: 34)),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(labels[i], style: const TextStyle(fontSize: 11, color: Color(0xFF38BDF8), fontWeight: FontWeight.bold)),
                        Text('$title', style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: Color(0xFFFDE68A))),
                        const SizedBox(height: 4),
                        Text('${c[l.name]}', style: const TextStyle(fontSize: 13)),
                      ],
                    ),
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }
}

class PalmistryView extends StatelessWidget {
  final AppLang lang;
  const PalmistryView({super.key, required this.lang});

  @override
  Widget build(BuildContext context) {
    final l = lang;
    final lines = [
      {
        'tSi': '❤️ හෘද රේඛාව (Heart Line)',
        'tEn': '❤️ Heart Line',
        'si': 'දබරැඟිල්ල හා මැදඟිල්ල දෙසට දිවෙන මෙම රේඛාව ප්‍රේමය, විවාහ සබඳතා සහ චිත්තවේගීය ස්ථාවරත්වය පෙන්වයි. පැහැදිලි රේඛාවක් සෙනෙහසින් පිරි යුග දිවියක ලකුණකි.',
        'en': 'Runs horizontally across the upper palm, reflecting emotional depth, love, and relationship harmony.',
      },
      {
        'tSi': '🧠 ශීර්ෂ රේඛාව (Head Line)',
        'tEn': '🧠 Head Line',
        'si': 'අත්ල මැදින් විහිදෙන මෙම රේඛාව බුද්ධිය, තීරණ ගැනීමේ හැකියාව, නිර්මාණශීලීත්වය සහ වෘත්තීය දියුණුව පෙන්නුම් කරයි.',
        'en': 'Indicates intellect, analytical thinking, creativity, and decision-making strength.',
      },
      {
        'tSi': '🌿 ජීවන රේඛාව (Life Line)',
        'tEn': '🌿 Life Line',
        'si': 'මහපටැඟිල්ල වටා කවාකාරව දිවෙන මෙම රේඛාව ශාරීරික ශක්තිය, ජීවන උද්යෝගය සහ ප්‍රධාන ජීවන වෙනස්කම් පෙන්වයි.',
        'en': 'Curves around the thumb base, symbolizing vitality, physical resilience, and major life transitions.',
      },
      {
        'tSi': '⭐ දෛව / ධන රේඛාව (Fate Line)',
        'tEn': '⭐ Fate Line',
        'si': 'මැණික් කටුවේ සිට ඉහළට දිවෙන මෙම රේඛාව රැකියා ස්ථාවරත්වය, ධනය සහ ජීවිතයේ ඉලක්ක ජය ගැනීම පෙන්නුම් කරයි.',
        'en': 'Runs vertically up the palm, revealing career trajectory, discipline, and financial milestones.',
      },
    ];

    return _sectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('🖐 ${I18n.t(l, 'navPalmistry')}',
              style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold, color: Color(0xFFFDE68A))),
          const SizedBox(height: 14),
          ...lines.map((ln) => Container(
                width: double.infinity,
                margin: const EdgeInsets.only(bottom: 10),
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: const Color(0x0AFFFFFF),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: const Color(0x33F5C451)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(l == AppLang.si ? ln['tSi']! : ln['tEn']!,
                        style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFFFDE68A))),
                    const SizedBox(height: 5),
                    Text(l == AppLang.si ? ln['si']! : ln['en']!, style: const TextStyle(fontSize: 13, height: 1.45)),
                  ],
                ),
              )),
        ],
      ),
    );
  }
}

// ─── PRIVACY POLICY PAGE ─────────────────────────────────────────────────────

class PrivacyPolicyPage extends StatelessWidget {
  final AppLang lang;
  const PrivacyPolicyPage({super.key, required this.lang});

  @override
  Widget build(BuildContext context) {
    final l = lang;
    final isSi = l == AppLang.si;
    final isTa = l == AppLang.ta;

    final sections = <Map<String, String>>[
      {
        'icon': '📋',
        'titleSi': 'දත්ත එකතු කිරීම',
        'titleEn': 'Information We Collect',
        'titleTa': 'நாங்கள் சேகரிக்கும் தகவல்கள்',
        'bodySi':
            'Echo Lanka Horascop ඇප් එක පහත දත්ත පමණක් එකතු කරයි:\n\n• Google Sign-In හරහා ඔබේ නම සහ ඊමේල් ලිපිනය\n• ඔබ ඇතුළත් කරන උපන් දිනය, වේලාව, ස්ථානය (latitude/longitude)\n• ඔබ සුරකින ජ්‍යෝතිෂ් කේන්දර (Firebase Cloud හි)\n• ඇප් ප්‍රාදේශීය ගබඩාව (localStorage) — Offline භාවිතය සඳහා\n• ලොකේෂන් Auto-detect: IP ලිපිනය මත පදනම්ව රට/නගරය (නිශ්චිත GPS ලොකේෂන් ලබා නොගනී)',
        'bodyEn':
            'Echo Lanka Horascop collects only the following:\n\n• Name and email from Google Sign-In\n• Birth date, time, and place (latitude/longitude) you enter\n• Horoscope charts you save (stored in Firebase Cloud)\n• Local app storage (localStorage) for offline use\n• Auto-detected city/country from your IP address (no precise GPS)',
        'bodyTa':
            'Echo Lanka Horascop பின்வரும் தரவுகளை மட்டுமே சேகரிக்கிறது:\n\n• Google Sign-In மூலம் உங்கள் பெயர் மற்றும் மின்னஞ்சல்\n• நீங்கள் உள்ளிடும் பிறந்த தேதி, நேரம், இடம் (latitude/longitude)\n• நீங்கள் சேமிக்கும் ஜாதகங்கள் (Firebase Cloud இல்)\n• Offline பயன்பாட்டிற்காக உள்ளூர் சேமிப்பு (localStorage)\n• IP முகவரியிலிருந்து தானாக நகரம்/நாடு கண்டறிதல் (துல்லியமான GPS இல்லை)',
      },
      {
        'icon': '🔒',
        'titleSi': 'දත්ත ආරක්ෂාව',
        'titleEn': 'Data Security',
        'titleTa': 'தரவு பாதுகாப்பு',
        'bodySi':
            '• ඔබේ ජ්‍යෝතිෂ් කේන්දර Firebase Firestore හි ආරක්ෂිතව ගබඩා කෙරේ\n• Google Firebase Authentication ඔස්සේ ලොගින් ආරක්ෂාව සපයේ\n• ඔබේ දත්ත තෙවන පාර්ශ්ව සමාගම් වෙත විකිණෙන්නේ නැත\n• ඔබ ගිණුම ඉවත් කිරීමෙන් ඔබේ සියළු cloud දත්ත ද ඉවත් කළ හැකිය',
        'bodyEn':
            '• Your charts are securely stored in Firebase Firestore\n• Login security is provided via Google Firebase Authentication\n• Your data is never sold to third parties\n• You can delete all your cloud data by deleting your account',
        'bodyTa':
            '• உங்கள் ஜாதகங்கள் Firebase Firestore இல் பாதுகாப்பாக சேமிக்கப்படும்\n• Google Firebase Authentication மூலம் உள்நுழைவு பாதுகாப்பு\n• உங்கள் தரவு மூன்றாம் தரப்பினருக்கு விற்கப்படாது\n• கணக்கை நீக்குவதன் மூலம் cloud தரவை நீக்கலாம்',
      },
      {
        'icon': '🌍',
        'titleSi': 'Nominatim / OSM සේවාව',
        'titleEn': 'Nominatim / OSM Service',
        'titleTa': 'Nominatim / OSM சேவை',
        'bodySi':
            'ස්ථාන සෙවීමේදී OpenStreetMap Nominatim (nominatim.openstreetmap.org) නොමිලේ භාවිතා කෙරේ. ඔබ ඇතුළත් කරන ස්ථාන නාමය (plain text) Nominatim වෙත යවනු ලැබේ. Nominatim හි Privacy Policy: https://osmfoundation.org/wiki/Privacy_Policy',
        'bodyEn':
            'Place search uses OpenStreetMap Nominatim (nominatim.openstreetmap.org) free geocoding. The place name you type is sent to Nominatim. See their policy: https://osmfoundation.org/wiki/Privacy_Policy',
        'bodyTa':
            'இட தேடல் OpenStreetMap Nominatim (nominatim.openstreetmap.org) இலவச geocoding பயன்படுத்துகிறது. நீங்கள் தட்டச்சு செய்யும் இட பெயர் Nominatim க்கு அனுப்பப்படும். அவர்கள் கொள்கை: https://osmfoundation.org/wiki/Privacy_Policy',
      },
      {
        'icon': '📍',
        'titleSi': 'ස්ථාන Auto-Detect',
        'titleEn': 'Location Auto-Detection',
        'titleTa': 'இட தன்னியக்க கண்டறிவு',
        'bodySi':
            'ඇප් ආරම්භයේදී ip-api.com හරහා ඔබේ IP ලිපිනය මත පදනම්ව රට, නගරය, timezone සහ approximate lat/lon ලබා ගනී. ඔබේ නිශ්චිත GPS ලොකේෂන් ලබා නොගනී. ip-api.com Privacy Policy: https://ip-api.com/docs/legal',
        'bodyEn':
            'On startup, the app uses ip-api.com to detect your country, city, timezone, and approximate lat/lon from your IP address. No precise GPS is accessed. ip-api.com Privacy Policy: https://ip-api.com/docs/legal',
        'bodyTa':
            'தொடக்கத்தில், ip-api.com மூலம் உங்கள் IP முகவரியிலிருந்து நாடு, நகரம், timezone மற்றும் தோராயமான lat/lon கண்டறியப்படும். துல்லியமான GPS அணுகல் இல்லை. ip-api.com கொள்கை: https://ip-api.com/docs/legal',
      },
      {
        'icon': '📢',
        'titleSi': 'දැන්වීම් (Ads)',
        'titleEn': 'Advertisements',
        'titleTa': 'விளம்பரங்கள்',
        'bodySi':
            'ඇප් එකේ Google AdMob / in-app දැන්වීම් ඇතුළත් විය හැකිය. AdMob Google LLC හි Privacy Policy යටතේ ක්‍රියාත්මක වේ. ඔබේ ad preferences Google Settings හරහා කළමනාකරණය කළ හැකිය.',
        'bodyEn':
            'The app may include Google AdMob / in-app advertisements. AdMob operates under Google LLC\'s Privacy Policy. You can manage ad preferences via Google Settings.',
        'bodyTa':
            'இந்த செயலியில் Google AdMob / in-app விளம்பரங்கள் இருக்கலாம். AdMob Google LLC இன் Privacy Policy இன் கீழ் செயல்படுகிறது.',
      },
      {
        'icon': '👶',
        'titleSi': 'ළමා රහස්‍යතාව',
        'titleEn': "Children's Privacy",
        'titleTa': 'குழந்தைகள் தனியுரிமை',
        'bodySi':
            'Echo Lanka Horascop 13 වසරට අඩු ළමුන්ගෙන් දත්ත හිතාමතාවම එකතු නොකරයි. ඔබ ළමා දත්ත ඇතුළත් කර ඇතැයි ඔබ හට සිතේ නම්, support@echolanka.app ලිපිනයෙන් අප හා සම්බන්ධ වන්න.',
        'bodyEn':
            'Echo Lanka Horascop does not knowingly collect data from children under 13. If you believe such data was entered, contact support@echolanka.app.',
        'bodyTa':
            'Echo Lanka Horascop 13 வயதிற்கு கீழான குழந்தைகளிடம் தரவு சேகரிப்பதில்லை. support@echolanka.app ஐ தொடர்பு கொள்ளுங்கள்.',
      },
      {
        'icon': '✉️',
        'titleSi': 'සම්බන්ධ වන්න',
        'titleEn': 'Contact',
        'titleTa': 'தொடர்பு கொள்ளுங்கள்',
        'bodySi': 'ඔබේ Privacy ගැටළු සඳහා:\n📧 support@echolanka.app\n🌐 https://echolanka.app',
        'bodyEn': 'For privacy concerns:\n📧 support@echolanka.app\n🌐 https://echolanka.app',
        'bodyTa':
            'தனியுரிமை கவலைகளுக்கு:\n📧 support@echolanka.app\n🌐 https://echolanka.app',
      },
    ];

    return Scaffold(
      backgroundColor: const Color(0xFF070B19),
      appBar: AppBar(
        backgroundColor: const Color(0xFF070B19),
        elevation: 0,
        iconTheme: const IconThemeData(color: Color(0xFFF5C451)),
        title: Text(
          isSi ? '🔒 රහස්‍යතා ප්‍රතිපත්තිය' : isTa ? '🔒 தனியுரிமைக் கொள்கை' : '🔒 Privacy Policy',
          style: const TextStyle(color: Color(0xFFFDE68A), fontWeight: FontWeight.bold),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(18),
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            margin: const EdgeInsets.only(bottom: 20),
            decoration: BoxDecoration(
              color: const Color(0xFF131C3D),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: const Color(0x60F5C451)),
            ),
            child: Text(
              isSi
                  ? 'Echo Lanka Horascop ඔබේ රහස්‍යතාවය සහ දත්ත ආරක්ෂාව ගැන කැකෑසී ශෝ. මෙම ප්‍රතිපත්තිය ඔබේ දත්ත භාවිතය පිළිබඳ විස්තර ලබා දේ.\n\nඅවසාන යාවත්කාලීනය: 2026 දෙසැම්බර් 19'
                  : isTa
                      ? 'Echo Lanka Horascop உங்கள் தனியுரிமையை மதிக்கிறது. இந்தக் கொள்கை உங்கள் தரவு பயன்பாட்டை விவரிக்கிறது.\n\nகடைசியாக புதுப்பிக்கப்பட்டது: 19 டிசம்பர் 2026'
                      : 'Echo Lanka Horascop values your privacy and data security. This policy explains how your data is used.\n\nLast updated: December 19, 2026',
              style: const TextStyle(fontSize: 13, color: Color(0xFF94A3B8), height: 1.5),
            ),
          ),
          ...sections.map((s) => Container(
                margin: const EdgeInsets.only(bottom: 14),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: const Color(0xD1101730),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: const Color(0x33F5C451)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(s['icon']!, style: const TextStyle(fontSize: 20)),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            isSi ? s['titleSi']! : isTa ? s['titleTa']! : s['titleEn']!,
                            style: const TextStyle(fontSize: 14.5, fontWeight: FontWeight.bold, color: Color(0xFFFDE68A)),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Text(
                      isSi ? s['bodySi']! : isTa ? s['bodyTa']! : s['bodyEn']!,
                      style: const TextStyle(fontSize: 12.5, color: Color(0xFFCBD5E1), height: 1.55),
                    ),
                  ],
                ),
              )),
          const SizedBox(height: 20),
          Center(
            child: Text(
              '© 2026 Echo Lanka Horascop · All rights reserved',
              style: const TextStyle(fontSize: 11, color: Color(0xFF64748B)),
            ),
          ),
          const SizedBox(height: 30),
        ],
      ),
    );
  }
}

// ─── TERMS AND CONDITIONS PAGE ────────────────────────────────────────────────

class TermsAndConditionsPage extends StatelessWidget {
  final AppLang lang;
  const TermsAndConditionsPage({super.key, required this.lang});

  @override
  Widget build(BuildContext context) {
    final l = lang;
    final isSi = l == AppLang.si;
    final isTa = l == AppLang.ta;

    final sections = <Map<String, String>>[
      {
        'icon': '1️⃣',
        'titleSi': 'සේවය ගැන',
        'titleEn': 'About the Service',
        'titleTa': 'சேவையைப் பற்றி',
        'bodySi':
            'Echo Lanka Horascop යනු NASA JPL Horizons ephemeris දත්ත ඇසුරෙන් ශ්‍රී ලාංකික වෛදික ජ්‍යෝතිෂ් (Jyotisha) කේන්දර ගණනය කිරීමේ ඇප් එකකි. ලබාදෙන ජ්‍යෝතිෂ් ඵල විනෝදාත්මක හා අධ්‍යාපනික අරමුණු සඳහා පමණි.',
        'bodyEn':
            'Echo Lanka Horascop is a Vedic astrology (Jyotisha) chart generation app using NASA JPL Horizons ephemeris data. All astrological predictions are for entertainment and educational purposes only.',
        'bodyTa':
            'Echo Lanka Horascop என்பது NASA JPL Horizons தரவுகளைப் பயன்படுத்தி வேத ஜோதிட ஜாதக கணிப்பு செயலி. வழங்கப்படும் ஜோதிட பலன்கள் பொழுதுபோக்கு மற்றும் கல்வி நோக்கங்களுக்காக மட்டுமே.',
      },
      {
        'icon': '2️⃣',
        'titleSi': 'ජ්‍යෝතිෂ් ඵල වගකීම',
        'titleEn': 'Astrological Disclaimer',
        'titleTa': 'ஜோதிட மறுப்பு',
        'bodySi':
            'ඔබේ ජ්‍යෝතිෂ් ඵල ඔබේ ජීවිත තීරණ, වෛද්‍ය, නීතිමය, මූල්‍ය හෝ ආගමික කටයුතු සඳහා ප්‍රධාන ලෙස භාවිතා නොකළ යුතුය. Echo Lanka Horascop ඒ සඳහා කිසිදු වගකීමක් නොදරයි.',
        'bodyEn':
            'Astrological readings should not be used as the primary basis for life decisions, medical, legal, financial, or religious matters. Echo Lanka Horascop bears no liability for such use.',
        'bodyTa':
            'ஜோதிட பலன்கள் உயிர் முடிவுகள், மருத்துவம், சட்டம், நிதி அல்லது மத விஷயங்களுக்கு முதன்மை அடிப்படையாக பயன்படுத்தக்கூடாது. Echo Lanka Horascop அதற்கு எந்த பொறுப்பும் ஏற்காது.',
      },
      {
        'icon': '3️⃣',
        'titleSi': 'ගිණුම සහ ප්‍රවේශය',
        'titleEn': 'Account & Access',
        'titleTa': 'கணக்கு மற்றும் அணுகல்',
        'bodySi':
            '• Google ගිණුමෙන් ලොගින් වීම සඳහා Google LLC හි Terms of Service ද අදාළ වේ\n• Guest Mode හිදී දත්ත Cloud හි සුරකිය නොහැකිය\n• ඔබේ ගිණුම නීත්‍යානුකූලව වෙනත් කෙනෙකු සමඟ බෙදා ගත නොහැකිය',
        'bodyEn':
            '• Google Sign-In is also governed by Google LLC\'s Terms of Service\n• Guest Mode does not support cloud saving\n• You may not share your account credentials with others',
        'bodyTa':
            '• Google Sign-In ஆனது Google LLC இன் Terms of Service ஆல் நிர்வகிக்கப்படுகிறது\n• Guest Mode இல் cloud சேமிப்பு இல்லை\n• உங்கள் கணக்கை மற்றவர்களுடன் பகிர்ந்துகொள்ளக்கூடாது',
      },
      {
        'icon': '4️⃣',
        'titleSi': 'PDF බාගැනීම සහ Share',
        'titleEn': 'PDF Download & Share',
        'titleTa': 'PDF பதிவிறக்கம் மற்றும் பகிர்வு',
        'bodySi':
            'PDF බාගැනීමේ feature unlock කිරීමට Share requirements සපුරාලිය යුතුය. ඔබ Share කරන content Echo Lanka Horascop ජ්‍යෝතිෂ් ඵල ගැන නිවැරදි ලෙස නිරූපණය කළ යුතුය.',
        'bodyEn':
            'PDF unlock requires completing share requirements. Shared content must accurately represent Echo Lanka Horascop astrological readings.',
        'bodyTa':
            'PDF தளர்வுக்கு பகிர்வு தேவைகளை பூர்த்தி செய்யவும். பகிரப்படும் உள்ளடக்கம் Echo Lanka Horascop பலன்களை சரியாக பிரதிநிதித்துவம் செய்ய வேண்டும்.',
      },
      {
        'icon': '5️⃣',
        'titleSi': 'Intellectual Property',
        'titleEn': 'Intellectual Property',
        'titleTa': 'அறிவுசார் சொத்துரிமை',
        'bodySi':
            'Echo Lanka Horascop ඇප්, UI design, astrology engine algorithm, translations සහ සියළු content © 2026 Echo Lanka Horascop. All rights reserved. ඔබට permission නොමැතිව duplicate, reverse-engineer හෝ redistribute කළ නොහැකිය.',
        'bodyEn':
            'The Echo Lanka Horascop app, UI design, astrology engine algorithms, translations, and all content are © 2026 Echo Lanka Horascop. All rights reserved. No duplication, reverse-engineering, or redistribution without permission.',
        'bodyTa':
            'Echo Lanka Horascop செயலி, UI வடிவமைப்பு, ஜோதிட engine algorithm, மொழிபெயர்ப்புகள் மற்றும் அனைத்து உள்ளடக்கமும் © 2026 Echo Lanka Horascop. அனைத்து உரிமைகளும் பாதுகாக்கப்பட்டுள்ளன.',
      },
      {
        'icon': '6️⃣',
        'titleSi': 'ගාස්තු / In-App Purchases',
        'titleEn': 'Fees / In-App Purchases',
        'titleTa': 'கட்டணங்கள் / In-App Purchases',
        'bodySi':
            'Echo Lanka Horascop දැනට නොමිලේ ලබා ගත හැකිය. ඉදිරි Premium features හෝ in-app purchases හඳුන්වා දෙන්නේ නම් ඊට පෙර ඔබට දැනුම් දෙනු ලැබේ.',
        'bodyEn':
            'Echo Lanka Horascop is currently free. If premium features or in-app purchases are introduced, users will be notified in advance.',
        'bodyTa':
            'Echo Lanka Horascop தற்போது இலவசம். Premium features அல்லது in-app purchases அறிமுகப்படுத்தப்பட்டால், முன்கூட்டியே அறிவிக்கப்படும்.',
      },
      {
        'icon': '7️⃣',
        'titleSi': 'ගිවිසුම් වෙනස් කිරීම',
        'titleEn': 'Changes to Terms',
        'titleTa': 'விதிமுறைகள் மாற்றங்கள்',
        'bodySi':
            'Echo Lanka Horascop මෙම ගිවිසුම් ඕනෑම අවස්ථාවක යාවත්කාලීන කිරීමේ අයිතිය රක්ෂිතය. යාවත්කාලීන ගිවිසුම් ඇප් හි ප්‍රකාශ කෙරෙනු ඇත. ඇප් භාවිතා කිරීම දිගටම කළ හොත් ඔබ නව ගිවිසුම් පිළිගන්නා ලෙස සලකනු ලැබේ.',
        'bodyEn':
            'Echo Lanka Horascop reserves the right to update these terms at any time. Updated terms will be published in the app. Continued use constitutes acceptance of updated terms.',
        'bodyTa':
            'Echo Lanka Horascop எந்த நேரத்திலும் இந்த விதிமுறைகளை புதுப்பிக்கும் உரிமையை வைத்திருக்கிறது. தொடர்ந்து பயன்படுத்துவது புதுப்பிக்கப்பட்ட விதிமுறைகளை ஏற்றுக்கொள்வதாக கருதப்படும்.',
      },
      {
        'icon': '8️⃣',
        'titleSi': 'නීති බලපෑම',
        'titleEn': 'Governing Law',
        'titleTa': 'ஆளும் சட்டம்',
        'bodySi': 'මෙම ගිවිසුම් ශ්‍රී ලංකා නීතිය යටතේ ශාසිත වේ.',
        'bodyEn': 'These terms are governed by the laws of Sri Lanka.',
        'bodyTa': 'இந்த விதிமுறைகள் இலங்கை சட்டத்தின் கீழ் ஆளப்படுகின்றன.',
      },
      {
        'icon': '📧',
        'titleSi': 'සම්බන්ධ වන්න',
        'titleEn': 'Contact',
        'titleTa': 'தொடர்பு',
        'bodySi': '📧 support@echolanka.app\n🌐 https://echolanka.app',
        'bodyEn': '📧 support@echolanka.app\n🌐 https://echolanka.app',
        'bodyTa': '📧 support@echolanka.app\n🌐 https://echolanka.app',
      },
    ];

    return Scaffold(
      backgroundColor: const Color(0xFF070B19),
      appBar: AppBar(
        backgroundColor: const Color(0xFF070B19),
        elevation: 0,
        iconTheme: const IconThemeData(color: Color(0xFFF5C451)),
        title: Text(
          isSi ? '📜 කොන්දේසි සහ ගිවිසුම්' : isTa ? '📜 விதிமுறைகளும் நிபந்தனைகளும்' : '📜 Terms & Conditions',
          style: const TextStyle(color: Color(0xFFFDE68A), fontWeight: FontWeight.bold),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(18),
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            margin: const EdgeInsets.only(bottom: 20),
            decoration: BoxDecoration(
              color: const Color(0xFF131C3D),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: const Color(0x60F5C451)),
            ),
            child: Text(
              isSi
                  ? 'Echo Lanka Horascop ඇප් භාවිතා කිරීමෙන් ඔබ මෙම කොන්දේසි සහ ගිවිසුම් පිළිගන්නා ලෙස සලකනු ලැබේ. කරුණාකර ඒවා කියවා තේරුම් ගන්න.\n\nඅවසාන යාවත්කාලීනය: 2026 දෙසැම්බර් 19'
                  : isTa
                      ? 'Echo Lanka Horascop செயலியை பயன்படுத்துவதன் மூலம், இந்த விதிமுறைகளை ஏற்றுக்கொள்கிறீர்கள்.\n\nகடைசியாக புதுப்பிக்கப்பட்டது: 19 டிசம்பர் 2026'
                      : 'By using Echo Lanka Horascop, you agree to these Terms and Conditions. Please read them carefully.\n\nLast updated: December 19, 2026',
              style: const TextStyle(fontSize: 13, color: Color(0xFF94A3B8), height: 1.5),
            ),
          ),
          ...sections.map((s) => Container(
                margin: const EdgeInsets.only(bottom: 14),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: const Color(0xD1101730),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: const Color(0x33F5C451)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(s['icon']!, style: const TextStyle(fontSize: 20)),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            isSi ? s['titleSi']! : isTa ? s['titleTa']! : s['titleEn']!,
                            style: const TextStyle(fontSize: 14.5, fontWeight: FontWeight.bold, color: Color(0xFFFDE68A)),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Text(
                      isSi ? s['bodySi']! : isTa ? s['bodyTa']! : s['bodyEn']!,
                      style: const TextStyle(fontSize: 12.5, color: Color(0xFFCBD5E1), height: 1.55),
                    ),
                  ],
                ),
              )),
          const SizedBox(height: 20),
          Center(
            child: Text(
              '© 2026 Echo Lanka Horascop · All rights reserved',
              style: const TextStyle(fontSize: 11, color: Color(0xFF64748B)),
            ),
          ),
          const SizedBox(height: 30),
        ],
      ),
    );
  }
}
