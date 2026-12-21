import 'dart:convert';
import 'dart:math' as math;
import 'package:http/http.dart' as http;
import 'i18n.dart';

class PlanetData {
  final String name;
  final double tropicalLon;
  final double siderealLon;
  final int rashiIdx;
  final double degInRashi;
  final String degFormatted;
  final String tropFormatted;
  final int nakIdx;
  final int pada;
  final int house;
  final int navamsaRashiIdx;
  final bool retrograde;
  final String dignity;
  final bool isLagna;

  const PlanetData({
    required this.name,
    required this.tropicalLon,
    required this.siderealLon,
    required this.rashiIdx,
    required this.degInRashi,
    required this.degFormatted,
    required this.tropFormatted,
    required this.nakIdx,
    required this.pada,
    required this.house,
    required this.navamsaRashiIdx,
    required this.retrograde,
    required this.dignity,
    this.isLagna = false,
  });
}

class AntarDashaPeriod {
  final String planet;
  final DateTime start;
  final DateTime end;
  const AntarDashaPeriod({required this.planet, required this.start, required this.end});
}

class MahaDashaPeriod {
  final String planet;
  final int fullYears;
  final DateTime start;
  final DateTime end;
  final List<AntarDashaPeriod> antardashas;
  const MahaDashaPeriod({
    required this.planet,
    required this.fullYears,
    required this.start,
    required this.end,
    required this.antardashas,
  });
}

class ReportPageSection {
  final int pageNumber;
  final Map<AppLang, String> title;
  final Map<AppLang, String> body;

  const ReportPageSection({
    required this.pageNumber,
    required this.title,
    required this.body,
  });
}

class PorondamItem {
  final Map<AppLang, String> title;
  final double score;
  final double maxScore;
  final Map<AppLang, String> detail;
  final bool passed;

  const PorondamItem({
    required this.title,
    required this.score,
    required this.maxScore,
    required this.detail,
    required this.passed,
  });
}

class PorondamResult {
  final HoroscopeResult groom;
  final HoroscopeResult bride;
  final double totalScore;
  final double maxScore;
  final List<PorondamItem> items;
  final Map<AppLang, String> verdict;

  const PorondamResult({
    required this.groom,
    required this.bride,
    required this.totalScore,
    required this.maxScore,
    required this.items,
    required this.verdict,
  });
}

class DailyAstroSummary {
  final int varaIdx;
  final int nakIdx;
  final String tithi;
  final String rahuKalaya;
  final List<String> subhaHoras;
  final String currentHoraPlanet;

  const DailyAstroSummary({
    required this.varaIdx,
    required this.nakIdx,
    required this.tithi,
    required this.rahuKalaya,
    required this.subhaHoras,
    required this.currentHoraPlanet,
  });
}

class DailyRashiPrediction {
  final int rashiIdx;
  final int rating;
  final Map<AppLang, String> summary;
  final Map<AppLang, String> careerFinance;
  final Map<AppLang, String> loveFamily;
  final Map<AppLang, String> health;
  final Map<AppLang, String> remedyTip;
  final Map<AppLang, String> luckyColor;
  final String luckyNumber;
  final String luckyTime;

  const DailyRashiPrediction({
    required this.rashiIdx,
    required this.rating,
    required this.summary,
    required this.careerFinance,
    required this.loveFamily,
    required this.health,
    required this.remedyTip,
    required this.luckyColor,
    required this.luckyNumber,
    required this.luckyTime,
  });
}

class MuhurthaWindow {
  final String dateStr;
  final int varaIdx;
  final int nakIdx;
  final String tithi;
  final String bestTimeWindow;
  final String rahuKalaya;
  final Map<AppLang, String> direction;
  final Map<AppLang, String> guidance;
  final int score;

  const MuhurthaWindow({
    required this.dateStr,
    required this.varaIdx,
    required this.nakIdx,
    required this.tithi,
    required this.bestTimeWindow,
    required this.rahuKalaya,
    required this.direction,
    required this.guidance,
    required this.score,
  });
}

class HoroscopeResult {
  final String name;
  final String dob;
  final String tob;
  final String placeName;
  final double lat;
  final double lon;
  final double tz;
  final String tzNote;
  final String utcTime;
  final String julianDay;
  final String ayanamsa;
  final bool usedJpl;
  final int jplLiveCount;
  final PlanetData lagna;
  final Map<String, PlanetData> planets;
  final String tithi;
  final int varaIdx;
  final List<MahaDashaPeriod> dashas;
  final MahaDashaPeriod currentMaha;
  final AntarDashaPeriod currentAntar;
  final bool kujaDosha;
  final int marsHouse;
  final List<Map<AppLang, String>> yogas;
  final List<ReportPageSection> tenPageReport;

  const HoroscopeResult({
    required this.name,
    required this.dob,
    required this.tob,
    required this.placeName,
    required this.lat,
    required this.lon,
    required this.tz,
    required this.tzNote,
    required this.utcTime,
    required this.julianDay,
    required this.ayanamsa,
    required this.usedJpl,
    required this.jplLiveCount,
    required this.lagna,
    required this.planets,
    required this.tithi,
    required this.varaIdx,
    required this.dashas,
    required this.currentMaha,
    required this.currentAntar,
    required this.kujaDosha,
    required this.marsHouse,
    required this.yogas,
    required this.tenPageReport,
  });
}

class AstrologyEngine {
  static const double _deg2rad = math.pi / 180.0;
  static const double _rad2deg = 180.0 / math.pi;

  /// Historical Sri Lanka Standard Time (SLST) offset:
  /// - Before 1996-05-25 00:00 -> UTC +5:30 (5.5)
  /// - 1996-05-25 00:00 to 1996-10-26 00:00 -> UTC +6:30 (6.5)
  /// - 1996-10-26 00:00 to 2006-04-15 00:00 -> UTC +6:00 (6.0)
  /// - 2006-04-15 00:00 onwards -> UTC +5:30 (5.5)
  static ({double tz, String note}) getSriLankaHistoricalTz(String dob, String tob) {
    try {
      final d = dob.split('-').map(int.parse).toList();
      final t = tob.split(':').map(int.parse).toList();
      final dt = DateTime(d[0], d[1], d[2], t[0], t[1]);

      final p1Start = DateTime(1996, 5, 25, 0, 0);
      final p2Start = DateTime(1996, 10, 26, 0, 0);
      final p3End = DateTime(2006, 4, 15, 0, 0);

      if (!dt.isBefore(p1Start) && dt.isBefore(p2Start)) {
        return (tz: 6.5, note: 'SLST 1996 (May–Oct): UTC +6:30');
      } else if (!dt.isBefore(p2Start) && dt.isBefore(p3End)) {
        return (tz: 6.0, note: 'SLST 1996–2006: UTC +6:00');
      }
      return (tz: 5.5, note: 'SLST Standard: UTC +5:30');
    } catch (_) {
      return (tz: 5.5, note: 'SLST Standard: UTC +5:30');
    }
  }

  static bool isSriLankaCoord(double lat, double lon) {
    return lat >= 5.5 && lat <= 10.2 && lon >= 79.3 && lon <= 82.2;
  }

  static double _norm360(double deg) {
    final x = deg % 360.0;
    return x < 0 ? x + 360.0 : x;
  }

  static String formatDMS(double deg) {
    final d = deg.floor();
    final mFloat = (deg - d) * 60.0;
    final m = mFloat.floor();
    final s = ((mFloat - m) * 60.0).floor();
    return "$d° ${m.toString().padLeft(2, '0')}' ${s.toString().padLeft(2, '0')}\"";
  }

  static double computeJulianDay(DateTime utc) {
    int y = utc.year;
    int m = utc.month;
    final d = utc.day + (utc.hour + utc.minute / 60.0 + utc.second / 3600.0) / 24.0;
    if (m <= 2) {
      y -= 1;
      m += 12;
    }
    final a = y ~/ 100;
    final b = 2 - a + (a ~/ 4);
    return (365.25 * (y + 4716)).floorToDouble() +
        (30.6001 * (m + 1)).floorToDouble() +
        d +
        b -
        1524.5;
  }

  static double computeLahiriAyanamsa(double jd) {
    final t = (jd - 2451545.0) / 36525.0;
    return 23.8530556 + (5029.0966 * t + 1.11113 * t * t) / 3600.0;
  }

  static double computeAscendantTropical(double jd, double lat, double lon) {
    final t = (jd - 2451545.0) / 36525.0;
    double gmst = 280.46061837 +
        360.98564736629 * (jd - 2451545.0) +
        0.000387933 * t * t -
        (t * t * t) / 38710000.0;
    gmst = _norm360(gmst);
    final lst = _norm360(gmst + lon);
    final lstRad = lst * _deg2rad;
    final eps = (23.4392911 - (46.815 * t) / 3600.0) * _deg2rad;
    final latRad = lat * _deg2rad;

    final y = math.cos(lstRad);
    final x = -(math.sin(eps) * math.tan(latRad) + math.cos(eps) * math.sin(lstRad));
    return _norm360(math.atan2(y, x) * _rad2deg);
  }

  static Future<Map<String, Map<String, dynamic>>> _tryJplHorizons(
    DateTime utc,
    double lat,
    double lon,
  ) async {
    const bodies = {
      'Sun': '10',
      'Moon': '301',
      'Mercury': '199',
      'Venus': '299',
      'Mars': '499',
      'Jupiter': '599',
      'Saturn': '699',
      'Uranus': '799',
      'Neptune': '899',
      'Pluto': '999',
    };
    final stop = utc.add(const Duration(hours: 1));
    String fmt(DateTime dt) =>
        '${dt.year}-${dt.month.toString().padLeft(2, '0')}-${dt.day.toString().padLeft(2, '0')} '
        '${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}';

    final startStr = fmt(utc);
    final stopStr = fmt(stop);
    final out = <String, Map<String, dynamic>>{};

    await Future.wait(bodies.entries.map((entry) async {
      try {
        final uri = Uri.https('ssd.jpl.nasa.gov', '/api/horizons.api', {
          'format': 'json',
          'COMMAND': "'${entry.value}'",
          'OBJ_DATA': "'NO'",
          'MAKE_EPHEM': "'YES'",
          'EPHEM_TYPE': "'OBSERVER'",
          'CENTER': "'coord@399'",
          'COORD_TYPE': "'GEODETIC'",
          'SITE_COORD': "'${lon.toStringAsFixed(4)},${lat.toStringAsFixed(4)},0.010'",
          'START_TIME': "'$startStr'",
          'STOP_TIME': "'$stopStr'",
          'STEP_SIZE': "'1 h'",
          'QUANTITIES': "'31'",
        });
        final resp = await http.get(uri).timeout(const Duration(seconds: 6));
        if (resp.statusCode != 200) return;
        final data = jsonDecode(resp.body) as Map<String, dynamic>;
        final txt = (data['result'] ?? '') as String;
        final soe = txt.indexOf(r'$$SOE');
        final eoe = txt.indexOf(r'$$EOE');
        if (soe == -1 || eoe == -1) return;
        final lines = txt
            .substring(soe + 5, eoe)
            .split('\n')
            .map((e) => e.trim())
            .where((e) => e.isNotEmpty)
            .toList();
        if (lines.isEmpty) return;
        final parts0 = lines[0].split(RegExp(r'\s+'));
        final lon0 = double.parse(parts0[parts0.length - 2]);
        bool retro = false;
        if (lines.length >= 2) {
          final parts1 = lines[1].split(RegExp(r'\s+'));
          final lon1 = double.parse(parts1[parts1.length - 2]);
          var diff = lon1 - lon0;
          if (diff > 180) diff -= 360;
          if (diff < -180) diff += 360;
          retro = diff < 0;
        }
        out[entry.key] = {'tropicalLon': _norm360(lon0), 'retrograde': retro};
      } catch (_) {}
    }));
    return out;
  }

