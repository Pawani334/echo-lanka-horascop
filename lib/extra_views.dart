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
  final _questionCtrl = TextEditingController();
  DateTime _selectedDate = DateTime.now();
  TimeOfDay _selectedTime = TimeOfDay.now();
  int _placeIdx = 0;

  static const _places = <Map<String, dynamic>>[
    {'name': 'Colombo, Sri Lanka', 'si': 'කොළඹ', 'lat': 6.9271, 'lon': 79.8612},
    {'name': 'Kandy, Sri Lanka', 'si': 'මහනුවර', 'lat': 7.2906, 'lon': 80.6337},
    {'name': 'Galle, Sri Lanka', 'si': 'ගාල්ල', 'lat': 6.0535, 'lon': 80.2210},
    {'name': 'Kurunegala, Sri Lanka', 'si': 'කුරුණෑගල', 'lat': 7.4863, 'lon': 80.3623},
    {'name': 'Ratnapura, Sri Lanka', 'si': 'රත්නපුර', 'lat': 6.6828, 'lon': 80.4024},
    {'name': 'Anuradhapura, Sri Lanka', 'si': 'අනුරාධපුරය', 'lat': 8.3114, 'lon': 80.4037},
    {'name': 'Jaffna, Sri Lanka', 'si': 'යාපනය', 'lat': 9.6615, 'lon': 80.0255},
    {'name': 'Batticaloa, Sri Lanka', 'si': 'මඩකලපුව', 'lat': 7.7310, 'lon': 81.6747},
    {'name': 'Mahiyanganaya, Sri Lanka', 'si': 'මහියංගනය', 'lat': 7.3333, 'lon': 81.0000},
  ];

  @override
  void initState() {
    super.initState();
    _calcChart(useNow: true);
  }

  @override
  void dispose() {
    _questionCtrl.dispose();
    super.dispose();
  }

  Future<void> _calcChart({bool useNow = false}) async {
    setState(() => _loading = true);
    if (useNow) {
      _selectedDate = DateTime.now();
      _selectedTime = TimeOfDay.now();
    }
    final dob =
        '${_selectedDate.year}-${_selectedDate.month.toString().padLeft(2, '0')}-${_selectedDate.day.toString().padLeft(2, '0')}';
    final tob =
        '${_selectedTime.hour.toString().padLeft(2, '0')}:${_selectedTime.minute.toString().padLeft(2, '0')}';
    final place = _places[_placeIdx];
    final res = await AstrologyEngine.calculate(
      name: _questionCtrl.text.trim().isEmpty ? 'තත්කාල කේන්දරය' : _questionCtrl.text.trim(),
      dob: dob,
      tob: tob,
      placeName: place['name'] as String,
      lat: place['lat'] as double,
      lon: place['lon'] as double,
      tz: 5.5,
      tzNote: 'SLST UTC +5:30',
    );
    if (mounted) {
      setState(() {
        _chart = res;
        _loading = false;
      });
    }
  }

  String _buildPrashnaVerdict(HoroscopeResult c, AppLang l) {
    final lagnaHouse = c.lagna.rashiIdx;
    final moon = c.planets['Moon']!;
    final jup = c.planets['Jupiter']!;
    final ven = c.planets['Venus']!;
    final sat = c.planets['Saturn']!;
    final mars = c.planets['Mars']!;

    final moonHouse = ((moon.rashiIdx - lagnaHouse) % 12) + 1;
    final jupHouse = ((jup.rashiIdx - lagnaHouse) % 12) + 1;
    final venHouse = ((ven.rashiIdx - lagnaHouse) % 12) + 1;
    final satHouse = ((sat.rashiIdx - lagnaHouse) % 12) + 1;
    final marsHouse = ((mars.rashiIdx - lagnaHouse) % 12) + 1;

    int score = 60;
    if ([1, 4, 5, 7, 9, 10, 11].contains(moonHouse)) score += 15;
    if ([6, 8, 12].contains(moonHouse)) score -= 18;
    if ([1, 4, 5, 7, 9, 10, 11].contains(jupHouse)) score += 15;
    if ([1, 4, 5, 7, 9, 10, 11].contains(venHouse)) score += 8;
    if ([1, 6, 8, 12].contains(satHouse)) score -= 10;
    if ([6, 8, 12].contains(marsHouse)) score -= 8;
    score = score.clamp(25, 96);

    final q = _questionCtrl.text.trim();
    final isPositive = score >= 62;
    final moonRashi = I18n.rashis[moon.rashiIdx][l.name] ?? '';
    final jupRashi = I18n.rashis[jup.rashiIdx][l.name] ?? '';

    if (l == AppLang.si) {
      final header = q.isNotEmpty ? 'ප්‍රශ්නය: "$q"\n\n' : '';
      final outcome = isPositive
          ? '✅ සාර්ථකත්ව ප්‍රතිශතය: $score% (සුබ ප්‍රතිඵල පෙන්වයි)'
          : '⚠️ සාර්ථකත්ව ප්‍රතිශතය: $score% (ප්‍රමාද හෝ බාධා පෙන්වයි — ඉවසීමෙන් කටයුතු කරන්න)';
      final detail = isPositive
          ? 'තත්කාල ලග්නයෙන් $moonHouse වැන්නේ සඳු ($moonRashi) සහ $jupHouse වැන්නේ ගුරු ($jupRashi) පිහිටීම නිසා ඔබ සිතන කාරණය ක්‍රමයෙන් සාර්ථක වීමේ ඉහළ හැකියාවක් ඇත. සුබ හෝරාවක කටයුතු ආරම්භ කිරීමෙන් ඉක්මන් ප්‍රතිඵල ලැබේ.'
          : 'තත්කාල සටහනේ සඳු $moonHouse වැන්නේ ($moonRashi) සහ ශනි $satHouse වැන්නේ පිහිටීම නිසා මේ මොහොතේ ඉක්මන් තීරණ ගැනීමෙන් වළකින්න. දින කිහිපයක් ඉවසා සුබ නැකතකින් නැවත උත්සාහ කිරීම වඩාත් සුදුසුය.';
      return '$header$outcome\n\n$detail';
    } else if (l == AppLang.ta) {
      final header = q.isNotEmpty ? 'கேள்வி: "$q"\n\n' : '';
      final outcome = isPositive
          ? '✅ வெற்றி வாய்ப்பு: $score% (சுப பலன்)'
          : '⚠️ வெற்றி வாய்ப்பு: $score% (சற்று தாமதம் — பொறுமையுடன் செயல்படவும்)';
      final detail =
          'தத்கால லக்னத்தில் சந்திரன் $moonHouse-ஆம் வீட்டில் ($moonRashi) மற்றும் குரு $jupHouse-ஆம் வீட்டில் ($jupRashi) உள்ளனர்.';
      return '$header$outcome\n\n$detail';
    } else {
      final header = q.isNotEmpty ? 'Question: "$q"\n\n' : '';
      final outcome = isPositive
          ? '✅ Favorable Outcome Score: $score% (Positive Indications)'
          : '⚠️ Favorable Outcome Score: $score% (Delays / Caution Advised)';
      final detail = isPositive
          ? 'In this Thathkala chart, Moon in house $moonHouse ($moonRashi) and Jupiter in house $jupHouse ($jupRashi) indicate steady progress and favorable support for your inquiry.'
          : 'Moon in house $moonHouse ($moonRashi) and Saturn in house $satHouse suggest temporary obstacles. Wait for an auspicious Hora before taking major action.';
      return '$header$outcome\n\n$detail';
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = widget.lang;
    final topics = l == AppLang.si
        ? ['රැකියාව / ව්‍යාපාර', 'විවාහය / සම්බන්ධතා', 'මුදල් / ණය', 'විදේශ ගමන්', 'නැතිවූ දෙයක්']
        : ['Career / Business', 'Marriage / Love', 'Finance', 'Foreign Travel', 'Lost Item'];

    return Column(
      children: [
        _sectionCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Wrap(
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 10,
                runSpacing: 8,
                children: [
                  Text(
                    '🕒 ${I18n.t(l, 'navThathkala')}',
                    style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold, color: Color(0xFFFDE68A)),
                  ),
                  OutlinedButton.icon(
                    onPressed: _loading ? null : () => _calcChart(useNow: true),
                    icon: const Icon(Icons.my_location, size: 15),
                    label: Text(l == AppLang.si ? 'දැන් වේලාව ගන්න' : 'Use Current Time'),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                l == AppLang.si
                    ? 'උපන් වේලාව නොදන්නා විට හෝ හදිසි ප්‍රශ්නයකට (ප්‍රශ්න කේන්දරය) පිළිතුරු බැලීමට ඔබේ ප්‍රශ්නය, දිනය, වේලාව සහ ස්ථානය තෝරා පහත බොත්තම ඔබන්න.'
                    : 'Cast a Horary (Prashna) chart for the exact moment of your question. Enter your question, date, time, and location below.',
                style: const TextStyle(fontSize: 12.5, color: Color(0xFF94A3B8)),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _questionCtrl,
                decoration: InputDecoration(
                  labelText: l == AppLang.si ? 'ඔබේ ප්‍රශ්නය (Prashna Question)' : 'Your Question',
                  hintText: l == AppLang.si
                      ? 'උදා: මගේ අලුත් ව්‍යාපාරය සාර්ථක වෙයිද?'
                      : 'e.g. Will my new venture succeed?',
                  filled: true,
                  fillColor: const Color(0xBF070B19),
                  isDense: true,
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                ),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: topics
                    .map(
                      (t) => ActionChip(
                        label: Text(t, style: const TextStyle(fontSize: 11.5)),
                        backgroundColor: const Color(0xFF151C38),
                        onPressed: () => setState(() => _questionCtrl.text = t),
                      ),
                    )
                    .toList(),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: [
                  OutlinedButton.icon(
                    onPressed: () async {
                      final picked = await showDatePicker(
                        context: context,
                        initialDate: _selectedDate,
                        firstDate: DateTime(1950),
                        lastDate: DateTime(2100),
                      );
                      if (picked != null) setState(() => _selectedDate = picked);
                    },
                    icon: const Icon(Icons.calendar_today, size: 15),
                    label: Text(
                      '${_selectedDate.year}-${_selectedDate.month.toString().padLeft(2, '0')}-${_selectedDate.day.toString().padLeft(2, '0')}',
                    ),
                  ),
                  OutlinedButton.icon(
                    onPressed: () async {
                      final picked = await showTimePicker(
                        context: context,
                        initialTime: _selectedTime,
                      );
                      if (picked != null) setState(() => _selectedTime = picked);
                    },
                    icon: const Icon(Icons.access_time, size: 15),
                    label: Text(
                      '${_selectedTime.hour.toString().padLeft(2, '0')}:${_selectedTime.minute.toString().padLeft(2, '0')}',
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                    decoration: BoxDecoration(
                      color: const Color(0xBF070B19),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: const Color(0x33FFFFFF)),
                    ),
                    child: DropdownButtonHideUnderline(
                      child: DropdownButton<int>(
                        value: _placeIdx,
                        dropdownColor: const Color(0xFF101730),
                        items: List.generate(
                          _places.length,
                          (i) => DropdownMenuItem(
                            value: i,
                            child: Text(
                              l == AppLang.si
                                  ? '${_places[i]['si']} (${_places[i]['name']})'
                                  : _places[i]['name'] as String,
                              style: const TextStyle(fontSize: 12.5),
                            ),
                          ),
                        ),
                        onChanged: (v) {
                          if (v != null) setState(() => _placeIdx = v);
                        },
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: _loading ? null : () => _calcChart(useNow: false),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFF5C451),
                    foregroundColor: const Color(0xFF090D1E),
                    padding: const EdgeInsets.symmetric(vertical: 13),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                  icon: const Icon(Icons.auto_awesome, size: 18),
                  label: Text(
                    l == AppLang.si
                        ? '✨ තත්කාල කේන්දරය සහ පිළිතුර සාදන්න'
                        : '✨ Generate Thathkala Chart & Answer',
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                  ),
                ),
              ),
            ],
          ),
        ),
        if (_loading)
          const Center(child: Padding(padding: EdgeInsets.all(30), child: CircularProgressIndicator()))
        else if (_chart != null) ...[
          _sectionCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l == AppLang.si ? '🔮 තත්කාල ප්‍රශ්න පිළිතුර' : '🔮 Thathkala Prashna Answer',
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15.5, color: Color(0xFF6EE7B7)),
                ),
                const SizedBox(height: 8),
                Text(
                  _buildPrashnaVerdict(_chart!, l),
                  style: const TextStyle(fontSize: 13.5, height: 1.55),
                ),
              ],
            ),
          ),
          _sectionCard(
            child: LayoutBuilder(
              builder: (context, constraints) {
                final wide = constraints.maxWidth >= 600;
                final d1 = KendaraChartWidget(chart: _chart!, lang: l, isNavamsa: false);
                final d9 = KendaraChartWidget(chart: _chart!, lang: l, isNavamsa: true);
                if (wide) {
                  return Row(children: [Expanded(child: d1), const SizedBox(width: 16), Expanded(child: d9)]);
                }
                return Column(children: [d1, const SizedBox(height: 16), d9]);
              },
            ),
          ),
          _sectionCard(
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
                  style: const TextStyle(fontSize: 13.5, height: 1.5),
                ),
              ],
            ),
          ),
        ],
      ],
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
              final statusLabel = p.rating == 5
                  ? I18n.t(l, 'statusGood')
                  : p.rating == 4
                      ? I18n.t(l, 'statusModerate')
                      : I18n.t(l, 'statusCareful');
              final statusColor = p.rating == 5
                  ? const Color(0xFF34D399)
                  : p.rating == 4
                      ? const Color(0xFFF5C451)
                      : const Color(0xFFFB7185);
              return SizedBox(
                width: 270,
                child: Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: p.rashiIdx == _selectedRashi ? const Color(0x22F5C451) : const Color(0x0AFFFFFF),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: p.rashiIdx == _selectedRashi ? const Color(0xFFF5C451) : const Color(0x28F5C451),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Text(I18n.rashis[p.rashiIdx][l.name]!,
                                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14.5, color: Color(0xFFFDE68A))),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                            decoration: BoxDecoration(
                              color: statusColor.withValues(alpha: 0.2),
                              borderRadius: BorderRadius.circular(999),
                              border: Border.all(color: statusColor.withValues(alpha: 0.6)),
                            ),
                            child: Text(statusLabel,
                                style: TextStyle(color: statusColor, fontSize: 10.5, fontWeight: FontWeight.bold)),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(p.summary[l] ?? '', maxLines: 3, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 12.2, height: 1.4)),
                      const SizedBox(height: 10),
                      OutlinedButton(
                        onPressed: () => setState(() => _selectedRashi = p.rashiIdx),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: const Color(0xFFF5C451),
                          side: const BorderSide(color: Color(0xFFF5C451)),
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                          minimumSize: Size.zero,
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        ),
                        child: Text(I18n.t(l, 'readMore'), style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.bold)),
                      ),
                    ],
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

