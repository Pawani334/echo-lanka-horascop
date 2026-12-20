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

  @override
  void initState() {
    super.initState();
    _calcNow();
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

  @override
  Widget build(BuildContext context) {
    final l = widget.lang;
    return Column(
      children: [
        _sectionCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('🕒 ${I18n.t(l, 'navThathkala')}',
                      style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold, color: Color(0xFFFDE68A))),
                  ElevatedButton.icon(
                    onPressed: _loading ? null : _calcNow,
                    style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFF5C451), foregroundColor: const Color(0xFF090D1E)),
                    icon: const Icon(Icons.refresh, size: 16),
                    label: Text(l == AppLang.si ? 'දැන් වේලාවට සාදන්න' : 'Refresh Now'),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              TextField(
                controller: _questionCtrl,
                decoration: InputDecoration(
                  hintText: l == AppLang.si ? 'ඔබේ ප්‍රශ්නය මෙහි ලියන්න (විකල්ප)...' : 'Enter your Prashna question (optional)...',
                  filled: true,
                  fillColor: const Color(0xBF070B19),
                  isDense: true,
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                ),
              ),
            ],
          ),
        ),
        if (_loading)
          const Center(child: Padding(padding: EdgeInsets.all(30), child: CircularProgressIndicator()))
        else if (_chart != null) ...[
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
  const AstrologerChatDialog({super.key, required this.lang});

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
          ? 'ආයුබෝවන්! මම Echo Lanka AI ජ්‍යෝතිෂ්‍ය උපදේශක. කේන්දර, පොරොන්දම්, රාහු කාලය, සුභ නැකැත් හෝ මැණික් ගැන ඕනෑම ප්‍රශ්නයක් අසන්න.'
          : l == AppLang.ta
              ? 'வணக்கம்! ஜாதகம், திருமணப் பொருத்தம், ராகு காலம் அல்லது சுப நேரம் பற்றி கேளுங்கள்.'
              : 'Ayubowan! Ask me anything about Kendara, Porondam, Rahu Kalaya, Subha Nakath, or Gemstones.',
    });
  }

  void _send() {
    final q = _ctrl.text.trim();
    if (q.isEmpty) return;
    _ctrl.clear();
    final ql = q.toLowerCase();
    final l = widget.lang;
    final daily = AstrologyEngine.getDailyAstroSummary(DateTime.now());
    final nak = I18n.nakshatras[daily.nakIdx][l.name]!;

    String reply;
    if (ql.contains('rahu') || ql.contains('රාහු') || ql.contains('ராகு')) {
      reply = l == AppLang.si
          ? 'අද දින රාහු කාලය ${daily.rahuKalaya} වේ. මෙම කාලය තුළ නව සුබ කටයුතු ආරම්භ කිරීමෙන් වළකින්න.'
          : "Today's Rahu Kalaya is ${daily.rahuKalaya}. Avoid starting new auspicious tasks during this window.";
    } else if (ql.contains('nakath') || ql.contains('නැක') || ql.contains('මුහුර්ත') || ql.contains('muhur')) {
      reply = l == AppLang.si
          ? 'අද නැකැත "$nak" (${daily.tithi}) වේ. ඔබේ ජන්ම දිනයට ගැළපෙන සුබ වේලාවන් සෙවීමට වම් පස මෙනුවෙන් "සුබ නැකැත්" තෝරන්න.'
          : 'Today Nakshatra is $nak (${daily.tithi}). Open "Subha Nakath" from the left menu for personalized auspicious times.';
    } else if (ql.contains('porondam') || ql.contains('පොරොන්ද') || ql.contains('marri') || ql.contains('විවාහ')) {
      reply = l == AppLang.si
          ? 'විවාහ පොරොන්දම් 36න් ගැළපීම සහ කුජ දෝෂය පරීක්ෂා කිරීමට වම් පස මෙනුවෙන් "පොරොන්දම්" තෝරන්න.'
          : 'Select "Marriage Porondam" in the sidebar to check 36-point Ashtakoota & Kuja Dosha compatibility.';
    } else {
      reply = l == AppLang.si
          ? 'අද නැකැත: $nak · රාහු කාලය: ${daily.rahuKalaya} · සුභ හෝරාව: ${daily.subhaHoras.first}. සම්පූර්ණ විස්තර සඳහා වම් පස මෙනුවේ ඇති "කේන්දර බැලීම" හෝ "තත්කාල කේන්දරය" භාවිතා කරන්න.'
          : 'Today: $nak Nakshatra · Rahu Kalaya: ${daily.rahuKalaya} · Subha Hora: ${daily.subhaHoras.first}. Use the sidebar tools for detailed charts!';
    }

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