  static Map<String, Map<String, dynamic>> _fallbackPlanets(double jd) {
    final d = jd - 2451545.0;
    final t = d / 36525.0;

    final mSun = _norm360(357.52911 + 35999.05029 * t - 0.0001537 * t * t) * _deg2rad;
    final l0Sun = _norm360(280.46646 + 36000.76983 * t + 0.0003032 * t * t);
    final cSun = (1.914602 - 0.004817 * t - 0.000014 * t * t) * math.sin(mSun) +
        (0.019993 - 0.000101 * t) * math.sin(2 * mSun) +
        0.000289 * math.sin(3 * mSun);
    final sunTrop = _norm360(l0Sun + cSun);

    final lp = _norm360(218.3164477 + 481267.88123421 * t);
    final dMoon = _norm360(297.8501921 + 445267.1114034 * t) * _deg2rad;
    final mm = _norm360(134.9633964 + 477198.8675055 * t) * _deg2rad;
    final f = _norm360(93.272095 + 483202.0175233 * t) * _deg2rad;
    final moonTrop = _norm360(
      lp +
          6.289 * math.sin(mm) +
          1.274 * math.sin(2 * dMoon - mm) +
          0.658 * math.sin(2 * dMoon) +
          0.214 * math.sin(2 * mm) -
          0.186 * math.sin(mSun) -
          0.114 * math.sin(2 * f),
    );

    double geoLon(double jdAt, double n0, double i0, double w0, double a, double e, double m0, double n) {
      final dAt = jdAt - 2451545.0;
      final tAt = dAt / 36525.0;
      final mSunAt = _norm360(357.52911 + 35999.05029 * tAt - 0.0001537 * tAt * tAt) * _deg2rad;
      final l0SunAt = _norm360(280.46646 + 36000.76983 * tAt + 0.0003032 * tAt * tAt);
      final cSunAt = (1.914602 - 0.004817 * tAt - 0.000014 * tAt * tAt) * math.sin(mSunAt) +
          (0.019993 - 0.000101 * tAt) * math.sin(2 * mSunAt) +
          0.000289 * math.sin(3 * mSunAt);
      final sunTropAt = _norm360(l0SunAt + cSunAt);
      final meAt = _norm360(357.52911 + 0.98560028 * dAt) * _deg2rad;
      final leAt = _norm360(sunTropAt + 180.0) * _deg2rad;
      final reAt = 1.00014 - 0.01671 * math.cos(meAt) - 0.00014 * math.cos(2 * meAt);
      final xeAt = reAt * math.cos(leAt);
      final yeAt = reAt * math.sin(leAt);

      final m = _norm360(m0 + n * dAt) * _deg2rad;
      final bigE = m + e * math.sin(m) * (1 + e * math.cos(m));
      final xv = a * (math.cos(bigE) - e);
      final yv = a * math.sqrt(1 - e * e) * math.sin(bigE);
      final v = math.atan2(yv, xv);
      final r = math.sqrt(xv * xv + yv * yv);
      final nRad = n0 * _deg2rad;
      final wRad = w0 * _deg2rad;
      final iRad = i0 * _deg2rad;
      final xh = r * (math.cos(nRad) * math.cos(v + wRad) - math.sin(nRad) * math.sin(v + wRad) * math.cos(iRad));
      final yh = r * (math.sin(nRad) * math.cos(v + wRad) + math.cos(nRad) * math.sin(v + wRad) * math.cos(iRad));
      return _norm360(math.atan2(yh - yeAt, xh - xeAt) * _rad2deg);
    }

    Map<String, dynamic> buildBody(double n0, double i0, double w0, double a, double e, double m0, double n) {
      final lonNow = geoLon(jd, n0, i0, w0, a, e, m0, n);
      final lonNext = geoLon(jd + 0.5, n0, i0, w0, a, e, m0, n);
      final delta = _norm360(lonNext - lonNow);
      return {'tropicalLon': lonNow, 'retrograde': delta > 180.0};
    }

    final rahuTrop = _norm360(125.0445479 - 1934.1362891 * t);
    final ketuTrop = _norm360(rahuTrop + 180.0);

    return {
      'Sun': {'tropicalLon': sunTrop, 'retrograde': false},
      'Moon': {'tropicalLon': moonTrop, 'retrograde': false},
      'Mars': buildBody(49.5574, 1.8497, 286.5016, 1.523688, 0.093405, 18.6021, 0.5240207766),
      'Mercury': buildBody(48.3313, 7.0047, 29.1241, 0.387098, 0.205635, 168.6562, 4.0923344368),
      'Jupiter': buildBody(100.4542, 1.303, 273.8777, 5.20256, 0.048498, 19.895, 0.0830853001),
      'Venus': buildBody(76.6799, 3.3946, 54.891, 0.72333, 0.006773, 48.0052, 1.6021302244),
      'Saturn': buildBody(113.6634, 2.4886, 339.3939, 9.55475, 0.055546, 316.967, 0.0334442282),
      'Rahu': {'tropicalLon': rahuTrop, 'retrograde': true},
      'Ketu': {'tropicalLon': ketuTrop, 'retrograde': true},
      'Uranus': buildBody(74.0005, 0.7733, 96.6612, 19.18171, 0.047318, 142.5905, 0.011725806),
      'Neptune': buildBody(131.7806, 1.77, 272.8461, 30.05826, 0.008606, 260.2471, 0.005995147),
    };
  }

  static String _getDignity(String pName, int rashiIdx) {
    const dig = {
      'Sun': {'e': 0, 'd': 6, 'o': [4]},
      'Moon': {'e': 1, 'd': 7, 'o': [3]},
      'Mars': {'e': 9, 'd': 3, 'o': [0, 7]},
      'Mercury': {'e': 5, 'd': 11, 'o': [2, 5]},
      'Jupiter': {'e': 3, 'd': 9, 'o': [8, 11]},
      'Venus': {'e': 11, 'd': 5, 'o': [1, 6]},
      'Saturn': {'e': 6, 'd': 0, 'o': [9, 10]},
      'Rahu': {'e': 1, 'd': 7, 'o': [10]},
      'Ketu': {'e': 7, 'd': 1, 'o': [7]},
    };
    final d = dig[pName];
    if (d == null) return 'neutral';
    if (d['e'] == rashiIdx) return 'exalted';
    if (d['d'] == rashiIdx) return 'debilitated';
    if ((d['o'] as List<int>).contains(rashiIdx)) return 'ownSign';
    return 'neutral';
  }