class AstrologerChatDialog extends StatefulWidget {
  final AppLang lang;
  final HoroscopeResult? currentChart;
  const AstrologerChatDialog({super.key, required this.lang, this.currentChart});

  @override
  State<AstrologerChatDialog> createState() => _AstrologerChatDialogState();
}

class _AstrologerChatDialogState extends State<AstrologerChatDialog> {
  final _ctrl = TextEditingController();
  final List<Map<String, String>> _msgs = [];

  @override
  void initState() {
    super.initState();
    final l = widget.lang;
    _msgs.add({
      'role': 'bot',
      'text': l == AppLang.si
          ? 'ආයුබෝවන්! මම Echo Lanka AI ජ්‍යෝතිෂ්‍ය උපදේශක. කේන්දර, ලග්න, පොරොන්දම්, රැකියා, විවාහ, සෞඛ්‍ය, ඒරාෂ්ටක, රාහු කාලය, සුභ නැකැත් හෝ මැණික් ගැන ඕනෑම ප්‍රශ්නයක් අසන්න.'
          : l == AppLang.ta
              ? 'வணக்கம்! ஜாதகம், லக்னம், திருமணப் பொருத்தம், தொழில், ராகு காலம் அல்லது சுப நேரம் பற்றி கேளுங்கள்.'
              : 'Ayubowan! Ask me anything about your Kendara, Lagna, Career, Marriage, Saturn/Erashtaka, Rahu Kalaya, Subha Nakath, or Gemstones.',
    });
  }

