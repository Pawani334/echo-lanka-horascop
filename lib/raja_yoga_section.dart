import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'astrology_engine.dart';
import 'i18n.dart';
import 'payhere_button.dart';
import 'platform_helper.dart';

class RajaYogaInfo {
  final String nameSi;
  final String nameEn;
  final String nameTa;
  final String detailSi;
  final String detailEn;
  final String detailTa;
  final bool isPresent;

  const RajaYogaInfo({
    required this.nameSi,
    required this.nameEn,
    required this.nameTa,
    required this.detailSi,
    required this.detailEn,
    required this.detailTa,
    required this.isPresent,
  });
}

class RajaYogaSection extends StatefulWidget {
  final HoroscopeResult chart;
  final AppLang lang;
  final String userId;

  const RajaYogaSection({
    super.key,
    required this.chart,
    required this.lang,
    required this.userId,
  });

  @override
  State<RajaYogaSection> createState() => _RajaYogaSectionState();
}

class _RajaYogaSectionState extends State<RajaYogaSection> {
  bool _unlocked = false;

  String get _storageKey => 'echo_lanka_rajayoga_paid_${widget.userId}';

  @override
  void initState() {
    super.initState();
    _unlocked = PlatformHelper.getLocalStorage(_storageKey) == 'true';
    _checkFirestore();
  }

  Future<void> _checkFirestore() async {
    if (widget.userId == 'guest') return;
    try {
      final doc = await FirebaseFirestore.instance.collection('users').doc(widget.userId).get();
      if (doc.exists && doc.data()?['rajayoga_paid'] == true && mounted) {
        setState(() => _unlocked = true);
        PlatformHelper.setLocalStorage(_storageKey, 'true');
      }
    } catch (_) {}
  }

  Future<void> _markUnlocked() async {
    PlatformHelper.setLocalStorage(_storageKey, 'true');
    if (mounted) setState(() => _unlocked = true);
    if (widget.userId != 'guest') {
      try {
        await FirebaseFirestore.instance.collection('users').doc(widget.userId).set(
          {'rajayoga_paid': true, 'rajayoga_paid_at': FieldValue.serverTimestamp()},
          SetOptions(merge: true),
        );
      } catch (_) {}
    }
  }