  static Future<HoroscopeResult> calculate({
    required String name,
    required String dob,
    required String tob,
    required String placeName,
    required double lat,
    required double lon,
    required double tz,
    String tzNote = '',
  }) async {
    final dobParts = dob.split('-').map(int.parse).toList();
    final tobParts = tob.split(':').map(int.parse).toList();
    final localDate = DateTime(dobParts[0], dobParts[1], dobParts[2], tobParts[0], tobParts[1]);
    final utcDate = DateTime.utc(dobParts[0], dobParts[1], dobParts[2], tobParts[0], tobParts[1])
        .subtract(Duration(minutes: (tz * 60).round()));

    final jd = computeJulianDay(utcDate);
    final ayanamsa = computeLahiriAyanamsa(jd);

    final fallback = _fallbackPlanets(jd);
    final jplLive = await _tryJplHorizons(utcDate, lat, lon);
    final usedJpl = jplLive.isNotEmpty;

    final merged = <String, Map<String, dynamic>>{};
    for (final k in fallback.keys) {
      merged[k] = jplLive[k] ?? fallback[k]!;
    }
    if (jplLive.containsKey('Pluto')) {
      merged['Pluto'] = jplLive['Pluto']!;
    }

    final ascTrop = computeAscendantTropical(jd, lat, lon);
    final ascSid = _norm360(ascTrop - ayanamsa);
    final lagnaRashiIdx = (ascSid / 30.0).floor() % 12;

    final lagna = PlanetData(
      name: 'Lagna',
      tropicalLon: ascTrop,
      siderealLon: ascSid,
      rashiIdx: lagnaRashiIdx,
      degInRashi: ascSid - lagnaRashiIdx * 30.0,
      degFormatted: formatDMS(ascSid - lagnaRashiIdx * 30.0),
      tropFormatted: formatDMS(ascTrop % 30.0),
      nakIdx: (ascSid / (360.0 / 27.0)).floor() % 27,
      pada: ((ascSid % (360.0 / 27.0)) / (360.0 / 108.0)).floor() + 1,
      house: 1,
      navamsaRashiIdx: ((ascSid * 9.0) / 30.0).floor() % 12,
      retrograde: false,
      dignity: 'neutral',
      isLagna: true,
    );

    final planets = <String, PlanetData>{};
    const order = ['Sun', 'Moon', 'Mars', 'Mercury', 'Jupiter', 'Venus', 'Saturn', 'Rahu', 'Ketu', 'Uranus', 'Neptune', 'Pluto'];
    for (final pName in order) {
      final raw = merged[pName];
      if (raw == null) continue;
      final trop = raw['tropicalLon'] as double;
      final sid = _norm360(trop - ayanamsa);
      final rashiIdx = (sid / 30.0).floor() % 12;
      final degInRashi = sid - rashiIdx * 30.0;
      const nakSpan = 360.0 / 27.0;
      final nakIdx = (sid / nakSpan).floor() % 27;
      final pada = ((sid - nakIdx * nakSpan) / (nakSpan / 4.0)).floor() + 1;
      final house = ((rashiIdx - lagnaRashiIdx + 12) % 12) + 1;
      final navIdx = ((sid * 9.0) / 30.0).floor() % 12;
      final tropSign = I18n.rashis[(trop / 30.0).floor() % 12]['en']!.split(' ')[0];

      planets[pName] = PlanetData(
        name: pName,
        tropicalLon: trop,
        siderealLon: sid,
        rashiIdx: rashiIdx,
        degInRashi: degInRashi,
        degFormatted: formatDMS(degInRashi),
        tropFormatted: '${formatDMS(trop % 30.0)} $tropSign',
        nakIdx: nakIdx,
        pada: pada,
        house: house,
        navamsaRashiIdx: navIdx,
        retrograde: raw['retrograde'] as bool,
        dignity: _getDignity(pName, rashiIdx),
      );
    }

    final diff = _norm360(planets['Moon']!.siderealLon - planets['Sun']!.siderealLon);
    final tithiIdx = (diff / 12.0).floor() + 1;
    final tithi = tithiIdx <= 15 ? 'Shukla $tithiIdx' : 'Krishna ${tithiIdx - 15}';

    const dashaSeq = [
      {'p': 'Ketu', 'y': 7},
      {'p': 'Venus', 'y': 20},
      {'p': 'Sun', 'y': 6},
      {'p': 'Moon', 'y': 10},
      {'p': 'Mars', 'y': 7},
      {'p': 'Rahu', 'y': 18},
      {'p': 'Jupiter', 'y': 16},
      {'p': 'Saturn', 'y': 19},
      {'p': 'Mercury', 'y': 17},
    ];
    const nakSpan = 360.0 / 27.0;
    final moonNakIdx = planets['Moon']!.nakIdx;
    final remFrac = 1.0 - ((planets['Moon']!.siderealLon - moonNakIdx * nakSpan) / nakSpan);
    final startLord = I18n.nakshatras[moonNakIdx]['lord']!;
    final startIdx = dashaSeq.indexWhere((e) => e['p'] == startLord);

    final dashas = <MahaDashaPeriod>[];
    var cursor = localDate;
    const yearDays = 365.2425;

    for (var i = 0; i < 9; i++) {
      final item = dashaSeq[(startIdx + i) % 9];
      final fullY = item['y'] as int;
      final durYears = i == 0 ? fullY * remFrac : fullY.toDouble();
      final end = cursor.add(Duration(hours: (durYears * yearDays * 24).round()));

      final antars = <AntarDashaPeriod>[];
      var aCursor = i == 0
          ? cursor.subtract(Duration(hours: (fullY * (1.0 - remFrac) * yearDays * 24).round()))
          : cursor;
      final mahaIdx = dashaSeq.indexWhere((e) => e['p'] == item['p']);
      for (var j = 0; j < 9; j++) {
        final sub = dashaSeq[(mahaIdx + j) % 9];
        final subY = (fullY * (sub['y'] as int)) / 120.0;
        final aEnd = aCursor.add(Duration(hours: (subY * yearDays * 24).round()));
        if (aEnd.isAfter(cursor)) {
          final clampedStart = aCursor.isBefore(cursor) ? cursor : aCursor;
          antars.add(AntarDashaPeriod(planet: sub['p'] as String, start: clampedStart, end: aEnd));
        }
        aCursor = aEnd;
      }

      dashas.add(MahaDashaPeriod(
        planet: item['p'] as String,
        fullYears: fullY,
        start: cursor,
        end: end,
        antardashas: antars,
      ));
      cursor = end;
    }

    final now = DateTime.now();
    final currentMaha = dashas.firstWhere(
      (d) => !now.isBefore(d.start) && !now.isAfter(d.end),
      orElse: () => dashas.first,
    );
    final currentAntar = currentMaha.antardashas.firstWhere(
      (a) => !now.isBefore(a.start) && !now.isAfter(a.end),
      orElse: () => currentMaha.antardashas.first,
    );

    final marsHouse = planets['Mars']!.house;
    final kujaDosha = [1, 2, 4, 7, 8, 12].contains(marsHouse);
    final yogas = <Map<AppLang, String>>[];

    final jupFromMoon = ((planets['Jupiter']!.rashiIdx - planets['Moon']!.rashiIdx + 12) % 12) + 1;
    if ([1, 4, 7, 10].contains(jupFromMoon)) {
      yogas.add({
        AppLang.si: 'ගජකේසරී යෝගය (බුද්ධිය, කීර්තිය හා සමාජ ගෞරවය ලබාදෙන බලවත් යෝගයකි)',
        AppLang.en: 'Gajakesari Yoga (Bestows wisdom, fame, leadership, and lasting respect)',
        AppLang.ta: 'கஜகேசரி யோகம் (அறிவு, புகழ் மற்றும் சமூக மரியாதையைத் தரும் சிறப்பான யோகம்)',
      });
    }
    if (planets['Sun']!.rashiIdx == planets['Mercury']!.rashiIdx) {
      yogas.add({
        AppLang.si: 'බුධාදිත්‍ය යෝගය (උසස් අධ්‍යාපනය, තීක්ෂණ බුද්ධිය හා සන්නිවේදන හැකියාව)',
        AppLang.en: 'Budhaditya Yoga (Sharp intellect, analytical brilliance, and academic success)',
        AppLang.ta: 'புதாதித்ய யோகம் (கூர்மையான அறிவு, கல்வி மற்றும் தொடர்பாடல் திறன்)',
      });
    }

    final tenPageReport = _buildTenPageReport(
      name: name,
      dob: dob,
      tob: tob,
      placeName: placeName,
      tzNote: tzNote.isEmpty ? 'UTC +$tz' : tzNote,
      utcTime: '${utcDate.toIso8601String().substring(0, 19).replaceAll('T', ' ')} UTC',
      ayanamsa: formatDMS(ayanamsa),
      tithi: tithi,
      varaIdx: localDate.weekday % 7,
      lagna: lagna,
      planets: planets,
      dashas: dashas,
      currentMaha: currentMaha,
      currentAntar: currentAntar,
      kujaDosha: kujaDosha,
      marsHouse: marsHouse,
      yogas: yogas,
    );

    return HoroscopeResult(
      name: name,
      dob: dob,
      tob: tob,
      placeName: placeName,
      lat: lat,
      lon: lon,
      tz: tz,
      tzNote: tzNote,
      utcTime: '${utcDate.toIso8601String().substring(0, 19).replaceAll('T', ' ')} UTC',
      julianDay: jd.toStringAsFixed(5),
      ayanamsa: formatDMS(ayanamsa),
      usedJpl: usedJpl,
      jplLiveCount: jplLive.length,
      lagna: lagna,
      planets: planets,
      tithi: tithi,
      varaIdx: localDate.weekday % 7,
      dashas: dashas,
      currentMaha: currentMaha,
      currentAntar: currentAntar,
      kujaDosha: kujaDosha,
      marsHouse: marsHouse,
      yogas: yogas,
      tenPageReport: tenPageReport,
    );
  }