  String _generateSmartReply(String q, AppLang l) {
    final ql = q.toLowerCase();
    final now = DateTime.now();
    final daily = AstrologyEngine.getDailyAstroSummary(now);
    final nak = I18n.nakshatras[daily.nakIdx][l.name]!;
    final c = widget.currentChart;

    // 1. Check if user asked about a specific Rashi / Lagna
    const rashiKeywords = [
      ['mesha', 'aries', 'මේෂ', 'மேஷம்'],
      ['vrishabha', 'taurus', 'වෘෂභ', 'ரிஷபம்'],
      ['mithuna', 'gemini', 'මිථුන', 'மிதுனம்'],
      ['kataka', 'cancer', 'කටක', 'கடகம்'],
      ['simha', 'leo', 'සිංහ', 'சிம்மம்'],
      ['kanya', 'virgo', 'කන්‍යා', 'කන්යා', 'கன்னி'],
      ['tula', 'libra', 'තුලා', 'துலாம்'],
      ['vrishchika', 'scorpio', 'වෘශ්චික', 'விருச்சிகம்'],
      ['dhanu', 'sagittarius', 'ධනු', 'தனுசு'],
      ['makara', 'capricorn', 'මකර', 'மகரம்'],
      ['kumbha', 'aquarius', 'කුම්භ', 'கும்பம்'],
      ['meena', 'pisces', 'මීන', 'மீனம்'],
    ];
    for (var i = 0; i < 12; i++) {
      if (rashiKeywords[i].any((k) => ql.contains(k))) {
        final preds = AstrologyEngine.getDailyLagnaPredictions(now);
        final p = preds[i];
        final r = I18n.rashis[i];
        final gem = l == AppLang.si ? r['gemSi']! : l == AppLang.ta ? r['gemTa']! : r['gemEn']!;
        return l == AppLang.si
            ? '♈ ${r['si']} ලග්නය සඳහා අද පලාපල:\n${p.summary[l]}\n💼 ${p.careerFinance[l]}\n💎 සුබ මැණික: $gem | 🎨 වර්ණය: ${p.luckyColor[l]} | 🔢 අංකය: ${p.luckyNumber}'
            : l == AppLang.ta
                ? '♈ ${r['ta']} இன்றைய பலன்:\n${p.summary[l]}\n💼 ${p.careerFinance[l]}\n💎 ரத்தினம்: $gem'
                : '♈ ${r['en']} Today:\n${p.summary[l]}\n💼 ${p.careerFinance[l]}\n💎 Lucky Gem: $gem | 🎨 ${p.luckyColor[l]} | 🔢 ${p.luckyNumber}';
      }
    }

    // 2. Marriage / Kuja Dosha / Porondam
    if (ql.contains('marri') || ql.contains('විවාහ') || ql.contains('කුජ') || ql.contains('kuja') || ql.contains('porondam') || ql.contains('පොරොන්ද') || ql.contains('திருமண') || ql.contains('ප්‍රේම') || ql.contains('love')) {
      if (c != null) {
        final ven = c.planets['Venus']!;
        return l == AppLang.si
            ? '💑 ඔබේ කේන්දරය අනුව (${c.name}): ශුක්‍ර ${ven.house} වන භාවයේ සිටින අතර, කුජ ${c.marsHouse} වන භාවයේ පිහිටයි (${c.kujaDosha ? "කුජ දෝෂය පවතී - අඟහරුවාදා රතු මල් පූජා සහ පොරොන්දම් පරීක්ෂාව සුදුසුයි" : "කුජ දෝෂය නොමැත - සාමකාමී යුග දිවියක් හිමිවේ"}).'
            : '💑 Based on your chart (${c.name}): Venus is in House ${ven.house} and Mars in House ${c.marsHouse} (${c.kujaDosha ? "Kuja Dosha present - compatibility matching advised" : "No Kuja Dosha - harmonious marriage prospects"}).';
      }
      return l == AppLang.si
          ? '💑 විවාහය සහ පොරොන්දම් පරීක්ෂාව සඳහා වම් පස මෙනුවෙන් "පොරොන්දම්" තෝරා දෙදෙනාගේ උපන් විස්තර ඇතුළත් කරන්න. 36න් ලකුණු සහ කුජ දෝෂය ක්ෂණිකව පෙන්වයි.'
          : '💑 Open "Marriage Porondam" from the left menu to check 36-point Ashtakoota & Kuja Dosha compatibility for both partners.';
    }

    // 3. Career / Job / Money / Wealth
    if (ql.contains('job') || ql.contains('career') || ql.contains('work') || ql.contains('money') || ql.contains('wealth') || ql.contains('රැකියා') || ql.contains('ධන') || ql.contains('මුදල්') || ql.contains('ව්‍යාපාර') || ql.contains('தொழில்')) {
      if (c != null) {
        final jup = c.planets['Jupiter']!;
        final sat = c.planets['Saturn']!;
        return l == AppLang.si
            ? '💼 ඔබේ කේන්දරයේ ගුරු ${jup.house} වන භාවයේත් ශනි ${sat.house} වන භාවයේත් සිටී. වර්තමාන ${I18n.planetName(l, c.currentMaha.planet)} මහා දශාව තුළ කළමනාකරණය, තාක්ෂණය, ව්‍යාපාර හෝ වෘත්තීය අංශවලින් ස්ථාවර දියුණුවක් ලැබේ.'
            : '💼 In your chart, Jupiter is in House ${jup.house} and Saturn in House ${sat.house}. Under your current ${I18n.planetName(l, c.currentMaha.planet)} Dasha, steady planning brings strong career & financial growth.';
      }
      return l == AppLang.si
          ? '💼 රැකියාව හා ධනය පිළිබඳ නිවැරදි විග්‍රහය සඳහා "කේන්දර බැලීම" තුළ ඔබේ උපන් විස්තර ඇතුළත් කරන්න — 10 වන කර්මස්ථානය සහ ගුරු/ශනි බලය අනුව සම්පූර්ණ විස්තරය ලැබේ.'
          : '💼 Enter your birth details in "Birth Chart" to inspect your 10th house of career, Jupiter, Saturn, and Dasha timing.';
    }

    // 4. Saturn / Erashtaka / Apala / Dosha / Remedies
    if (ql.contains('saturn') || ql.contains('shani') || ql.contains('erashtaka') || ql.contains('apala') || ql.contains('dosha') || ql.contains('ශනි') || ql.contains('සෙනසුරු') || ql.contains('ඒරාෂ්ටක') || ql.contains('අපල') || ql.contains('දෝෂ') || ql.contains('පිළියම්') || ql.contains('சனி')) {
      return l == AppLang.si
          ? '🪐 ශනි ඒරාෂ්ටක සහ ග්‍රහ අපල සඳහා: සෙනසුරාදා දිනවල නුග/බෝධියක් වටා තල තෙල් පහන් දල්වන්න, දුගී අයට ආහාර දන් දෙන්න, සහ කරණීය මෙත්ත සූත්‍රය ශ්‍රවණය කරන්න. ඔබේ කේන්දරයේ සම්පූර්ණ පිළියම් "කේන්දර බැලීම" යටතේ බලාගත හැකිය.'
          : '🪐 For Saturn / Erashtaka & planetary Doshas: light sesame-oil lamps on Saturdays, donate food to the needy, and check your personalized remedies card in "Birth Chart" or "Scan Kendara Paper (PRO)".';
    }

    // 5. Health / Education / Foreign Travel
    if (ql.contains('health') || ql.contains('sick') || ql.contains('සෞඛ්‍ය') || ql.contains('ලෙඩ') || ql.contains('ஆரோக்கிய')) {
      return l == AppLang.si
          ? '🩺 සෞඛ්‍යය රැකගැනීමට: ලග්නාධිපති සහ 6 වන භාවය බලවත් කිරීම වැදගත්ය. ප්‍රමාණවත් ජලය, නිසි නින්ද සහ උදෑසන සූර්ය නමස්කාරය/ඇවිදීම ඉතා ගුණදායක වේ.'
          : '🩺 For health vitality: keep a balanced sleep & hydration routine, and strengthen your Lagna Lord through daily morning mindfulness.';
    }
    if (ql.contains('study') || ql.contains('exam') || ql.contains('edu') || ql.contains('අධ්‍යාපන') || ql.contains('විභාග') || ql.contains('கல்வி')) {
      return l == AppLang.si
          ? '📚 අධ්‍යාපන හා විභාග ජය සඳහා: බුධ ග්‍රහයාගේ දිනය වන බදාදා දිනවල සරස්වතී/මෛත්‍රී භාවනාවෙන් පසු පාඩම් කටයුතු අරඹන්න. අද සුභ හෝරාව (${daily.subhaHoras.first}) පාඩම් කිරීමට ඉතා සුබයි.'
          : '📚 For education & exams: Mercury rules Wednesdays and intellect. Study during Subha Hora (${daily.subhaHoras.first}) for maximum focus.';
    }
    if (ql.contains('foreign') || ql.contains('visa') || ql.contains('travel') || ql.contains('abroad') || ql.contains('විදේශ') || ql.contains('රට') || ql.contains('வெளிநா')) {
      return l == AppLang.si
          ? '✈️ විදේශ ගමන් (9 හා 12 භාව / රාහු): කේන්දරයේ 9, 12 භාවාධිපතින් හෝ රාහු බලවත් නම් විදේශ ගමන් සාර්ථක වේ. වීසා හා ගමන් සඳහා සුබ දිනයක් "සුබ නැකැත්" මගින් සොයාගන්න.'
          : '✈️ Foreign travel depends on your 9th & 12th houses and Rahu transit. Use "Subha Nakath" -> Vehicle/Travel to pick the best date for visa/travel.';
    }

    // 6. Gems / Lottery / Numerology / Rahu Kalaya / Nakath / Dasha
    if (ql.contains('gem') || ql.contains('stone') || ql.contains('මැණි') || ql.contains('රත්න') || ql.contains('ரத்தின')) {
      if (c != null) {
        final lr = I18n.rashis[c.lagna.rashiIdx];
        return l == AppLang.si
            ? '💎 ඔබේ ${lr['si']} ලග්නයට සුබ මැණික "${lr['gemSi']}" වන අතර සුබ වර්ණ "${lr['colSi']}" වේ.'
            : '💎 For your ${lr['en']} Lagna, your lucky gemstone is ${lr['gemEn']} and lucky colors are ${lr['colEn']}.';
      }
      return l == AppLang.si
          ? '💎 ඔබේ ලග්නයට ගැළපෙන සුබ මැණික බැලීමට වම් පස මෙනුවෙන් "ඔබට සුභ මැණික් ගල" තෝරන්න.'
          : '💎 Select "Lucky Gemstone" in the sidebar to find the ideal gemstone for your Lagna.';
    }
    if (ql.contains('lottery') || ql.contains('luck') || ql.contains('number') || ql.contains('ලොතරැ') || ql.contains('වාසනා') || ql.contains('අංක')) {
      return l == AppLang.si
          ? '🎯 අද ඔබේ වාසනාවන්ත ලොතරැයි අංක සහ දවසේ වාසනා ප්‍රතිශතය බැලීමට වම් පස මෙනුවෙන් "සුභ ලොතරැයි අංක" හෝ "අද වාසනාව" තෝරන්න.'
          : '🎯 Check "Lucky Lottery Numbers" or "Today\'s Luck" in the sidebar for today\'s personalized numbers.';
    }
    if (ql.contains('rahu') || ql.contains('රාහු') || ql.contains('ராகு')) {
      return l == AppLang.si
          ? '⚠ අද දින රාහු කාලය ${daily.rahuKalaya} වේ. මෙම කාලය තුළ නව සුබ කටයුතු ආරම්භ කිරීමෙන් වළකින්න.'
          : "⚠ Today's Rahu Kalaya is ${daily.rahuKalaya}. Avoid starting new auspicious tasks during this window.";
    }
    if (ql.contains('nakath') || ql.contains('නැක') || ql.contains('මුහුර්ත') || ql.contains('muhur')) {
      return l == AppLang.si
          ? '⭐ අද නැකැත "$nak" (${daily.tithi}) වේ. නිවසක් තැනීම, විවාහ හෝ ව්‍යාපාර සඳහා සුබ වේලාවන් සෙවීමට "සුබ නැකැත්" තෝරන්න.'
          : '⭐ Today Nakshatra is $nak (${daily.tithi}). Open "Subha Nakath" in the sidebar for personalized auspicious times.';
    }
    if (ql.contains('dasha') || ql.contains('දශා') || ql.contains('தசை')) {
      if (c != null) {
        return l == AppLang.si
            ? '⏳ ඔබ දැනට ගත කරන්නේ ${I18n.planetName(l, c.currentMaha.planet)} මහා දශාව තුළ ${I18n.planetName(l, c.currentAntar.planet)} අතුරු දශාවයි.'
            : '⏳ You are currently in ${I18n.planetName(l, c.currentMaha.planet)} Maha Dasha / ${I18n.planetName(l, c.currentAntar.planet)} Antardasha.';
      }
    }

    // 7. Tailored response referencing the user's actual question
    return l == AppLang.si
        ? 'ඔබේ ප්‍රශ්නය ("$q") සම්බන්ධව අද ජ්‍යෝතිෂ්‍ය තත්ත්වය:\n• අද නැකැත: $nak (${daily.tithi})\n• රාහු කාලය: ${daily.rahuKalaya}\n• සුභ හෝරාව: ${daily.subhaHoras.first}\n\nනිවැරදි පුද්ගලික පිළිතුරක් සඳහා කේන්දරය, පොරොන්දම්, රැකියා, විවාහ, මැණික් හෝ ඔබේ ලග්නය (උදා: "මේෂ", "විවාහය", "රැකියාව") සඳහන් කර අසන්න!'
        : l == AppLang.ta
            ? 'உங்கள் கேள்வி ("$q") தொடர்பான இன்றைய நிலை:\n• நட்சத்திரம்: $nak (${daily.tithi})\n• ராகு காலம்: ${daily.rahuKalaya}\n• சுப ஹோரை: ${daily.subhaHoras.first}\n\nலக்னம், திருமணம், தொழில் அல்லது ரத்தினம் பற்றி நேரடியாகக் கேளுங்கள்!'
            : 'Regarding "$q", today\'s alignment:\n• Nakshatra: $nak (${daily.tithi})\n• Rahu Kalaya: ${daily.rahuKalaya}\n• Subha Hora: ${daily.subhaHoras.first}\n\nAsk specifically about your Lagna (e.g. Aries, Leo), Marriage, Career, Saturn/Erashtaka, Health, Education, Foreign Travel, or Gemstones!';
  }

