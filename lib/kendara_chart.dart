import 'package:flutter/material.dart';
import 'astrology_engine.dart';
import 'i18n.dart';

class KendaraChartWidget extends StatelessWidget {
  final HoroscopeResult chart;
  final AppLang lang;
  final bool isNavamsa;

  const KendaraChartWidget({
    super.key,
    required this.chart,
    required this.lang,
    this.isNavamsa = false,
  });

  // 4x4 South Indian / Sri Lankan grid mapping: row, col -> Rashi index (0..11)
  static const Map<String, int> _cellToRashi = {
    '0-1': 0,  // Mesha
    '0-2': 1,  // Vrishabha
    '0-3': 2,  // Mithuna
    '1-3': 3,  // Kataka
    '2-3': 4,  // Simha
    '3-3': 5,  // Kanya
    '3-2': 6,  // Tula
    '3-1': 7,  // Vrishchika
    '3-0': 8,  // Dhanu
    '2-0': 9,  // Makara
    '1-0': 10, // Kumbha
    '0-0': 11, // Meena
  };

  @override
  Widget build(BuildContext context) {
    final lagnaIdx = isNavamsa ? chart.lagna.navamsaRashiIdx : chart.lagna.rashiIdx;
    final byRashi = List.generate(12, (_) => <Map<String, dynamic>>[]);

    byRashi[lagnaIdx].add({
      'abbr': I18n.planetAbbr(lang, 'Lagna'),
      'isLagna': true,
      'retro': false,
    });

    const core = ['Sun', 'Moon', 'Mars', 'Mercury', 'Jupiter', 'Venus', 'Saturn', 'Rahu', 'Ketu'];
    for (final pName in core) {
      final p = chart.planets[pName];
      if (p == null) continue;
      final idx = isNavamsa ? p.navamsaRashiIdx : p.rashiIdx;
      final retro = p.retrograde && pName != 'Rahu' && pName != 'Ketu';
      byRashi[idx].add({
        'abbr': I18n.planetAbbr(lang, pName) + (retro ? '*' : ''),
        'isLagna': false,
        'retro': retro,
      });
    }

    Widget cellFor(int r, int c) {
      final rashiIdx = _cellToRashi['$r-$c']!;
      final houseNum = ((rashiIdx - lagnaIdx + 12) % 12) + 1;
      final isLagnaCell = rashiIdx == lagnaIdx;
      final rashiName = I18n.rashis[rashiIdx][lang.name] ?? '';

      return Container(
        decoration: BoxDecoration(
          color: isLagnaCell ? const Color(0x22F5C451) : const Color(0xE60A0F22),
          border: Border.all(color: const Color(0x4DF5C451), width: 0.8),
        ),
        padding: const EdgeInsets.all(5),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Flexible(
                  child: Text(
                    rashiName,
                    style: const TextStyle(fontSize: 10, color: Color(0xFF94A3B8)),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                Text(
                  '$houseNum',
                  style: const TextStyle(fontSize: 10, color: Color(0xFF94A3B8)),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Wrap(
              spacing: 3,
              runSpacing: 3,
              children: byRashi[rashiIdx].map((item) {
                final isL = item['isLagna'] as bool;
                final isR = item['retro'] as bool;
                return Container(
                  padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
                  decoration: BoxDecoration(
                    color: isL ? const Color(0x44F5C451) : const Color(0x406366F1),
                    borderRadius: BorderRadius.circular(4),
                    border: Border.all(
                      color: isL
                          ? const Color(0xFFF5C451)
                          : isR
                              ? const Color(0xFFFB7185)
                              : const Color(0x55818CF8),
                    ),
                  ),
                  child: Text(
                    item['abbr'] as String,
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: isL
                          ? const Color(0xFFFDE68A)
                          : isR
                              ? const Color(0xFFFECDD3)
                              : const Color(0xFFE0E7FF),
                    ),
                  ),
                );
              }).toList(),
            ),
          ],
        ),
      );
    }

    return AspectRatio(
      aspectRatio: 1.0,
      child: Container(
        decoration: BoxDecoration(
          border: Border.all(color: const Color(0xFFF5C451), width: 2),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Column(
          children: [
            Expanded(
              child: Row(
                children: [
                  Expanded(child: cellFor(0, 0)),
                  Expanded(child: cellFor(0, 1)),
                  Expanded(child: cellFor(0, 2)),
                  Expanded(child: cellFor(0, 3)),
                ],
              ),
            ),
            Expanded(
              flex: 2,
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      children: [
                        Expanded(child: cellFor(1, 0)),
                        Expanded(child: cellFor(2, 0)),
                      ],
                    ),
                  ),
                  Expanded(
                    flex: 2,
                    child: Container(
                      decoration: BoxDecoration(
                        color: const Color(0x14F5C451),
                        border: Border.all(color: const Color(0x55F5C451), width: 0.8),
                      ),
                      padding: const EdgeInsets.all(8),
                      child: Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              I18n.t(lang, isNavamsa ? 'navamsaCenterText' : 'chartCenterText'),
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                color: Color(0xFFFDE68A),
                                fontWeight: FontWeight.bold,
                                fontSize: 14,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              chart.name,
                              textAlign: TextAlign.center,
                              style: const TextStyle(color: Color(0xFF94A3B8), fontSize: 11),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            Text(
                              '${chart.dob} · ${chart.tob}',
                              textAlign: TextAlign.center,
                              style: const TextStyle(color: Color(0xFF94A3B8), fontSize: 11),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  Expanded(
                    child: Column(
                      children: [
                        Expanded(child: cellFor(1, 3)),
                        Expanded(child: cellFor(2, 3)),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: Row(
                children: [
                  Expanded(child: cellFor(3, 0)),
                  Expanded(child: cellFor(3, 1)),
                  Expanded(child: cellFor(3, 2)),
                  Expanded(child: cellFor(3, 3)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