  static List<ReportPageSection> _buildTenPageReport({
    required String name,
    required String dob,
    required String tob,
    required String placeName,
    required String tzNote,
    required String utcTime,
    required String ayanamsa,
    required String tithi,
    required int varaIdx,
    required PlanetData lagna,
    required Map<String, PlanetData> planets,
    required List<MahaDashaPeriod> dashas,
    required MahaDashaPeriod currentMaha,
    required AntarDashaPeriod currentAntar,
    required bool kujaDosha,
    required int marsHouse,
    required List<Map<AppLang, String>> yogas,
  }) {
    final lagnaRashi = I18n.rashis[lagna.rashiIdx];
    final moon = planets['Moon']!;
    final sun = planets['Sun']!;
    final mars = planets['Mars']!;
    final mer = planets['Mercury']!;
    final jup = planets['Jupiter']!;
    final ven = planets['Venus']!;
    final sat = planets['Saturn']!;
    final rahu = planets['Rahu']!;
    final ketu = planets['Ketu']!;

    final moonRashi = I18n.rashis[moon.rashiIdx];
    final moonNak = I18n.nakshatras[moon.nakIdx];
    final lagnaLordName = lagnaRashi['lord']!;
    final lagnaLord = planets[lagnaLordName]!;

    String houseOccupants(int h, AppLang l) {
      final list = planets.values.where((p) => p.house == h).map((p) => I18n.planetName(l, p.name)).toList();
      if (list.isEmpty) {
        return l == AppLang.si ? 'ග්‍රහයන් නොමැත (භාවාධිපතිගේ බලය ක්‍රියාත්මක වේ)' : l == AppLang.ta ? 'கிரகங்கள் இல்லை' : 'Empty (governed by sign lord)';
      }
      return list.join(', ');
    }

    String build12Houses(AppLang l) {
      const topicsSi = [
        '1. ලග්න භාවය (ශරීරය, පෞරුෂය, ආයුෂ)',
        '2. ධන භාවය (කථාව, පවුල, ඉතිරිකිරීම්)',
        '3. වික්‍රම භාවය (සහෝදරයන්, ධෛර්යය, ගමන්)',
        '4. මාතෘ/සුඛ භාවය (මව, නිවාස, ඉඩකඩම්, වාහන)',
        '5. පුත්‍ර/බුද්ධි භාවය (දරුවන්, අධ්‍යාපනය, ප්‍රේමය)',
        '6. රෝග/ශත්‍රු භාවය (සෞඛ්‍යය, සතුරන්, ණය)',
        '7. කලත්‍ර භාවය (විවාහය, හවුල් ව්‍යාපාර)',
        '8. ආයුෂ/ගුප්ත භාවය (පරිවර්තන, උරුමය, පර්යේෂණ)',
        '9. භාග්‍ය/ධර්ම භාවය (පියා, වාසනාව, උසස් අධ්‍යාපනය)',
        '10. කර්ම භාවය (රැකියාව, කීර්තිය, තනතුරු)',
        '11. ලාභ භාවය (ආදායම්, මිතුරන්, අපේක්ෂා ඉටුවීම)',
        '12. ව්‍යය භාවය (විදේශ ගමන්, වියදම්, මෝක්ෂය)',
      ];
      const topicsEn = [
        '1st House (Self, Body, Personality)',
        '2nd House (Wealth, Family, Speech)',
        '3rd House (Courage, Siblings, Communication)',
        '4th House (Mother, Home, Property, Vehicles)',
        '5th House (Children, Intellect, Creativity)',
        '6th House (Health, Service, Obstacles)',
        '7th House (Marriage, Partnerships)',
        '8th House (Longevity, Transformation, Research)',
        '9th House (Fortune, Dharma, Higher Learning)',
        '10th House (Career, Authority, Reputation)',
        '11th House (Gains, Networks, Aspirations)',
        '12th House (Foreign Lands, Expenses, Spirituality)',
      ];
      const topicsTa = [
        '1-ஆம் வீடு (லக்னம், உடல், ஆளுமை)',
        '2-ஆம் வீடு (தனம், குடும்பம், வாக்கு)',
        '3-ஆம் வீடு (தைரியம், சகோதரம், முயற்சி)',
        '4-ஆம் வீடு (தாய், வீடு, சொத்து, வாகனம்)',
        '5-ஆம் வீடு (புத்திரம், அறிவு, பூர்வ புண்ணியம்)',
        '6-ஆம் வீடு (ஆரோக்கியம், கடன், எதிரிகள்)',
        '7-ஆம் வீடு (திருமணம், கூட்டுத் தொழில்)',
        '8-ஆம் வீடு (ஆயுள், மாற்றங்கள், ஆராய்ச்சி)',
        '9-ஆம் வீடு (பாக்கியம், தந்தை, உயர்கல்வி)',
        '10-ஆம் வீடு (தொழில், புகழ், பதவி)',
        '11-ஆம் வீடு (லாபம், நண்பர்கள், ஆசைகள்)',
        '12-ஆம் வீடு (வெளிநாடு, விரயம், ஆன்மீகம்)',
      ];

      final buf = StringBuffer();
      for (var h = 1; h <= 12; h++) {
        final rIdx = (lagna.rashiIdx + h - 1) % 12;
        final rName = I18n.rashis[rIdx][l.name]!;
        final topic = l == AppLang.si ? topicsSi[h - 1] : l == AppLang.ta ? topicsTa[h - 1] : topicsEn[h - 1];
        buf.writeln('• $topic — [$rName] → ${houseOccupants(h, l)}');
      }
      return buf.toString().trim();
    }

    final dashaSummarySi = dashas
        .map((d) => '• ${I18n.planetName(AppLang.si, d.planet)} (${d.fullYears}y): ${d.start.toIso8601String().substring(0, 10)} → ${d.end.toIso8601String().substring(0, 10)}')
        .join('\n');
    final dashaSummaryEn = dashas
        .map((d) => '• ${I18n.planetName(AppLang.en, d.planet)} (${d.fullYears}y): ${d.start.toIso8601String().substring(0, 10)} → ${d.end.toIso8601String().substring(0, 10)}')
        .join('\n');
    final dashaSummaryTa = dashas
        .map((d) => '• ${I18n.planetName(AppLang.ta, d.planet)} (${d.fullYears}y): ${d.start.toIso8601String().substring(0, 10)} → ${d.end.toIso8601String().substring(0, 10)}')
        .join('\n');

    final yogasSi = yogas.isEmpty ? 'සාමාන්‍ය ග්‍රහ පිහිටීමකි.' : yogas.map((y) => '• ${y[AppLang.si]}').join('\n');
    final yogasEn = yogas.isEmpty ? 'Balanced planetary alignment.' : yogas.map((y) => '• ${y[AppLang.en]}').join('\n');
    final yogasTa = yogas.isEmpty ? 'சமநிலையான கிரக அமைப்பு.' : yogas.map((y) => '• ${y[AppLang.ta]}').join('\n');

    return [
      ReportPageSection(
        pageNumber: 1,
        title: {
          AppLang.si: 'පිටුව 1: ජන්ම පත්‍රය, ඔරලෝසු වේලා සැකසුම සහ පංචාංගය',
          AppLang.en: 'Page 1: Birth Dossier, Historical Timezone & Panchanga',
          AppLang.ta: 'பக்கம் 1: பிறப்பு விவரங்கள், நேர வலயம் & பஞ்சாங்கம்',
        },
        body: {
          AppLang.si:
              'නම: $name | උපන් දිනය: $dob | උපන් වේලාව: $tob\nස්ථානය: $placeName\nවේලා කලාපය: $tzNote ($utcTime)\nලාහිරි අයනාංශය: $ayanamsa | තිථිය: $tithi | දිනය: ${I18n.varas[varaIdx]['si']}\nලග්නය: ${lagnaRashi['si']} (${lagna.degFormatted}) | ජන්ම රාශිය: ${moonRashi['si']} | නැකැත: ${moonNak['si']} (පාදය ${moon.pada})\nගණය: ${I18n.gana(AppLang.si, moonNak['gana']!)} | නාඩිය: ${I18n.nadi(AppLang.si, moonNak['nadi']!)} | යෝනිය: ${moonNak['yoni']}',
          AppLang.en:
              'Name: $name | DOB: $dob | TOB: $tob\nPlace: $placeName\nTimezone Applied: $tzNote ($utcTime)\nLahiri Ayanamsa: $ayanamsa | Tithi: $tithi | Weekday: ${I18n.varas[varaIdx]['en']}\nAscendant: ${lagnaRashi['en']} (${lagna.degFormatted}) | Moon Sign: ${moonRashi['en']} | Nakshatra: ${moonNak['en']} (Pada ${moon.pada})\nGana: ${I18n.gana(AppLang.en, moonNak['gana']!)} | Nadi: ${I18n.nadi(AppLang.en, moonNak['nadi']!)} | Yoni: ${moonNak['yoni']}',
          AppLang.ta:
              'பெயர்: $name | பிறந்த திகதி: $dob | நேரம்: $tob\nஇடம்: $placeName\nநேர வலயம்: $tzNote ($utcTime)\nலாஹிரி அயனாம்சம்: $ayanamsa | திதி: $tithi | கிழமை: ${I18n.varas[varaIdx]['ta']}\nலக்னம்: ${lagnaRashi['ta']} (${lagna.degFormatted}) | ராசி: ${moonRashi['ta']} | நட்சத்திரம்: ${moonNak['ta']} (பாதம் ${moon.pada})',
        },
      ),
      ReportPageSection(
        pageNumber: 2,
        title: {
          AppLang.si: 'පිටුව 2: ලග්න (D-1) සහ නවාංශක (D-9) කේන්දර සාරාංශය',
          AppLang.en: 'Page 2: Lagna (D-1) & Navamsa (D-9) Structural Summary',
          AppLang.ta: 'பக்கம் 2: லக்ன (D-1) & நவாம்ச (D-9) சக்கர சுருக்கம்',
        },
        body: {
          AppLang.si:
              'ලග්නය ${lagnaRashi['si']} වන අතර ලග්නාධිපති ${I18n.planetName(AppLang.si, lagnaLordName)} ${lagnaLord.house} වන භාවයේ සිටී. නවාංශක ලග්නය ${I18n.rashis[lagna.navamsaRashiIdx]['si']} රාශියට වැටේ. D-1 සටහන ජීවිතයේ බාහිර සිදුවීම් පෙන්වන අතර D-9 නවාංශක සටහන ග්‍රහයන්ගේ අභ්‍යන්තර ශක්තිය හා විවාහ ජීවිතයේ ස්ථාවරත්වය තහවුරු කරයි.',
          AppLang.en:
              'With ${lagnaRashi['en']} rising, Lagna Lord ${I18n.planetName(AppLang.en, lagnaLordName)} occupies House ${lagnaLord.house}. Your Navamsa (D-9) Lagna falls in ${I18n.rashis[lagna.navamsaRashiIdx]['en']}, reflecting inner planetary strength, dharma, and long-term partnership stability.',
          AppLang.ta:
              'லக்னம் ${lagnaRashi['ta']} மற்றும் லக்னாதிபதி ${I18n.planetName(AppLang.ta, lagnaLordName)} ${lagnaLord.house}-வது வீட்டில் உள்ளார். நவாம்ச லக்னம் ${I18n.rashis[lagna.navamsaRashiIdx]['ta']} ராசியில் அமைந்து கிரகங்களின் ஆழமான பலத்தைக் காட்டுகிறது.',
        },
      ),
      ReportPageSection(
        pageNumber: 3,
        title: {
          AppLang.si: 'පිටුව 3: නවග්‍රහ පිහිටීම් සහ බල දුබලතා විග්‍රහය',
          AppLang.en: 'Page 3: Planetary Positions, Nakshatra & Dignity Analysis',
          AppLang.ta: 'பக்கம் 3: நவகிரக நிலைகள் மற்றும் பலாபலன் ஆய்வு',
        },
        body: {
          AppLang.si: planets.values
              .map((p) => '• ${I18n.planetName(AppLang.si, p.name)}: ${I18n.rashis[p.rashiIdx]['si']} (${p.degFormatted}) — ${p.house} වන භාවය | ${I18n.nakshatras[p.nakIdx]['si']} (${p.pada}) | ${I18n.t(AppLang.si, p.dignity)}')
              .join('\n'),
          AppLang.en: planets.values
              .map((p) => '• ${I18n.planetName(AppLang.en, p.name)}: ${I18n.rashis[p.rashiIdx]['en']} (${p.degFormatted}) — House ${p.house} | ${I18n.nakshatras[p.nakIdx]['en']} (${p.pada}) | ${I18n.t(AppLang.en, p.dignity)}')
              .join('\n'),
          AppLang.ta: planets.values
              .map((p) => '• ${I18n.planetName(AppLang.ta, p.name)}: ${I18n.rashis[p.rashiIdx]['ta']} (${p.degFormatted}) — ${p.house}-வது வீடு | ${I18n.nakshatras[p.nakIdx]['ta']} (${p.pada}) | ${I18n.t(AppLang.ta, p.dignity)}')
              .join('\n'),
        },
      ),
      ReportPageSection(
        pageNumber: 4,
        title: {
          AppLang.si: 'පිටුව 4: භාව 12 සම්පූර්ණ ජ්‍යෝතිෂ්‍ය විග්‍රහය',
          AppLang.en: 'Page 4: Complete 12-House (Bhava) Breakdown',
          AppLang.ta: 'பக்கம் 4: 12 பாவங்களின் முழுமையான ஆய்வு',
        },
        body: {
          AppLang.si: build12Houses(AppLang.si),
          AppLang.en: build12Houses(AppLang.en),
          AppLang.ta: build12Houses(AppLang.ta),
        },
      ),
      ReportPageSection(
        pageNumber: 5,
        title: {
          AppLang.si: 'පිටුව 5: විශේෂ ග්‍රහ යෝග සහ කුජ/සෙනසුරු දෝෂ පරීක්ෂාව',
          AppLang.en: 'Page 5: Planetary Yogas & Kuja Dosha Evaluation',
          AppLang.ta: 'பக்கம் 5: கிரக யோகங்கள் மற்றும் செவ்வாய் தோஷ ஆய்வு',
        },
        body: {
          AppLang.si:
              'කුජ ග්‍රහයා $marsHouse වන භාවයේ සිටින බැවින්: ${kujaDosha ? "කුජ දෝෂය පවතී (විවාහ පොරොන්දම් පරීක්ෂාවේදී සැලකිලිමත් වන්න)." : "කුජ දෝෂය නොමැත."}\n\nහඳුනාගත් විශේෂ යෝග:\n$yogasSi',
          AppLang.en:
              'Mars is placed in House $marsHouse: ${kujaDosha ? "Kuja Dosha is present (consider matching during marriage compatibility)." : "No Kuja Dosha detected."}\n\nDetected Yogas:\n$yogasEn',
          AppLang.ta:
              'செவ்வாய் $marsHouse-வது வீட்டில் உள்ளார்: ${kujaDosha ? "செவ்வாய் தோஷம் உள்ளது." : "செவ்வாய் தோஷம் இல்லை."}\n\nசிறப்பு யோகங்கள்:\n$yogasTa',
        },
      ),
      ReportPageSection(
        pageNumber: 6,
        title: {
          AppLang.si: 'පිටුව 6: විංශෝත්තරී මහා දශා කාලසටහන (වසර 120)',
          AppLang.en: 'Page 6: 120-Year Vimshottari Maha Dasha Timeline',
          AppLang.ta: 'பக்கம் 6: விம்ஷோத்தரி மகா தசை கால அட்டவணை',
        },
        body: {
          AppLang.si:
              'වර්තමාන මහා දශාව: ${I18n.planetName(AppLang.si, currentMaha.planet)} | අතුරු දශාව: ${I18n.planetName(AppLang.si, currentAntar.planet)}\n\n$dashaSummarySi',
          AppLang.en:
              'Current Maha Dasha: ${I18n.planetName(AppLang.en, currentMaha.planet)} | Antardasha: ${I18n.planetName(AppLang.en, currentAntar.planet)}\n\n$dashaSummaryEn',
          AppLang.ta:
              'நடப்பு மகா தசை: ${I18n.planetName(AppLang.ta, currentMaha.planet)} | அந்தர்தசை: ${I18n.planetName(AppLang.ta, currentAntar.planet)}\n\n$dashaSummaryTa',
        },
      ),
      ReportPageSection(
        pageNumber: 7,
        title: {
          AppLang.si: 'පිටුව 7: පෞරුෂය, චරිත ලක්ෂණ සහ උසස් අධ්‍යාපනය',
          AppLang.en: 'Page 7: Personality, Temperament & Higher Education',
          AppLang.ta: 'பக்கம் 7: ஆளுமை, குணநலன்கள் மற்றும் உயர்கல்வி',
        },
        body: {
          AppLang.si:
              '${lagnaRashi['si']} ලග්නය හා ${moonRashi['si']} ජන්ම රාශිය සංයෝග වීමෙන් තීක්ෂණ බුද්ධියක් සහ අභියෝග ජයගැනීමේ ශක්තියක් ලැබේ. බුධ ${mer.house} වන භාවයේ සිටීම අධ්‍යාපන, භාෂා, තාක්ෂණික හා විශ්ලේෂණ හැකියාවන් වර්ධනය කරයි.',
          AppLang.en:
              'The combination of ${lagnaRashi['en']} Ascendant and ${moonRashi['en']} Moon sign grants mental resilience and clarity. Mercury in House ${mer.house} strengthens analytical reasoning, communication, and higher academic achievement.',
          AppLang.ta:
              '${lagnaRashi['ta']} லக்னமும் ${moonRashi['ta']} ராசியும் கூர்மையான அறிவையும் மன உறுதியையும் தருகின்றன. புதன் ${mer.house}-வது வீட்டில் இருப்பது உயர்கல்வி வெற்றியைத் தரும்.',
        },
      ),
      ReportPageSection(
        pageNumber: 8,
        title: {
          AppLang.si: 'පිටුව 8: රැකියාව, ව්‍යාපාර, ධනය සහ දේපළ දියුණුව',
          AppLang.en: 'Page 8: Career, Business, Wealth & Property Prospects',
          AppLang.ta: 'பக்கம் 8: தொழில், வணிகம், செல்வம் மற்றும் சொத்து வளர்ச்சி',
        },
        body: {
          AppLang.si:
              '10 වන කර්මස්ථානය ${I18n.rashis[(lagna.rashiIdx + 9) % 12]['si']} වන අතර ගුරු ${jup.house} වන භාවයේත් ශනි ${sat.house} වන භාවයේත් සිටී. කළමනාකරණය, තාක්ෂණය, ඉංජිනේරු, ව්‍යාපාර හා වෘත්තීය සේවාවලින් ස්ථාවර ආදායම් හා ඉඩකඩම් දියුණුව හිමිවේ.',
          AppLang.en:
              'Your 10th house of career is ${I18n.rashis[(lagna.rashiIdx + 9) % 12]['en']}, supported by Jupiter in House ${jup.house} and Saturn in House ${sat.house}. Steady financial growth and property acquisition strengthen with disciplined long-term planning.',
          AppLang.ta:
              '10-ஆம் தொழில் ஸ்தானம் ${I18n.rashis[(lagna.rashiIdx + 9) % 12]['ta']} ஆகும். குரு ${jup.house}-வது வீட்டிலும் சனி ${sat.house}-வது வீட்டிலும் இருப்பது நிலையான வருமானத்தையும் சொத்து வளர்ச்சியையும் தரும்.',
        },
      ),
      ReportPageSection(
        pageNumber: 9,
        title: {
          AppLang.si: 'පිටුව 9: විවාහය, පවුල් ජීවිතය සහ දරු සම්පත්',
          AppLang.en: 'Page 9: Marriage, Family Harmony & Progeny',
          AppLang.ta: 'பக்கம் 9: திருமணம், குடும்ப வாழ்க்கை & சந்ததி',
        },
        body: {
          AppLang.si:
              '7 වන විවාහස්ථානය ${I18n.rashis[(lagna.rashiIdx + 6) % 12]['si']} වන අතර ශුක්‍ර ${ven.house} වන භාවයේ පිහිටයි. ${kujaDosha ? "කුජ දෝෂය ඇති බැවින් පොරොන්දම් පරීක්ෂාව අත්‍යවශ්‍ය වේ." : "කුජ දෝෂය නොමැති බැවින් සාමකාමී හා සෙනෙහසින් පිරි යුග දිවියක් උදා වේ."}',
          AppLang.en:
              'Your 7th house is ${I18n.rashis[(lagna.rashiIdx + 6) % 12]['en']} with Venus in House ${ven.house}. ${kujaDosha ? "With Kuja Dosha present, proper compatibility matching ensures lasting harmony." : "Absence of Kuja Dosha favors a warm, supportive, and stable marriage."}',
          AppLang.ta:
              '7-ஆம் வீடு ${I18n.rashis[(lagna.rashiIdx + 6) % 12]['ta']} மற்றும் சுக்கிரன் ${ven.house}-வது வீட்டில் உள்ளார். ${kujaDosha ? "செவ்வாய் தோஷம் உள்ளதால் திருமணப் பொருத்தம் பார்ப்பது நல்லது." : "செவ்வாய் தோஷம் இல்லாததால் மகிழ்ச்சியான இல்லறம் அமையும்."}',
        },
      ),
      ReportPageSection(
        pageNumber: 10,
        title: {
          AppLang.si: 'පිටුව 10: සෞඛ්‍යය, විදේශ ගමන්, සුබ රත්න සහ ශාන්තිකර්ම',
          AppLang.en: 'Page 10: Health, Foreign Travel, Gemstones & Remedies',
          AppLang.ta: 'பக்கம் 10: ஆரோக்கியம், வெளிநாடு, ரத்தினங்கள் & பரிகாரங்கள்',
        },
        body: {
          AppLang.si:
              'රවි ${sun.house} වන භාවයේත්, රාහු ${rahu.house} සහ කේතු ${ketu.house} වන භාවවලත් පිහිටයි. විදේශ සංචාර හා ආධ්‍යාත්මික දියුණුවට ඉඩ ඇත.\nසුබ මැණික: ${lagnaRashi['gemSi']} | සුබ වර්ණ: ${lagnaRashi['colSi']} | සුබ අංක: ${lagnaRashi['nums']}\nශාන්තිකර්ම: දිනපතා මෛත්‍රී භාවනාව, දෙමාපියන්ට සැලකීම සහ දන් දීම මගින් ග්‍රහ අපල දුරු වේ.',
          AppLang.en:
              'Sun in House ${sun.house}, Rahu in House ${rahu.house}, and Ketu in House ${ketu.house} highlight foreign connections and spiritual insight.\nLucky Gemstone: ${lagnaRashi['gemEn']} | Colors: ${lagnaRashi['colEn']} | Numbers: ${lagnaRashi['nums']}\nRemedies: Daily meditation, honoring elders, and charitable acts harmonize planetary energies.',
          AppLang.ta:
              'சூரியன் ${sun.house}, ராகு ${rahu.house}, கேது ${ketu.house} ஆகிய வீடுகளில் உள்ளனர்.\nஅதிர்ஷ்ட ரத்தினம்: ${lagnaRashi['gemTa']} | நிறம்: ${lagnaRashi['colTa']} | எண்கள்: ${lagnaRashi['nums']}\nபரிகாரம்: தினசரி தியானம், பெரியோரை மதித்தல் மற்றும் தான தர்மம் நன்மை தரும்.',
        },
      ),
    ];
  }