  void _send() {
    final q = _ctrl.text.trim();
    if (q.isEmpty) return;
    _ctrl.clear();
    final reply = _generateSmartReply(q, widget.lang);

    setState(() {
      _msgs.add({'role': 'user', 'text': q});
      _msgs.add({'role': 'bot', 'text': reply});
    });
  }

  @override
  Widget build(BuildContext context) {
    final l = widget.lang;
    return AlertDialog(
      backgroundColor: const Color(0xFF101730),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: const BorderSide(color: Color(0xFFF5C451)),
      ),
      title: Text('🧙 ${I18n.t(l, 'chatAstrologer')}',
          style: const TextStyle(color: Color(0xFFFDE68A), fontSize: 16, fontWeight: FontWeight.bold)),
      content: SizedBox(
        width: 420,
        height: 360,
        child: Column(
          children: [
            Expanded(
              child: ListView.builder(
                itemCount: _msgs.length,
                itemBuilder: (_, i) {
                  final m = _msgs[i];
                  final isUser = m['role'] == 'user';
                  return Align(
                    alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
                    child: Container(
                      margin: const EdgeInsets.only(bottom: 8),
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: isUser ? const Color(0x33F5C451) : const Color(0x14FFFFFF),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(m['text']!, style: const TextStyle(fontSize: 12.8)),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _ctrl,
                    onSubmitted: (_) => _send(),
                    decoration: InputDecoration(
                      hintText: l == AppLang.si ? 'ප්‍රශ්නයක් අසන්න...' : 'Ask a question...',
                      filled: true,
                      fillColor: const Color(0xBF070B19),
                      isDense: true,
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                IconButton(
                  onPressed: _send,
                  icon: const Icon(Icons.send, color: Color(0xFFF5C451)),
                ),
              ],
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(I18n.t(l, 'closeBtn')),
        ),
      ],
    );
  }
}