  List<RajaYogaInfo> _analyzeRajaYogas(HoroscopeResult c) {
    final lagnaIdx = c.lagna.rashiIdx;
    final sun = c.planets['Sun']!;
    final moon = c.planets['Moon']!;
    final mars = c.planets['Mars']!;
    final mer = c.planets['Mercury']!;
    final jup = c.planets['Jupiter']!;
    final ven = c.planets['Venus']!;
    final sat = c.planets['Saturn']!;

    bool inKendra(int h) => [1, 4, 7, 10].contains(h);
    bool inTrikona(int h) => [1, 5, 9].contains(h);

    final list = <RajaYogaInfo>[];

    // 1. Pancha Mahapurusha Yogas
    if (inKendra(mars.house) && [0, 7, 9].contains(mars.rashiIdx)) {
      list.add(const RajaYogaInfo(
        nameSi: '👑 රුචක මහා පුරුෂ රාජයෝගය',
        nameEn: '👑 Ruchaka Mahapurusha Raja Yoga',
        nameTa: '👑 ருசக மகாபுருஷ ராஜயோகம்',
        detailSi: 'කුජ ග්‍රහයා කේන්ද්‍රස්ථානයක (1, 4, 7, 10) ස්වක්ෂේත්‍රව හෝ උච්චව පිහිටීමෙන් මෙම බලවත් රාජයෝගය උදා වේ. අභීත නායකත්වය, දේපළ ඉඩකඩම් හිමිකම, උසස් තනතුරු සහ සතුරන් පරාජය කිරීමේ ශක්තිය හිමිවේ.',
        detailEn: 'Mars placed in a Kendra (1, 4, 7, 10) in Aries, Scorpio, or Capricorn bestows fearless leadership, property wealth, high authority, and victory over rivals.',
        detailTa: 'செவ்வாய் கேந்திரத்தில் ஆட்சி அல்லது உச்சம் பெறுவதால் தலைமைத்துவம், சொத்து மற்றும் உயர்ந்த பதவி கிடைக்கும்.',
        isPresent: true,
      ));
    }
    if (inKendra(mer.house) && [2, 5].contains(mer.rashiIdx)) {
      list.add(const RajaYogaInfo(
        nameSi: '👑 භද්‍ර මහා පුරුෂ රාජයෝගය',
        nameEn: '👑 Bhadra Mahapurusha Raja Yoga',
        nameTa: '👑 பத்ர மகாபுருஷ ராஜயோகம்',
        detailSi: 'බුධ ග්‍රහයා කේන්ද්‍රස්ථානයක මිථුන හෝ කන්‍යා රාශියේ බලවත්ව පිහිටීමෙන් උදා වේ. තීක්ෂණ බුද්ධිය, ව්‍යාපාරික ඥානය, උසස් අධ්‍යාපනය සහ කථිකත්වයෙන් රාජ්‍ය හා සමාජ ගෞරවය හිමිවේ.',
        detailEn: 'Mercury in a Kendra in Gemini or Virgo grants sharp intellect, business mastery, higher education, and persuasive eloquence.',
        detailTa: 'புதன் கேந்திரத்தில் ஆட்சி/உச்சம் பெறுவதால் புத்திசாலித்தனம், வியாபார வெற்றி மற்றும் உயர் கல்வி கிட்டும்.',
        isPresent: true,
      ));
    }
    if (inKendra(jup.house) && [3, 8, 11].contains(jup.rashiIdx)) {
      list.add(const RajaYogaInfo(
        nameSi: '👑 හංස මහා පුරුෂ රාජයෝගය',
        nameEn: '👑 Hamsa Mahapurusha Raja Yoga',
        nameTa: '👑 ஹம்ச மகாபுருஷ ராஜயோகம்',
        detailSi: 'ගුරු ග්‍රහයා කේන්ද්‍රස්ථානයක කටක, ධනු හෝ මීන රාශියේ පිහිටීමෙන් මෙම උතුම් රාජයෝගය සෑදේ. ධාර්මික බව, ප්‍රඥාව, උසස් තනතුරු, ධන සම්පත් සහ සැමගේ ගෞරවය හිමිවේ.',
        detailEn: 'Jupiter in a Kendra in Cancer, Sagittarius, or Pisces blesses the native with wisdom, righteousness, high status, and enduring prosperity.',
        detailTa: 'குரு கேந்திரத்தில் ஆட்சி/உச்சம் பெறுவதால் ஞானம், செல்வம் மற்றும் சமூக மரியாதை கிடைக்கும்.',
        isPresent: true,
      ));
    }
    if (inKendra(ven.house) && [1, 6, 11].contains(ven.rashiIdx)) {
      list.add(const RajaYogaInfo(
        nameSi: '👑 මාලව්‍ය මහා පුරුෂ රාජයෝගය',
        nameEn: '👑 Malavya Mahapurusha Raja Yoga',
        nameTa: '👑 மாளவ்ய மகாபுருஷ ராஜயோகம்',
        detailSi: 'ශුක්‍ර ග්‍රහයා කේන්ද්‍රස්ථානයක වෘෂභ, තුලා හෝ මීන රාශියේ සිටීමෙන් උදා වේ. සුඛෝපභෝගී ජීවිතය, යාන වාහන, අලංකාර නිවාස, කලා හැකියාව සහ ප්‍රීතිමත් විවාහ දිවිය හිමිවේ.',
        detailEn: 'Venus in a Kendra in Taurus, Libra, or Pisces bestows luxury, vehicles, artistic fame, and a harmonious marriage.',
        detailTa: 'சுக்கிரன் கேந்திரத்தில் ஆட்சி/உச்சம் பெறுவதால் ஆடம்பர வாழ்க்கை, வாகனம் மற்றும் இனிய இல்லறம் அமையும்.',
        isPresent: true,
      ));
    }
    if (inKendra(sat.house) && [6, 9, 10].contains(sat.rashiIdx)) {
      list.add(const RajaYogaInfo(
        nameSi: '👑 ශශ මහා පුරුෂ රාජයෝගය',
        nameEn: '👑 Shasha Mahapurusha Raja Yoga',
        nameTa: '👑 சச மகாபுருஷ ராஜயோகம்',
        detailSi: 'ශනි ග්‍රහයා කේන්ද්‍රස්ථානයක තුලා, මකර හෝ කුම්භ රාශියේ පිහිටීමෙන් උදා වේ. විශාල පිරිසක් පාලනය කිරීමේ නායකත්වය, දේශපාලන හෝ පරිපාලන බලය සහ ස්ථාවර දේපළ දියුණුව ලැබේ.',
        detailEn: 'Saturn in a Kendra in Libra, Capricorn, or Aquarius gives administrative authority, mass leadership, and long-term wealth.',
        detailTa: 'சனி கேந்திரத்தில் ஆட்சி/உச்சம் பெறுவதால் நிர்வாக அதிகாரம் மற்றும் நிலையான சொத்து சேரும்.',
        isPresent: true,
      ));
    }

    // 2. Gajakesari Raja Yoga
    final jupFromMoon = ((jup.rashiIdx - moon.rashiIdx + 12) % 12) + 1;
    if ([1, 4, 7, 10].contains(jupFromMoon)) {
      list.add(const RajaYogaInfo(
        nameSi: '👑 ගජකේසරී රාජයෝගය',
        nameEn: '👑 Gajakesari Raja Yoga',
        nameTa: '👑 கஜகேசரி ராஜயோகம்',
        detailSi: 'චන්ද්‍රයාගෙන් කේන්ද්‍රස්ථානයක (1, 4, 7, 10) ගුරු ග්‍රහයා පිහිටීමෙන් ඇත්-සිංහ බලය වැනි කීර්තිය, ප්‍රඥාව, සමාජ පිළිගැනීම සහ ආර්ථික ස්ථාවරත්වය උදා වේ.',
        detailEn: 'Jupiter in a Kendra from the Moon creates Gajakesari Yoga, granting noble character, fame, and lasting financial stability.',
        detailTa: 'சந்திரனுக்கு கேந்திரத்தில் குரு இருப்பதால் புகழ், அறிவு மற்றும் செல்வம் பெருகும்.',
        isPresent: true,
      ));
    }

    // 3. Dharma-Karmadhipati Raja Yoga (9th & 10th Lords)
    final rashi9 = (lagnaIdx + 8) % 12;
    final rashi10 = (lagnaIdx + 9) % 12;
    final lord9 = I18n.rashis[rashi9]['lord']!;
    final lord10 = I18n.rashis[rashi10]['lord']!;
    final p9 = c.planets[lord9];
    final p10 = c.planets[lord10];
    if (p9 != null && p10 != null && ((p9.rashiIdx == p10.rashiIdx) || ((p9.rashiIdx - p10.rashiIdx).abs() == 6) || (inKendra(p9.house) && inTrikona(p10.house)))) {
      list.add(RajaYogaInfo(
        nameSi: '👑 ධර්ම-කර්මාධිපති රාජයෝගය ($lord9 + $lord10)',
        nameEn: '👑 Dharma-Karmadhipati Raja Yoga ($lord9 + $lord10)',
        nameTa: '👑 தர்ம-கர்மாதிபதி ராஜயோகம் ($lord9 + $lord10)',
        detailSi: '9 වැන්නාධිපති ($lord9) සහ 10 වැන්නාධිපති ($lord10) සුබ සංයෝගයකින් හෝ සප්තම දෘෂ්ටියෙන් සම්බන්ධ වීමෙන් උසස් වෘත්තීය ජයග්‍රහණ, වාසනාව සහ සමාජ නායකත්වය හිමිවේ.',
        detailEn: '9th lord ($lord9) and 10th lord ($lord10) connect favorably, conferring career excellence, good fortune, and high public recognition.',
        detailTa: '9 மற்றும் 10-ஆம் அதிபதிகள் இணைவதால் தொழில் உச்சம் மற்றும் அதிர்ஷ்டம் கிட்டும்.',
        isPresent: true,
      ));
    }

    // 4. Budhaditya Raja Yoga
    if (sun.rashiIdx == mer.rashiIdx) {
      list.add(const RajaYogaInfo(
        nameSi: '👑 බුධාදිත්‍ය රාජයෝගය',
        nameEn: '👑 Budhaditya Raja Yoga',
        nameTa: '👑 புதாதித்ய ராஜயோகம்',
        detailSi: 'රවි හා බුධ එකම රාශියක සංයෝග වීමෙන් තීක්ෂණ බුද්ධිය, උසස් පරිපාලන හැකියාව සහ විභාග හා වෘත්තීය ජයග්‍රහණ ලැබේ.',
        detailEn: 'Conjunction of Sun and Mercury bestows sharp intelligence, administrative skill, and academic/professional excellence.',
        detailTa: 'சூரியன் மற்றும் புதன் இணைவதால் அறிவாற்றலும் நிர்வாகத் திறனும் வளரும்.',
        isPresent: true,
      ));
    }

    // 5. Lakshmi / Dhana Yoga
    final rashi5 = (lagnaIdx + 4) % 12;
    final rashi11 = (lagnaIdx + 10) % 12;
    final p5 = c.planets[I18n.rashis[rashi5]['lord']!];
    final p11 = c.planets[I18n.rashis[rashi11]['lord']!];
    if ((p5 != null && (inKendra(p5.house) || inTrikona(p5.house))) || (p11 != null && [1, 2, 5, 9, 11].contains(p11.house))) {
      list.add(const RajaYogaInfo(
        nameSi: '👑 ලක්ෂ්මී / ධන රාජයෝගය',
        nameEn: '👑 Lakshmi / Dhana Raja Yoga',
        nameTa: '👑 லட்சுமி / தன ராஜயோகம்',
        detailSi: 'ධන, පුණ්‍ය සහ ලාභ ස්ථානාධිපතීන් බලවත්ව පිහිටීම නිසා ජීවිතයේ මැද භාගය වන විට ස්ථාවර ධනය, ඉඩකඩම් සහ ආර්ථික සමෘද්ධිය හිමිවේ.',
        detailEn: 'Strong placement of wealth and fortune lords ensures steady financial abundance, assets, and prosperity.',
        detailTa: 'தன மற்றும் பாக்கிய ஸ்தான அதிபதிகள் வலுவாக இருப்பதால் செல்வ வளம் பெருகும்.',
        isPresent: true,
      ));
    }

    // Fallback baseline Rajayoga potential if none of the exact classics triggered
    if (list.isEmpty) {
      final lagnaLordName = I18n.rashis[lagnaIdx]['lord']!;
      final lagnaLord = c.planets[lagnaLordName]!;
      list.add(RajaYogaInfo(
        nameSi: '✨ කේන්ද්‍ර-ත්‍රිකෝණ බල යෝගය ($lagnaLordName)',
        nameEn: '✨ Kendra-Trikona Strength Yoga ($lagnaLordName)',
        nameTa: '✨ கேந்திர-திரிகோண யோகம் ($lagnaLordName)',
        detailSi: 'ඔබේ ලග්නාධිපති $lagnaLordName ග්‍රහයා ${lagnaLord.house} වන භාවයේ සිටීමෙන් උත්සාහය, කැපවීම සහ ගුරු/ශනි දශා කාලවලදී ක්‍රමික රාජයෝග බලය හා දියුණුව උදා වේ.',
        detailEn: 'Your Lagna Lord $lagnaLordName in House ${lagnaLord.house} builds progressive rise through perseverance and favorable Dasha periods.',
        detailTa: 'லக்னாதிபதி $lagnaLordName ${lagnaLord.house}-வது வீட்டில் இருப்பதால் முயற்சியால் உயர்வு கிட்டும்.',
        isPresent: true,
      ));
    }

    return list;
  }