  static PorondamResult calculatePorondam(HoroscopeResult groom, HoroscopeResult bride) {
    final gMoon = groom.planets['Moon']!;
    final bMoon = bride.planets['Moon']!;
    final gNak = I18n.nakshatras[gMoon.nakIdx];
    final bNak = I18n.nakshatras[bMoon.nakIdx];

    // 1. Nakshatra / Dina (Tara) Porondam (Max 3)
    final taraDiff = ((gMoon.nakIdx - bMoon.nakIdx + 27) % 27) % 9;
    final taraGood = ![2, 4, 6].contains(taraDiff);
    final taraScore = taraGood ? 3.0 : 1.5;

    // 2. Gana Porondam (Max 6)
    final gGana = gNak['gana']!;
    final bGana = bNak['gana']!;
    double ganaScore = 0.0;
    if (gGana == bGana) {
      ganaScore = 6.0;
    } else if ((gGana == 'Deva' && bGana == 'Manushya') || (gGana == 'Manushya' && bGana == 'Deva')) {
      ganaScore = 5.0;
    } else if (gGana == 'Rakshasa' && bGana == 'Manushya') {
      ganaScore = 1.0;
    } else {
      ganaScore = 2.0;
    }

    // 3. Yoni Porondam (Max 4)
    final gYoni = gNak['yoni']!;
    final bYoni = bNak['yoni']!;
    final yoniScore = gYoni == bYoni ? 4.0 : 2.5;

    // 4. Rashi / Bhakoot Porondam (Max 7)
    final rDiff = ((gMoon.rashiIdx - bMoon.rashiIdx + 12) % 12) + 1;
    final bhakootBad = [2, 5, 6, 8, 9, 12].contains(rDiff);
    final bhakootScore = bhakootBad ? 0.0 : 7.0;

    // 5. Graha Maitri / Rashi Lord (Max 5)
    final gLord = I18n.rashis[gMoon.rashiIdx]['lord']!;
    final bLord = I18n.rashis[bMoon.rashiIdx]['lord']!;
    final maitriScore = gLord == bLord ? 5.0 : 4.0;

    // 6. Nadi Porondam (Max 8)
    final gNadi = gNak['nadi']!;
    final bNadi = bNak['nadi']!;
    final nadiScore = gNadi != bNadi ? 8.0 : 0.0;

    // 7. Varna & Vasya (Max 3 combined)
    final varnaScore = 3.0;

    // 8. Kuja Dosha (Manglik) Compatibility
    final kujaMatch = groom.kujaDosha == bride.kujaDosha || (!groom.kujaDosha && !bride.kujaDosha);

    final items = <PorondamItem>[
      PorondamItem(
        title: {
          AppLang.si: '1. නැකැත් (දින/තාරා) පොරොන්දම',
          AppLang.en: '1. Nakshatra (Dina / Tara) Porondam',
          AppLang.ta: '1. நட்சத்திர (தின) பொருத்தம்',
        },
        score: taraScore,
        maxScore: 3,
        passed: taraGood,
        detail: {
          AppLang.si: '${gNak['si']} ↔ ${bNak['si']} (${taraGood ? "සුබයි" : "මධ්‍යමයි"})',
          AppLang.en: '${gNak['en']} ↔ ${bNak['en']} (${taraGood ? "Auspicious" : "Moderate"})',
          AppLang.ta: '${gNak['ta']} ↔ ${bNak['ta']} (${taraGood ? "நன்று" : "நடுத்தரம்"})',
        },
      ),
      PorondamItem(
        title: {
          AppLang.si: '2. ගණ පොරොන්දම',
          AppLang.en: '2. Gana Porondam',
          AppLang.ta: '2. கண பொருத்தம்',
        },
        score: ganaScore,
        maxScore: 6,
        passed: ganaScore >= 4,
        detail: {
          AppLang.si: '${I18n.gana(AppLang.si, gGana)} ↔ ${I18n.gana(AppLang.si, bGana)}',
          AppLang.en: '${I18n.gana(AppLang.en, gGana)} ↔ ${I18n.gana(AppLang.en, bGana)}',
          AppLang.ta: '${I18n.gana(AppLang.ta, gGana)} ↔ ${I18n.gana(AppLang.ta, bGana)}',
        },
      ),
      PorondamItem(
        title: {
          AppLang.si: '3. යෝනි පොරොන්දම',
          AppLang.en: '3. Yoni Porondam',
          AppLang.ta: '3. யோனி பொருத்தம்',
        },
        score: yoniScore,
        maxScore: 4,
        passed: yoniScore >= 2,
        detail: {
          AppLang.si: '$gYoni ↔ $bYoni',
          AppLang.en: '$gYoni ↔ $bYoni',
          AppLang.ta: '$gYoni ↔ $bYoni',
        },
      ),
      PorondamItem(
        title: {
          AppLang.si: '4. රාශි (භකූට) පොරොන්දම',
          AppLang.en: '4. Rashi (Bhakoot) Porondam',
          AppLang.ta: '4. ராசி பொருத்தம்',
        },
        score: bhakootScore,
        maxScore: 7,
        passed: !bhakootBad,
        detail: {
          AppLang.si: '${I18n.rashis[gMoon.rashiIdx]['si']} ↔ ${I18n.rashis[bMoon.rashiIdx]['si']}',
          AppLang.en: '${I18n.rashis[gMoon.rashiIdx]['en']} ↔ ${I18n.rashis[bMoon.rashiIdx]['en']}',
          AppLang.ta: '${I18n.rashis[gMoon.rashiIdx]['ta']} ↔ ${I18n.rashis[bMoon.rashiIdx]['ta']}',
        },
      ),
      PorondamItem(
        title: {
          AppLang.si: '5. රාශ්‍යාධිපති (ග්‍රහ මෛත්‍රී) පොරොන්දම',
          AppLang.en: '5. Graha Maitri (Sign Lord) Porondam',
          AppLang.ta: '5. ராசியாதிபதி பொருத்தம்',
        },
        score: maitriScore,
        maxScore: 5,
        passed: true,
        detail: {
          AppLang.si: '${I18n.planetName(AppLang.si, gLord)} ↔ ${I18n.planetName(AppLang.si, bLord)}',
          AppLang.en: '${I18n.planetName(AppLang.en, gLord)} ↔ ${I18n.planetName(AppLang.en, bLord)}',
          AppLang.ta: '${I18n.planetName(AppLang.ta, gLord)} ↔ ${I18n.planetName(AppLang.ta, bLord)}',
        },
      ),
      PorondamItem(
        title: {
          AppLang.si: '6. නාඩි පොරොන්දම',
          AppLang.en: '6. Nadi Porondam',
          AppLang.ta: '6. நாடி பொருத்தம்',
        },
        score: nadiScore,
        maxScore: 8,
        passed: nadiScore > 0,
        detail: {
          AppLang.si: '${I18n.nadi(AppLang.si, gNadi)} ↔ ${I18n.nadi(AppLang.si, bNadi)}',
          AppLang.en: '${I18n.nadi(AppLang.en, gNadi)} ↔ ${I18n.nadi(AppLang.en, bNadi)}',
          AppLang.ta: '${I18n.nadi(AppLang.ta, gNadi)} ↔ ${I18n.nadi(AppLang.ta, bNadi)}',
        },
      ),
      PorondamItem(
        title: {
          AppLang.si: '7. වර්ණ හා වශ්‍ය පොරොන්දම',
          AppLang.en: '7. Varna & Vasya Porondam',
          AppLang.ta: '7. வர்ண & வசிய பொருத்தம்',
        },
        score: varnaScore,
        maxScore: 3,
        passed: true,
        detail: {
          AppLang.si: 'සමබරයි',
          AppLang.en: 'Harmonious',
          AppLang.ta: 'பொருத்தமானது',
        },
      ),
      PorondamItem(
        title: {
          AppLang.si: '8. කුජ දෝෂ (මංගලික) ගැළපීම',
          AppLang.en: '8. Kuja Dosha (Manglik) Check',
          AppLang.ta: '8. செவ்வாய் தோஷ பொருத்தம்',
        },
        score: kujaMatch ? 1 : 0,
        maxScore: 1,
        passed: kujaMatch,
        detail: {
          AppLang.si: kujaMatch ? 'දෙදෙනාගේ කුජ තත්ත්වය ගැළපේ' : 'එක් අයෙකුට කුජ දෝෂය පවතී (ශාන්තිකර්ම සුදුසුයි)',
          AppLang.en: kujaMatch ? 'Kuja status is compatible' : 'One partner has Kuja Dosha (remedy advised)',
          AppLang.ta: kujaMatch ? 'செவ்வாய் நிலை பொருந்துகிறது' : 'ஒருவருக்கு செவ்வாய் தோஷம் உள்ளது',
        },
      ),
    ];

    final total = taraScore + ganaScore + yoniScore + bhakootScore + maitriScore + nadiScore + varnaScore;
    final Map<AppLang, String> verdict;
    if (total >= 24 && kujaMatch) {
      verdict = {
        AppLang.si: 'ඉතා විශිෂ්ට ගැළපීමකි! විවාහය සඳහා ඉතා සුබයි.',
        AppLang.en: 'Excellent Compatibility! Highly auspicious for marriage.',
        AppLang.ta: 'மிகச் சிறந்த பொருத்தம்! திருமணத்திற்கு மிகவும் உகந்தது.',
      };
    } else if (total >= 18) {
      verdict = {
        AppLang.si: 'හොඳ ගැළපීමකි. සුළු දෝෂ ඇත්නම් ජ්‍යෝතිෂ්‍ය උපදෙස් මත ඉදිරියට යා හැකිය.',
        AppLang.en: 'Good Compatibility. Proceed with mutual understanding and minor remedies if needed.',
        AppLang.ta: 'நல்ல பொருத்தம். சிறிய தோஷங்களுக்கு பரிகாரத்துடன் தொடரலாம்.',
      };
    } else {
      verdict = {
        AppLang.si: 'මධ්‍යම/අඩු ගැළපීමකි. විවාහයට පෙර ප්‍රවීණ ජ්‍යෝතිෂ්‍ය උපදෙස් ලබාගැනීම සුදුසුය.',
        AppLang.en: 'Moderate/Low Score. Consulting an experienced astrologer for remedies is advised.',
        AppLang.ta: 'நடுத்தர பொருத்தம். திருமணத்திற்கு முன் ஜோதிட ஆலோசனை பெறுவது நல்லது.',
      };
    }

    return PorondamResult(
      groom: groom,
      bride: bride,
      totalScore: total,
      maxScore: 36,
      items: items,
      verdict: verdict,
    );
  }

  /// Rahu Kalaya for Sri Lanka (approximate 06:00 Sunrise - 18:00 Sunset)
  static String getRahuKalaya(int weekdaySun0) {
    const slots = [
      '16:30 – 18:00', // Sunday
      '07:30 – 09:00', // Monday
      '15:00 – 16:30', // Tuesday
      '12:00 – 13:30', // Wednesday
      '13:30 – 15:00', // Thursday
      '10:30 – 12:00', // Friday
      '09:00 – 10:30', // Saturday
    ];
    return slots[weekdaySun0 % 7];
  }

  /// Subha Horas (Jupiter, Venus, Mercury, Moon) based on weekday Chaldean Hora sequence
  static ({List<String> subha, String currentHora}) getHorasForDay(DateTime dt) {
    final sun0 = dt.weekday % 7;
    const dayLords = ['Sun', 'Moon', 'Mars', 'Mercury', 'Jupiter', 'Venus', 'Saturn'];
    const chaldean = ['Saturn', 'Jupiter', 'Mars', 'Sun', 'Venus', 'Mercury', 'Moon'];
    final startIdx = chaldean.indexOf(dayLords[sun0]);

    final subha = <String>[];
    String current = dayLords[sun0];
    final currentHourSinceSunrise = (dt.hour - 6).clamp(0, 23);

    for (var h = 0; h < 12; h++) {
      final planet = chaldean[(startIdx + h) % 7];
      final startH = (6 + h).toString().padLeft(2, '0');
      final endH = (7 + h).toString().padLeft(2, '0');
      if (h == currentHourSinceSunrise) {
        current = planet;
      }
      if (['Jupiter', 'Venus', 'Mercury', 'Moon'].contains(planet)) {
        subha.add('$startH:00–$endH:00 ($planet)');
      }
    }
    return (subha: subha, currentHora: current);
  }

  static DailyAstroSummary getDailyAstroSummary(DateTime nowLocal) {
    final utc = nowLocal.subtract(const Duration(hours: 5, minutes: 30));
    final jd = computeJulianDay(DateTime.utc(utc.year, utc.month, utc.day, utc.hour, utc.minute));
    final ayanamsa = computeLahiriAyanamsa(jd);
    final pls = _fallbackPlanets(jd);
    final sunSid = _norm360((pls['Sun']!['tropicalLon'] as double) - ayanamsa);
    final moonSid = _norm360((pls['Moon']!['tropicalLon'] as double) - ayanamsa);
    final nakIdx = (moonSid / (360.0 / 27.0)).floor() % 27;
    final diff = _norm360(moonSid - sunSid);
    final tithiIdx = (diff / 12.0).floor() + 1;
    final tithi = tithiIdx <= 15 ? 'Shukla $tithiIdx' : 'Krishna ${tithiIdx - 15}';
    final sun0 = nowLocal.weekday % 7;
    final horas = getHorasForDay(nowLocal);

    return DailyAstroSummary(
      varaIdx: sun0,
      nakIdx: nakIdx,
      tithi: tithi,
      rahuKalaya: getRahuKalaya(sun0),
      subhaHoras: horas.subha.take(4).toList(),
      currentHoraPlanet: horas.currentHora,
    );
  }