  @override
  Widget build(BuildContext context) {
    final l = widget.lang;
    final yogas = _analyzeRajaYogas(widget.chart);

    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 18),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xD9161D3D), Color(0xD90E142C)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0x88F5C451), width: 1.4),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Text('👑 ', style: TextStyle(fontSize: 22)),
              Expanded(
                child: Text(
                  l == AppLang.si
                      ? 'ඔබේ කේන්දරයේ රාජයෝග සහ සම්පූර්ණ විග්‍රහය'
                      : l == AppLang.ta
                          ? 'உங்கள் ஜாதகத்தின் ராஜயோகங்கள் & முழு விளக்கம்'
                          : 'Your Raja Yogas & Full Astrological Analysis',
                  style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold, color: Color(0xFFFDE68A)),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: _unlocked ? const Color(0x3334D399) : const Color(0x33F5C451),
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(color: _unlocked ? const Color(0xFF34D399) : const Color(0xFFF5C451)),
                ),
                child: Text(
                  _unlocked
                      ? (l == AppLang.si ? '✔ විවෘතයි' : '✔ Unlocked')
                      : (l == AppLang.si ? 'රු. 400.00' : 'LKR 400.00'),
                  style: TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.bold,
                    color: _unlocked ? const Color(0xFF6EE7B7) : const Color(0xFFFDE68A),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          if (!_unlocked) ...[
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xBF070B19),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: const Color(0x44F5C451)),
              ),
              child: Column(
                children: [
                  Text(
                    l == AppLang.si
                        ? '🔒 ඔබේ කේන්දරයේ හඳුනාගත් රාජයෝග ${yogas.length}ක් ඇත!\nසම්පූර්ණ රාජයෝග නාමයන් සහ දීර්ඝ විස්තරය බැලීමට රු. 400.00 ක් ගෙවා විවෘත කරන්න.'
                        : '🔒 ${yogas.length} Raja Yoga(s) detected in your birth chart!\nPay LKR 400.00 via PayHere to unlock the complete Raja Yoga report.',
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontSize: 13.5, height: 1.5, color: Color(0xFFE2E8F0)),
                  ),
                  const SizedBox(height: 14),
                  const PayHereButtonWidget(),
                  const SizedBox(height: 8),
                  TextButton.icon(
                    onPressed: _markUnlocked,
                    icon: const Icon(Icons.verified_outlined, size: 16, color: Color(0xFF6EE7B7)),
                    label: Text(
                      l == AppLang.si
                          ? 'ගෙවීම සම්පූර්ණයි — රාජයෝග විස්තරය බලන්න'
                          : 'Payment Completed — Unlock Raja Yoga Report',
                      style: const TextStyle(color: Color(0xFF6EE7B7), fontSize: 12.5, fontWeight: FontWeight.bold),
                    ),
                  ),
                ],
              ),
            ),
          ] else ...[
            ...yogas.map(
              (y) => Container(
                width: double.infinity,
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
                    Text(
                      l == AppLang.si
                          ? y.nameSi
                          : l == AppLang.ta
                              ? y.nameTa
                              : y.nameEn,
                      style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: Color(0xFFFDE68A)),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      l == AppLang.si
                          ? y.detailSi
                          : l == AppLang.ta
                              ? y.detailTa
                              : y.detailEn,
                      style: const TextStyle(fontSize: 13.5, height: 1.55, color: Color(0xFFE2E8F0)),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