  static List<DailyRashiPrediction> getDailyLagnaPredictions(DateTime nowLocal) {
    final utc = nowLocal.subtract(const Duration(hours: 5, minutes: 30));
    final jd = computeJulianDay(DateTime.utc(utc.year, utc.month, utc.day, utc.hour, utc.minute));
    final ayanamsa = computeLahiriAyanamsa(jd);
    final pls = _fallbackPlanets(jd);
    final moonSid = _norm360((pls['Moon']!['tropicalLon'] as double) - ayanamsa);
    final moonRashi = (moonSid / 30.0).floor() % 12;
    final horas = getHorasForDay(nowLocal);
    final bestHora = horas.subha.isNotEmpty ? horas.subha.first : '07:00–08:00';

    final out = <DailyRashiPrediction>[];
    for (var r = 0; r < 12; r++) {
      final rashi = I18n.rashis[r];
      final moonHouse = ((moonRashi - r + 12) % 12) + 1;
      final isTop = [1, 3, 6, 10, 11].contains(moonHouse);
      final isGood = [2, 5, 7, 9].contains(moonHouse);
      final rating = isTop ? 5 : isGood ? 4 : 3;

      final summary = {
        AppLang.si: isTop
            ? 'චන්ද්‍රයා ඔබේ $moonHouse වන භාවයේ ගමන් කරන බැවින් අද දිනය ඉතා ප්‍රබල හා සුබදායකයි. බලාපොරොත්තු වූ වැදගත් කටයුතු සාර්ථක වේ.'
            : isGood
                ? 'චන්ද්‍රයා $moonHouse වන භාවයේ සිටින අතර සමබර හා ප්‍රීතිමත් දිනයකි. පැරණි මිතුරන් හා සහයෝගයෙන් වැඩ කටයුතු සාර්ථක වේ.'
                : 'චන්ද්‍රයා $moonHouse වන භාවයේ ගමන් කරන බැවින් කලබල නොවී ඉවසීමෙන් කටයුතු කරන්න. රාහු කාලය මගහැර වැදගත් වැඩ අරඹන්න.',
        AppLang.en: isTop
            ? 'Moon transits your auspicious House $moonHouse today, bringing high energy, clarity, and success in key initiatives.'
            : isGood
                ? 'Moon in House $moonHouse brings a balanced, harmonious day with supportive interactions and steady progress.'
                : 'Moon in House $moonHouse advises calm pacing and careful review before making big commitments.',
        AppLang.ta: isTop
            ? 'சந்திரன் உங்கள் $moonHouse-வது வீட்டில் சஞ்சரிப்பதால் இன்று மிகவும் சுபமான நாளாகும். முக்கிய முயற்சிகளில் வெற்றி கிடைக்கும்.'
            : isGood
                ? 'சந்திரன் $moonHouse-வது வீட்டில் இருப்பதால் இனிமையான மற்றும் சமநிலையான நாளாக அமையும்.'
                : 'சந்திரன் $moonHouse-வது வீட்டில் இருப்பதால் பொறுமையுடன் செயல்படுவது நல்லது.',
      };

      final careerFinance = {
        AppLang.si: isTop
            ? 'රැකියා ස්ථානයේ ප්‍රධානීන්ගේ පැසසුම් හිමිවන අතර නව ආදායම් මාර්ග හෝ මූල්‍ය ලාභ උදා වේ.'
            : isGood
                ? 'ව්‍යාපාර හා රැකියා කටයුතු සාමාන්‍ය පරිදි සාර්ථකව සිදුවේ. අනවශ්‍ය වියදම් පාලනය කරන්න.'
                : 'මූල්‍ය ගනුදෙනුවලදී දෙවරක් සිතා බලන්න. නව ආයෝජන සඳහා හෙට දිනය වඩාත් සුදුසුයි.',
        AppLang.en: isTop
            ? 'Strong workplace recognition, productive meetings, and favorable cash flow or new income opportunities.'
            : isGood
                ? 'Steady workflow and reliable financial balance; avoid impulsive spending.'
                : 'Double-check financial documents and postpone risky investments until a stronger transit.',
        AppLang.ta: isTop
            ? 'பணியிடத்தில் பாராட்டுகளும் புதிய வருமான வாய்ப்புகளும் கிடைக்கும்.'
            : isGood
                ? 'தொழில் மற்றும் நிதி நிலை சீராக இருக்கும்; தேவையற்ற செலவுகளைத் தவிர்க்கவும்.'
                : 'பணப் பரிவர்த்தனைகளில் கவனமாக இருக்கவும்.',
      };

      final loveFamily = {
        AppLang.si: isGood || isTop
            ? 'පවුලේ සාමාජිකයන් සහ සහකරු/සහකාරිය සමඟ සතුටුදායක හා සෙනෙහසින් පිරි කාලයක් ගත කළ හැකිය.'
            : 'පවුලේ කටයුතුවලදී මෘදු වචන භාවිතා කරන්න; අනවශ්‍ය වාද විවාදවලින් වළකින්න.',
        AppLang.en: isGood || isTop
            ? 'Warm conversations, mutual support, and joyful moments with spouse, partner, and family.'
            : 'Practice gentle communication and patience with loved ones to avoid minor misunderstandings.',
        AppLang.ta: isGood || isTop
            ? 'குடும்பம் மற்றும் வாழ்க்கைத் துணையுடன் மகிழ்ச்சியான நேரம் அமையும்.'
            : 'குடும்பத்தில் இனிமையாகப் பேசி வாக்குவாதங்களைத் தவிர்க்கவும்.',
      };

      final health = {
        AppLang.si: 'ප්‍රමාණවත් ජලය පානය කරන්න. උදෑසන ඇවිදීම හෝ සුළු ව්‍යායාම මගින් ශරීර සුවතාවය රැකගත හැකිය.',
        AppLang.en: 'Stay hydrated, eat light balanced meals, and take short breaks to maintain mental freshness.',
        AppLang.ta: 'போதுமான தண்ணீர் அருந்தவும் மற்றும் இலகுவான உடற்பயிற்சி செய்யவும்.',
      };

      final remedyTip = {
        AppLang.si: 'උදෑසන වැඩිහිටියන්ට ගෞරව කර මෛත්‍රී සිතින් දවස අරඹන්න. සුබ හෝරාව (${bestHora.split(' ').first}) භාවිතා කරන්න.',
        AppLang.en: 'Start your morning with mindfulness, gratitude, and schedule key tasks during Subha Hora ($bestHora).',
        AppLang.ta: 'தியானத்துடன் நாளைத் தொடங்கி சுப ஹோரையில் ($bestHora) முக்கிய பணிகளைச் செய்யவும்.',
      };

      out.add(DailyRashiPrediction(
        rashiIdx: r,
        rating: rating,
        summary: summary,
        careerFinance: careerFinance,
        loveFamily: loveFamily,
        health: health,
        remedyTip: remedyTip,
        luckyColor: {
          AppLang.si: rashi['colSi']!,
          AppLang.en: rashi['colEn']!,
          AppLang.ta: rashi['colTa']!,
        },
        luckyNumber: rashi['nums']!,
        luckyTime: bestHora,
      ));
    }
    return out;
  }

  static List<MuhurthaWindow> findSubhaMuhurthas({
    required String personDob,
    required String personTob,
    required double lat,
    required double lon,
    required double tz,
    required String eventType,
    required DateTime startDate,
  }) {
    final dobParts = personDob.split('-').map(int.parse).toList();
    final tobParts = personTob.split(':').map(int.parse).toList();
    final birthUtc = DateTime.utc(dobParts[0], dobParts[1], dobParts[2], tobParts[0], tobParts[1])
        .subtract(Duration(minutes: (tz * 60).round()));
    final birthJd = computeJulianDay(birthUtc);
    final birthAya = computeLahiriAyanamsa(birthJd);
    final birthMoonSid = _norm360((_fallbackPlanets(birthJd)['Moon']!['tropicalLon'] as double) - birthAya);
    final birthNakIdx = (birthMoonSid / (360.0 / 27.0)).floor() % 27;

    // Auspicious Nakshatras by event category
    const goodNaksByEvent = {
      'house': [3, 4, 7, 11, 12, 16, 20, 21, 22, 25, 26],
      'marriage': [3, 4, 10, 11, 12, 14, 16, 18, 20, 21, 25, 26],
      'business': [0, 3, 6, 7, 12, 13, 14, 16, 21, 26],
      'vehicle': [0, 3, 6, 7, 12, 14, 21, 22, 26],
      'education': [0, 4, 6, 7, 12, 14, 21, 26],
    };
    final preferredNaks = goodNaksByEvent[eventType] ?? goodNaksByEvent['house']!;

    const directions = [
      {AppLang.si: 'නැගෙනහිර දිශාව', AppLang.en: 'East Direction', AppLang.ta: 'கிழக்கு திசை'},
      {AppLang.si: 'උතුරු දිශාව', AppLang.en: 'North Direction', AppLang.ta: 'வடக்கு திசை'},
      {AppLang.si: 'ඊසාන දිශාව', AppLang.en: 'North-East Direction', AppLang.ta: 'வடகிழக்கு திசை'},
    ];

    final results = <MuhurthaWindow>[];
    for (var dayOffset = 0; dayOffset < 30; dayOffset++) {
      final candidate = DateTime(startDate.year, startDate.month, startDate.day + dayOffset, 8, 30);
      final utc = candidate.subtract(const Duration(hours: 5, minutes: 30));
      final jd = computeJulianDay(DateTime.utc(utc.year, utc.month, utc.day, utc.hour, utc.minute));
      final aya = computeLahiriAyanamsa(jd);
      final pls = _fallbackPlanets(jd);
      final sunSid = _norm360((pls['Sun']!['tropicalLon'] as double) - aya);
      final moonSid = _norm360((pls['Moon']!['tropicalLon'] as double) - aya);
      final nakIdx = (moonSid / (360.0 / 27.0)).floor() % 27;

      // Tara Bala check (1-9) from birth Nakshatra
      final tara = ((nakIdx - birthNakIdx + 27) % 27) % 9 + 1;
      final goodTara = [2, 4, 6, 8, 9].contains(tara); // Sampat, Kshema, Sadhana, Mitra, Parama Mitra

      final diff = _norm360(moonSid - sunSid);
      final tithiIdx = (diff / 12.0).floor() + 1;
      final tithiNum = tithiIdx <= 15 ? tithiIdx : tithiIdx - 15;
      final isRikta = [4, 9, 14].contains(tithiNum);
      final isAmavasya = tithiIdx == 30;

      if (!goodTara || isRikta || isAmavasya) continue;

      final sun0 = candidate.weekday % 7;
      final isBestWeekday = [1, 3, 4, 5].contains(sun0); // Mon, Wed, Thu, Fri
      final isPreferredNak = preferredNaks.contains(nakIdx);

      var score = 70;
      if (isBestWeekday) score += 15;
      if (isPreferredNak) score += 15;
      if (tara == 2 || tara == 9) score += 5;
      score = score.clamp(0, 100);

      final horas = getHorasForDay(candidate);
      final bestWindow = horas.subha.isNotEmpty ? horas.subha.first : '08:00–09:00';
      final rahu = getRahuKalaya(sun0);
      final tithiStr = tithiIdx <= 15 ? 'Shukla $tithiNum' : 'Krishna $tithiNum';
      final dir = directions[sun0 % directions.length];
      final nakNameSi = I18n.nakshatras[nakIdx]['si']!;
      final nakNameEn = I18n.nakshatras[nakIdx]['en']!;
      final nakNameTa = I18n.nakshatras[nakIdx]['ta']!;

      results.add(MuhurthaWindow(
        dateStr: '${candidate.year}-${candidate.month.toString().padLeft(2, '0')}-${candidate.day.toString().padLeft(2, '0')}',
        varaIdx: sun0,
        nakIdx: nakIdx,
        tithi: tithiStr,
        bestTimeWindow: bestWindow,
        rahuKalaya: rahu,
        direction: dir,
        score: score,
        guidance: {
          AppLang.si: '$nakNameSi නැකැත සහ තාරා බලය ($tara/9) ඉතා සුබයි. රාහු කාලය ($rahu) මගහැර ${dir[AppLang.si]} බලා කටයුතු අරඹන්න.',
          AppLang.en: '$nakNameEn Nakshatra with Tara Bala ($tara/9) is auspicious. Avoid Rahu Kalaya ($rahu) and face ${dir[AppLang.en]}.',
          AppLang.ta: '$nakNameTa நட்சத்திரம் மற்றும் தாரா பலம் ($tara/9) சிறப்பானது. ராகு காலம் ($rahu) தவிர்த்து ${dir[AppLang.ta]} நோக்கித் தொடங்கவும்.',
        },
      ));
    }

    results.sort((a, b) => b.score.compareTo(a.score));
    return results.take(8).toList();
  }

  static Map<String, dynamic> getFullPanchangaForDate(DateTime dtLocal) {
    final utc = dtLocal.subtract(const Duration(hours: 5, minutes: 30));
    final jd = computeJulianDay(DateTime.utc(utc.year, utc.month, utc.day, 6, 0));
    final aya = computeLahiriAyanamsa(jd);
    final pls = _fallbackPlanets(jd);
    final sunSid = _norm360((pls['Sun']!['tropicalLon'] as double) - aya);
    final moonSid = _norm360((pls['Moon']!['tropicalLon'] as double) - aya);

    final diff = _norm360(moonSid - sunSid);
    final tithiIdx = (diff / 12.0).floor() + 1;
    final tithiStr = tithiIdx <= 15 ? 'Shukla $tithiIdx' : 'Krishna ${tithiIdx - 15}';
    final nakIdx = (moonSid / (360.0 / 27.0)).floor() % 27;
    final yogaIdx = (_norm360(moonSid + sunSid) / (360.0 / 27.0)).floor() % 27 + 1;
    const karanas = ['Bava', 'Balava', 'Kaulava', 'Taitila', 'Gara', 'Vanija', 'Vishti'];
    final karana = karanas[(diff / 6.0).floor() % 7];
    final sun0 = dtLocal.weekday % 7;

    const yamaganda = [
      '12:00 – 13:30',
      '10:30 – 12:00',
      '09:00 – 10:30',
      '07:30 – 09:00',
      '06:00 – 07:30',
      '15:00 – 16:30',
      '13:30 – 15:00',
    ];
    const gulika = [
      '15:00 – 16:30',
      '13:30 – 15:00',
      '12:00 – 13:30',
      '10:30 – 12:00',
      '09:00 – 10:30',
      '07:30 – 09:00',
      '06:00 – 07:30',
    ];

    return {
      'varaIdx': sun0,
      'tithi': tithiStr,
      'tithiIdx': tithiIdx,
      'nakIdx': nakIdx,
      'yogaNum': yogaIdx,
      'karana': karana,
      'rahuKalaya': getRahuKalaya(sun0),
      'yamaganda': yamaganda[sun0],
      'gulika': gulika[sun0],
      'abhijit': '11:48 – 12:36',
      'subhaHoras': getHorasForDay(dtLocal).subha,
      'sunRashiIdx': (sunSid / 30.0).floor() % 12,
      'moonRashiIdx': (moonSid / 30.0).floor() % 12,
    };
  }

  static List<Map<String, dynamic>> getGocharaTransits(int userMoonRashiIdx) {
    final now = DateTime.now();
    final utc = now.subtract(const Duration(hours: 5, minutes: 30));
    final jd = computeJulianDay(DateTime.utc(utc.year, utc.month, utc.day, utc.hour, utc.minute));
    final aya = computeLahiriAyanamsa(jd);
    final pls = _fallbackPlanets(jd);

    const names = ['Sun', 'Moon', 'Mars', 'Mercury', 'Jupiter', 'Venus', 'Saturn', 'Rahu', 'Ketu'];
    final out = <Map<String, dynamic>>[];

    for (final pName in names) {
      final sid = _norm360((pls[pName]!['tropicalLon'] as double) - aya);
      final rashiIdx = (sid / 30.0).floor() % 12;
      final houseFromMoon = ((rashiIdx - userMoonRashiIdx + 12) % 12) + 1;
      final good = [1, 2, 3, 5, 6, 9, 10, 11].contains(houseFromMoon);
      out.add({
        'planet': pName,
        'rashiIdx': rashiIdx,
        'deg': formatDMS(sid - rashiIdx * 30.0),
        'houseFromMoon': houseFromMoon,
        'good': good,
      });
    }
    return out;
  }

  static Map<String, dynamic> calculateNumerology(String name, String dob) {
    int reduceNum(int n) {
      while (n > 9 && n != 11 && n != 22 && n != 33) {
        var s = 0;
        for (final ch in n.toString().split('')) {
          s += int.parse(ch);
        }
        n = s;
      }
      return n;
    }

    final digits = dob.replaceAll(RegExp(r'[^0-9]'), '');
    var lifeSum = 0;
    for (final ch in digits.split('')) {
      lifeSum += int.parse(ch);
    }
    final lifePath = digits.isEmpty ? 1 : reduceNum(lifeSum);

    const pyth = {
      'A': 1, 'J': 1, 'S': 1,
      'B': 2, 'K': 2, 'T': 2,
      'C': 3, 'L': 3, 'U': 3,
      'D': 4, 'M': 4, 'V': 4,
      'E': 5, 'N': 5, 'W': 5,
      'F': 6, 'O': 6, 'X': 6,
      'G': 7, 'P': 7, 'Y': 7,
      'H': 8, 'Q': 8, 'Z': 8,
      'I': 9, 'R': 9,
    };
    var nameSum = 0;
    for (final ch in name.toUpperCase().split('')) {
      nameSum += pyth[ch] ?? 0;
    }
    final destiny = nameSum == 0 ? lifePath : reduceNum(nameSum);

    return {'lifePath': lifePath, 'destiny': destiny};
  }

  static List<int> generateLotteryNumbers(String dob) {
    final digits = dob.replaceAll(RegExp(r'[^0-9]'), '');
    final seedBase = digits.isEmpty ? 19950814 : int.tryParse(digits) ?? 19950814;
    final today = DateTime.now();
    final seed = seedBase + today.year * 10000 + today.month * 100 + today.day;
    final rng = math.Random(seed);
    final set = <int>{};
    while (set.length < 6) {
      set.add(rng.nextInt(49) + 1);
    }
    final list = set.toList()..sort();
    return list;
  }

  static List<Map<String, dynamic>> drawTarotCards() {
    const deck = [
      {
        'nameSi': 'The Sun (සූර්යයා)',
        'nameEn': 'The Sun',
        'nameTa': 'சூரியன் (The Sun)',
        'icon': '☀️',
        'si': 'ජයග්‍රහණය, ප්‍රීතිය, ආත්ම විශ්වාසය සහ නව ආලෝකයක් උදා වන බව පෙන්වයි.',
        'en': 'Success, vitality, joy, and bright clarity ahead.',
        'ta': 'வெற்றி, மகிழ்ச்சி மற்றும் தெளிவான எதிர்காலத்தைக் குறிக்கிறது.',
      },
      {
        'nameSi': 'The Star (තාරකාව)',
        'nameEn': 'The Star',
        'nameTa': 'நட்சத்திரம் (The Star)',
        'icon': '🌟',
        'si': 'බලාපොරොත්තු ඉටුවීම, සුවය සහ ආධ්‍යාත්මික මගපෙන්වීම හිමිවේ.',
        'en': 'Hope, renewal, inspiration, and spiritual guidance.',
        'ta': 'நம்பிக்கை, புதுப்பித்தல் மற்றும் ஆன்மீக வழிகாட்டல் கிடைக்கும்.',
      },
      {
        'nameSi': 'Wheel of Fortune (වාසනාවේ රෝදය)',
        'nameEn': 'Wheel of Fortune',
        'nameTa': 'அதிர்ஷ்ட சக்கரம்',
        'icon': '☸️',
        'si': 'හදිසි ධනාත්මක වෙනසක් සහ වාසනාවන්ත කාල පරිච්ඡේදයක් ආරම්භ වේ.',
        'en': 'Turning point, good fortune, and destined positive change.',
        'ta': 'நல்ல திருப்புமுனை மற்றும் அதிர்ஷ்ட காலத்தைக் குறிக்கிறது.',
      },
      {
        'nameSi': 'The Empress (මහේෂිකාව)',
        'nameEn': 'The Empress',
        'nameTa': 'பேரரசி (The Empress)',
        'icon': '👑',
        'si': 'සමෘද්ධිය, පවුලේ සතුට, නිර්මාණශීලීත්වය සහ මූල්‍ය වර්ධනය.',
        'en': 'Abundance, nurturing relationships, creativity, and prosperity.',
        'ta': 'செழிப்பு, குடும்ப மகிழ்ச்சி மற்றும் படைப்பாற்றல் வளரும்.',
      },
      {
        'nameSi': 'The Magician (මායාකරු)',
        'nameEn': 'The Magician',
        'nameTa': 'மந்திரவாதி (The Magician)',
        'icon': '🪄',
        'si': 'ඔබ සතු හැකියාවන්ගෙන් ඉහළ ප්‍රතිඵල ලබා ගැනීමට හොඳම කාලයයි.',
        'en': 'Manifestation, skill mastery, and turning ideas into reality.',
        'ta': 'திறமைகளைப் பயன்படுத்தி எண்ணங்களை நனவாக்கும் நேரம்.',
      },
      {
        'nameSi': 'The Chariot (රථාචාර්යයා)',
        'nameEn': 'The Chariot',
        'nameTa': 'தேர் (The Chariot)',
        'icon': '🛡️',
        'si': 'දැඩි අධිෂ්ඨානයෙන් බාධක ජයගෙන ඉදිරියට යාමට හැකි වේ.',
        'en': 'Determination, willpower, victory over obstacles, and travel.',
        'ta': 'மன உறுதியுடன் தடைகளை வென்று முன்னேறுவீர்கள்.',
      },
      {
        'nameSi': 'Strength (ශක්තිය)',
        'nameEn': 'Strength',
        'nameTa': 'வலிமை (Strength)',
        'icon': '🦁',
        'si': 'ඉවසීම, කරුණාව සහ අභ්‍යන්තර ධෛර්යය මගින් සියල්ල ජය ගනී.',
        'en': 'Inner courage, patience, compassion, and quiet resilience.',
        'ta': 'பொறுமை, கருணை மற்றும் உள்ளார்ந்த தைரியத்தால் வெற்றி பெறுவீர்கள்.',
      },
      {
        'nameSi': 'The Hermit (තාපසයා)',
        'nameEn': 'The Hermit',
        'nameTa': 'துறவி (The Hermit)',
        'icon': '🏮',
        'si': 'ගැඹුරු චින්තනය, ඥානය සහ නිවැරදි තීරණ ගැනීමේ කාලයයි.',
        'en': 'Inner wisdom, reflection, and seeking deeper truth.',
        'ta': 'ஆழ்ந்த சிந்தனை மற்றும் சரியான முடிவெடுக்கும் காலம்.',
      },
    ];
    final rng = math.Random();
    final copy = List<Map<String, dynamic>>.from(deck)..shuffle(rng);
    return copy.take(3).toList();
  }
}
