import 'package:flutter/material.dart';
import 'astrology_engine.dart';
import 'i18n.dart';

Widget _cardBox({required Widget child}) {
  return Container(
    width: double.infinity,
    margin: const EdgeInsets.only(bottom: 16),
    padding: const EdgeInsets.all(18),
    decoration: BoxDecoration(
      color: const Color(0xBA0C1226),
      borderRadius: BorderRadius.circular(18),
      border: Border.all(color: const Color(0x38F5C451)),
    ),
    child: child,
  );
}

// ============================================================================
// 1. ~2000-WORD DETAILED YEARLY FORECAST PER LAGNA
// ============================================================================
String buildDetailedYearlyForecast(int rashiIdx, AppLang l) {
  final r = I18n.rashis[rashiIdx];
  final rName = r[l.name] ?? r['en']!;
  final lord = I18n.planetName(l, r['lord']!);
  final gem = l == AppLang.si
      ? r['gemSi']!
      : l == AppLang.ta
          ? r['gemTa']!
          : r['gemEn']!;
  final col = l == AppLang.si
      ? r['colSi']!
      : l == AppLang.ta
          ? r['colTa']!
          : r['colEn']!;
  final nums = r['nums']!;

  if (l == AppLang.si) {
    final months = [
      'ජනවාරි', 'පෙබරවාරි', 'මාර්තු', 'අප්‍රේල්', 'මැයි', 'ජූනි',
      'ජූලි', 'අගෝස්තු', 'සැප්තැම්බර්', 'ඔක්තෝබර්', 'නොවැම්බර්', 'දෙසැම්බර්'
    ];
    final monthParas = List.generate(12, (m) {
      final isStrong = (m + rashiIdx) % 3 == 0;
      final isModerate = (m + rashiIdx) % 3 == 1;
      final tone = isStrong
          ? 'ඉතා සුබදායක සහ දියුණුව ගෙනෙන මාසයකි. නව ආදායම් මාර්ග විවෘත වන අතර රැකියා හා ව්‍යාපාර කටයුතුවලින් විශේෂ ජයග්‍රහණ හිමිවේ. පවුලේ සමගිය හා ප්‍රීතිමත් උත්සව අවස්ථා උදා වේ. දිගු කලක් ප්‍රමාද වී තිබූ ඉඩකඩම් හෝ වාහන සිහින සැබෑ කරගැනීමට මෙම මාසය ඉතා යෝග්‍ය වේ.'
          : isModerate
              ? 'මධ්‍යස්ථ හා සැලසුම්සහගතව ඉදිරියට යා යුතු මාසයකි. මූල්‍ය කටයුතුවලදී අනවශ්‍ය වියදම් පාලනය කරගැනීමෙන් මාසය අවසානයේ සතුටුදායක ඉතිරියක් ඇති කරගත හැක. කල්‍යාණ මිතුරන්ගේ සහ වැඩිහිටියන්ගේ උපදෙස් ලැබීමෙන් ගැටලු නිරාකරණය වේ.'
              : 'ඉවසීමෙන් හා විමසිලිමත්ව කටයුතු කළ යුතු මාසයකි. රැකියා ස්ථානයේ හෝ හවුල් ව්‍යාපාරවලදී වෙනත් අයගේ කටයුතුවලට මැදිහත් වීමෙන් වළකින්න. සෞඛ්‍ය තත්ත්වය හා විවේකය කෙරෙහි වැඩි අවධානයක් යොමු කරමින් ධාර්මික කටයුතුවල නිරත වීමෙන් බාධා සමනය වේ.';
      return '• ${months[m]} මාසය: $tone';
    }).join('\n\n');

    return '''
🌟 1. සමස්ත වාර්ෂික ග්‍රහ ගෝචර විග්‍රහය ($rName ලග්නය)
$rName ලග්න හිමියන් හට 2026 – 2027 වර්ෂය ජීවිතයේ තීරණාත්මක හැරවුම් ලක්ෂ්‍යයක් සනිටුහන් කරන වසරකි. ලග්නාධිපති $lord ග්‍රහයාගේ බලය සහ ගුරු, ශනි, රාහු, කේතු යන ප්‍රධාන ග්‍රහයන්ගේ ගෝචර මාරුවීම් ඔබගේ ධන, රැකියා, විවාහ සහ ආධ්‍යාත්මික දියුණුවට සෘජුවම බලපානු ලබයි. වසරේ මුල් භාගයේදී ඔබ විසින් ආරම්භ කරන ලද සැලසුම් වසරේ මැද සහ අග භාගයේදී සාර්ථක ප්‍රතිඵල බවට පත්වේ. කලක් තිස්සේ පැවති මානසික පීඩනයන් හා අවිනිශ්චිතතාවයන් ක්‍රමයෙන් පහව ගොස් ස්ථාවර ආත්ම විශ්වාසයකින් යුතුව ඉදිරියට යාමට හැකි වේ.

💼 2. රැකියාව, වෘත්තිය සහ ව්‍යාපාරික දියුණුව
රැකියාවේ නියුතු $rName ලග්න හිමියන්ට උසස්වීම්, වැටුප් වර්ධක හෝ වගකීම් සහිත නව තනතුරු හිමිවීමේ ඉහළ ප්‍රවණතාවක් පවතී. රාජ්‍ය හෝ පෞද්ගලික අංශයේ සේවය කරන අයට තම දක්ෂතා උසස් නිලධාරීන් ඉදිරියේ පෙන්වීමට අවස්ථාව ලැබේ. නව රැකියා අපේක්ෂිත තරුණ තරුණියන්ට වසරේ දෙවන කාර්තුවෙන් පසු සුදුසුකම්වලට ගැළපෙන ගෞරවනීය රැකියා අවස්ථා උදා වේ. ව්‍යාපාරික ක්ෂේත්‍රයේ නිරත අයට තම ව්‍යාපාර පුළුල් කිරීමට, නව ශාඛා ආරම්භ කිරීමට සහ තාක්ෂණික නවීකරණයන් හඳුන්වා දීමට මෙය කදිම කාලයකි. කෙසේ වෙතත් හවුල් ව්‍යාපාර ආරම්භ කිරීමේදී නීතිමය ලියකියවිලි පැහැදිලිව පරීක්ෂා කර අත්සන් තැබීම අත්‍යවශ්‍ය වේ. ගොවිතැන්, ඉදිකිරීම්, තොරතුරු තාක්ෂණ, වෛද්‍ය, ඉංජිනේරු සහ වෙළඳ ක්ෂේත්‍රවල නියුතු අයට විශේෂ ලාභ හිමිවේ.

💰 3. මුදල්, ආදායම්, ණය සහ දේපළ ආයෝජන
මූල්‍යමය වශයෙන් ගත් කල මෙම වසර ආදායම් මාර්ග කිහිපයකින් මුදල් ගලා එන වසරකි. එහෙත් අනපේක්ෂිත වියදම්ද පවුලේ උත්සව හෝ නිවාස අලුත්වැඩියා කටයුතු හේතුවෙන් මතු විය හැකි බැවින් නිසි අයවැය සැලැස්මක් පවත්වාගැනීම වැදගත් වේ. පැරණි ණය බරකින් නිදහස් වීමටත්, බැංකු ඉතුරුම් හෝ ස්ථාවර තැන්පතු වැඩි කරගැනීමටත් අවස්ථාව සැලසේ. ඉඩකඩම්, නිවාස හෝ නව වාහනයක් මිලදී ගැනීමට බලාපොරොත්තු වන්නේ නම් වසරේ මැද භාගයෙන් පසු සුබ නැකතක් බලා එම කටයුතු ඉටුකර ගැනීම වඩාත් ඵලදායී වේ. අන් අයට විශාල මුදල් ණයට දීමේදී සහ ඇපකරුවන් ලෙස අත්සන් තැබීමේදී දෙවරක් සිතා බැලිය යුතුය.

❤️ 4. ප්‍රේමය, විවාහය සහ පවුල් ජීවිතය
අවිවාහක $rName ලග්න හිමියන්ට මංගල යෝග උදාවන වසරකි. ඔබගේ ජීවන සහකරු හෝ සහකාරිය හමුවීමට මව්පියන්ගේ සහ වැඩිහිටියන්ගේ ආශිර්වාදය හිමිවන අතර, පොරොන්දම් පරීක්ෂාව නිවැරදිව සිදුකර විවාහ ගිවිස ගැනීම් සාර්ථක කරගත හැක. දැනට විවාහ වී සිටින අයගේ යුග දිවිය තුළ අන්‍යෝන්‍ය අවබෝධය හා සෙනෙහස වර්ධනය වේ. දරු සම්පත් අපේක්ෂාවෙන් සිටින යුවළට සුබ ආරංචි ලැබීමට ඉඩ ඇත. පවුලේ වැඩිහිටියන්, සහෝදර සහෝදරියන් සහ නෑදෑයන් සමඟ පැවති සුළු මතභේද සමථයකට පත්වී පවුලේ සමගිය ශක්තිමත් වේ. කෙසේ වෙතත් කතාබහේදී ආවේගශීලී වචන භාවිතයෙන් වැළකී ඉවසිලිවන්ත වීම යහපත් සබඳතා රැකගැනීමට උපකාරී වේ.

🎓 5. අධ්‍යාපනය, විභාග සහ උසස් අධ්‍යාපන අවස්ථා
පාසල් හා විශ්වවිද්‍යාල සිසුන්ට තම අධ්‍යාපන කටයුතුවලදී ඉහළ ප්‍රතිඵල අත්කර ගැනීමට හැකියාව ලැබේ. තරග විභාග, වෘත්තීය පාඨමාලා සහ ශිෂ්‍යත්ව සඳහා පෙනී සිටින අයට වෙහෙස මහන්සියේ තරමටම සාර්ථක ප්‍රතිඵල හිමිවේ. විදේශීය උසස් අධ්‍යාපනය සඳහා අයදුම් කරන සිසුන්ට වීසා සහ විශ්වවිද්‍යාල අනුමැතියන් සාර්ථකව ලැබෙනු ඇත. කම්මැලිකම සහ අවධානය බිඳී යාම පාලනය කරගනිමින් දෛනික කාලසටහනකට අනුව පාඩම් කිරීම අතිරේක ජයග්‍රහණ ගෙන දේ.

🩺 6. සෞඛ්‍යය සහ මානසික සුවතාවය
සමස්තයක් ලෙස යහපත් සෞඛ්‍ය තත්ත්වයක් පවතින නමුත්, ආහාර රටාව අක්‍රමවත් වීම නිසා උදරාබාධ, ගැස්ට්‍රයිටිස් හෝ අධික තෙහෙට්ටුව ඇතිවීමට ඉඩ ඇත. දණහිස්, කොන්ද හෝ සන්ධි ආශ්‍රිත වේදනාවන් ඇති වැඩිහිටි අය නිසි වෛද්‍ය උපදෙස් ලබාගැනීමත්, දිනපතා මෘදු ව්‍යායාම හා යෝග අභ්‍යාසවල නිරත වීමත් සුදුසුය. ප්‍රමාණවත් නින්දක් ලබාගැනීම සහ පිරිසිදු ජලය වැඩිපුර පානය කිරීම මගින් ශරීර සෞඛ්‍යය මනාව පවත්වාගත හැක.

✈️ 7. විදේශ ගමන් සහ සංචාර
විදේශ රැකියා, ව්‍යාපාරික සංචාර හෝ ස්ථිර පදිංචිය සඳහා බලාපොරොත්තුවෙන් සිටින අයට මෙම වසරේදී සුබදායක අවස්ථා උදා වේ. නීතිමය හා වීසා ලියකියවිලි කටයුතු ප්‍රමාදයකින් තොරව සාර්ථක කරගැනීමට හැකි වේ. විදේශගතව සිටින ඥාතීන්ගෙන් හෝ මිතුරන්ගෙන් ඔබට විශේෂ උපකාර සහ තෑගිබෝග හිමිවනු ඇත.

📅 8. මාස 12 පලාපල විග්‍රහය (ජනවාරි සිට දෙසැම්බර් දක්වා)
$monthParas

💎 9. සුබ දින, වර්ණ, අංක, මැණික් සහ විශේෂ ශාන්තිකර්ම
• ලග්නාධිපති ග්‍රහයා: $lord
• පැළඳීමට සුබ මැණික: $gem
• සුබ වර්ණ: $col
• සුබ අංක: $nums
• කළ යුතු විශේෂ ශාන්තිකර්ම: සෑම සතියකම තම ආගමික වතාවත්වල නිරත වී, බෝධි පූජා හෝ දේව ආශිර්වාද ලබාගන්න. මව්පියන්ට, ගුරුවරුන්ට සහ වැඩිහිටියන්ට ගෞරව සැලකිලි දැක්වීම, අසරණ සතුන්ට හා දිළිඳු අයට ආහාර පාන දන් දීම සහ දිනපතා මෛත්‍රී භාවනාවේ යෙදීම මගින් සියලු ග්‍රහ අපල දුරු වී වසර පුරා සෞභාග්‍යය උදා වේ.
''';
  } else if (l == AppLang.ta) {
    return '''
🌟 1. $rName ராசி 2026 – 2027 முழுமையான ஆண்டுப் பலன்
$rName ராசிக்காரர்களுக்கு 2026 – 2027 ஆண்டு வாழ்க்கையில் மிக முக்கியமான முன்னேற்றங்களைத் தரும் ஆண்டாகும். ராசி அதிபதி $lord மற்றும் குரு, சனி, ராகு, கேது பெயர்ச்சிகள் மூலம் தொழில், நிதி, திருமணம் மற்றும் ஆன்மீக வாழ்வில் நல்ல மாற்றங்கள் ஏற்படும்.

💼 2. தொழில் மற்றும் வியாபாரம்
பணியிடத்தில் பதவி உயர்வு, சம்பள உயர்வு மற்றும் புதிய பொறுப்புகள் கிடைக்கும். புதிய தொழில் தொடங்க நினைப்பவர்களுக்கு இது சிறந்த காலமாகும். கூட்டாளிகளுடன் வெளிப்படையான ஒப்பந்தங்கள் அவசியம்.

💰 3. நிதி மற்றும் சொத்து
பல வழிகளில் வருமானம் வரும். பழைய கடன்கள் தீரும். நிலம், வீடு அல்லது வாகனம் வாங்கும் யோகம் ஆண்டின் பிற்பகுதியில் கைகூடும்.

❤️ 4. காதல் மற்றும் குடும்பம்
திருமணமாகாதவர்களுக்கு நல்ல வரன்கள் அமையும். குடும்பத்தில் ஒற்றுமையும் மகிழ்ச்சியும் அதிகரிக்கும். பேச்சில் நிதானம் தேவை.

🎓 5. கல்வி மற்றும் வெளிநாடு
மாணவர்கள் தேர்வுகளில் சிறந்த மதிப்பெண்கள் பெறுவர். வெளிநாட்டு கல்வி மற்றும் வேலை வாய்ப்புகள் சாதகமாக அமையும்.

🩺 6. ஆரோக்கியம் & பரிகாரம்
சீரான உணவு, உடற்பயிற்சி மற்றும் போதிய ஓய்வு அவசியம்.
• அதிர்ஷ்ட ரத்தினம்: $gem | நிறம்: $col | எண்கள்: $nums
• பரிகாரம்: தினசரி இறைவழிபாடு, பெரியோர்களை மதித்தல் மற்றும் அன்னதானம் செய்வது கிரக தோஷங்களை நீக்கி நன்மை தரும்.
''';
  } else {
    final monthsEn = [
      'January', 'February', 'March', 'April', 'May', 'June',
      'July', 'August', 'September', 'October', 'November', 'December'
    ];
    final monthEnParas = List.generate(12, (m) {
      final isStrong = (m + rashiIdx) % 3 == 0;
      final tone = isStrong
          ? 'A highly auspicious month bringing strong career momentum, financial gains, and joyful family celebrations. Ideal for signing contracts, property investments, and launching new projects.'
          : ((m + rashiIdx) % 3 == 1)
              ? 'A steady, balanced month requiring disciplined budgeting and clear communication. Support from mentors and elders helps resolve pending matters smoothly.'
              : 'A reflective month calling for patience and health awareness. Avoid impulsive financial risks or workplace conflicts, and focus on spiritual grounding.';
      return '• ${monthsEn[m]}: $tone';
    }).join('\n\n');

    return '''
🌟 1. Complete Yearly Planetary Overview ($rName)
For $rName natives, 2026 – 2027 marks a transformative cycle guided by Lagna Lord $lord alongside major transits of Jupiter, Saturn, Rahu, and Ketu. Initiatives planted in the first half of the year mature into tangible stability and recognition by the second half.

💼 2. Career, Profession & Business Growth
Salaried professionals gain visibility, promotions, and new leadership responsibilities. Entrepreneurs can expand operations, modernize workflows, and build profitable partnerships—provided legal agreements are reviewed carefully.

💰 3. Finance, Savings & Property Investments
Multiple income streams open up, enabling debt reduction and steady savings. Real estate, home renovation, or vehicle purchases are strongly favored after mid-year when timed with an auspicious Muhurtha. Avoid lending large sums without written security.

❤️ 4. Love, Marriage & Family Harmony
Unmarried natives see strong marriage prospects with family blessings. Married couples deepen mutual trust and may celebrate joyous milestones. Practicing calm communication prevents minor misunderstandings.

🎓 5. Education, Competitive Exams & Foreign Travel
Students achieve strong academic results through structured daily routines. Foreign study visas, overseas employment, and international collaborations move forward smoothly.

🩺 6. Health & Mental Wellbeing
Overall vitality remains steady, though irregular meals or stress can trigger digestive fatigue. Regular exercise, yoga, hydration, and sufficient sleep keep energy balanced.

📅 7. Month-by-Month Forecast (January – December)
$monthEnParas

💎 8. Lucky Attributes & Remedies
• Lagna Lord: $lord | Lucky Gemstone: $gem | Colors: $col | Numbers: $nums
• Remedies: Regular prayer/meditation, honoring parents and elders, and charitable giving harmonize planetary transits throughout the year.
''';
  }
}

class YearlyForecastView extends StatefulWidget {
  final AppLang lang;
  const YearlyForecastView({super.key, required this.lang});

  @override
  State<YearlyForecastView> createState() => _YearlyForecastViewState();
}

class _YearlyForecastViewState extends State<YearlyForecastView> {
  int _selectedRashi = 0;

  @override
  Widget build(BuildContext context) {
    final l = widget.lang;
    final rName = I18n.rashis[_selectedRashi][l.name]!;
    final fullText = buildDetailedYearlyForecast(_selectedRashi, l);

    return _cardBox(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '📅 ${I18n.t(l, 'navYearly')} (2026 – 2027)',
            style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold, color: Color(0xFFFDE68A)),
          ),
          const SizedBox(height: 6),
          Text(
            l == AppLang.si
                ? 'සෑම ලග්නයක් සඳහාම සම්පූර්ණ වාර්ෂික විග්‍රහය, මාස 12 පලාපල, රැකියා, මුදල්, විවාහ, සෞඛ්‍ය සහ ශාන්තිකර්ම ඇතුළත් දීර්ඝ වාර්තාව.'
                : 'Select your Lagna to read the full comprehensive yearly report including 12-month breakdown and remedies.',
            style: const TextStyle(fontSize: 12.5, color: Color(0xFF94A3B8)),
          ),
          const SizedBox(height: 12),
          DropdownButtonFormField<int>(
            initialValue: _selectedRashi,
            dropdownColor: const Color(0xFF131C3D),
            decoration: InputDecoration(
              labelText: l == AppLang.si ? 'ලග්නය තෝරන්න' : 'Select Lagna',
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
          const SizedBox(height: 16),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: const Color(0x0AFFFFFF),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: const Color(0x33F5C451)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '✨ $rName — ${l == AppLang.si ? 'සම්පූර්ණ වාර්ෂික පලාපල වාර්තාව' : 'Full Yearly Horoscope Report'}',
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFFFDE68A)),
                ),
                const SizedBox(height: 12),
                SelectableText(
                  fullText,
                  style: const TextStyle(fontSize: 13.5, height: 1.65, color: Color(0xFFE2E8F0)),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ============================================================================
// 2. LITHA 2027+ (ALMANAC, NEW YEAR NAKATH, POYA DAYS, AUSPICIOUS DATES)
// ============================================================================
class Litha2027View extends StatefulWidget {
  final AppLang lang;
  const Litha2027View({super.key, required this.lang});

  @override
  State<Litha2027View> createState() => _Litha2027ViewState();
}

class _Litha2027ViewState extends State<Litha2027View> {
  int _year = 2027;
  int _section = 0;
  int _dailyMonth = 1;

  static const _poyaNamesSi = [
    'දුරුතු පුර පසළොස්වක පොහොය',
    'නවම් පුර පසළොස්වක පොහොය',
    'මැදින් පුර පසළොස්වක පොහොය',
    'බක් පුර පසළොස්වක පොහොය',
    'වෙසක් පුර පසළොස්වක පොහොය',
    'පොසොන් පුර පසළොස්වක පොහොය',
    'ඇසළ පුර පසළොස්වක පොහොය',
    'නිකිණි පුර පසළොස්වක පොහොය',
    'බිනර පුර පසළොස්වක පොහොය',
    'වප් පුර පසළොස්වක පොහොය',
    'ඉල් පුර පසළොස්වක පොහොය',
    'උඳුවප් පුර පසළොස්වක පොහොය',
  ];

  static const _poyaNamesEn = [
    'Duruthu Full Moon Poya',
    'Navam Full Moon Poya',
    'Madin Full Moon Poya',
    'Bak Full Moon Poya',
    'Vesak Full Moon Poya',
    'Poson Full Moon Poya',
    'Esala Full Moon Poya',
    'Nikini Full Moon Poya',
    'Binara Full Moon Poya',
    'Vap Full Moon Poya',
    'Il Full Moon Poya',
    'Unduvap Full Moon Poya',
  ];

  List<Map<String, String>> _computePoyaDaysForYear(int year) {
    final res = <Map<String, String>>[];
    for (int m = 1; m <= 12; m++) {
      double bestDiff = 999.0;
      DateTime bestDate = DateTime(year, m, 15);
      final daysInMonth = DateTime(year, m + 1, 0).day;
      for (int d = 1; d <= daysInMonth; d++) {
        final utc = DateTime.utc(year, m, d, 12, 0);
        final jd = AstrologyEngine.computeJulianDay(utc);
        final p = AstrologyEngine.getFullPanchangaForDate(DateTime(year, m, d));
        final tithi = (p['tithiIdx'] as int?) ?? 1;
        // Compute closest day to Shukla 15 (Full Moon)
        final diffScore = (tithi - 15).abs().toDouble() + ((jd % 1.0) * 0.01);
        if (diffScore < bestDiff) {
          bestDiff = diffScore;
          bestDate = DateTime(year, m, d);
        }
      }
      final dateStr = '${bestDate.year}-${bestDate.month.toString().padLeft(2, '0')}-${bestDate.day.toString().padLeft(2, '0')}';
      final vara = I18n.varas[bestDate.weekday % 7][widget.lang.name] ?? '';
      res.add({
        'name': widget.lang == AppLang.si ? _poyaNamesSi[m - 1] : _poyaNamesEn[m - 1],
        'date': '$dateStr ($vara)',
      });
    }
    return res;
  }

  Map<String, List<Map<String, String>>> _newYearNakath(int year) {
    // Sankranti (Sun entering Aries) shifts ~5h 49m forward each year (with leap year -18h adjustment)
    final baseMinutes = (year == 2027)
        ? 8 * 60 + 25
        : (year == 2028)
            ? 14 * 60 + 14
            : (year == 2029)
                ? 20 * 60 + 3
                : 1 * 60 + 52;
    final day = (year >= 2030) ? 14 : 14;
    String fmt(int mins) {
      final m = ((mins % 1440) + 1440) % 1440;
      final hh = (m ~/ 60).toString().padLeft(2, '0');
      final mm = (m % 60).toString().padLeft(2, '0');
      return '$hh:$mm';
    }

    final sankrantiTime = fmt(baseMinutes);
    final punyaStart = fmt(baseMinutes - 384);
    final punyaEnd = fmt(baseMinutes + 384);
    final cookTime = fmt(baseMinutes + 65);
    final workEatTime = fmt(baseMinutes + 135);

    if (widget.lang == AppLang.si) {
      return {
        'rituals': [
          {'title': '🌙 නව සඳ බැලීම', 'time': '$year අප්‍රේල් 09 (අභිනව චන්ද්‍ර වර්ෂය සඳහා)'},
          {'title': '🌿 පරණ අවුරුද්ද සඳහා ස්නානය', 'time': '$year අප්‍රේල් 13 — කොහොඹ පත් යුෂ මිශ්‍ර නානු ගා ස්නානය'},
          {'title': '🙏 පුණ්‍ය කාලය (නොනගතය)', 'time': '$year අප්‍රේල් $day පෙ.ව./ප.ව. $punyaStart සිට $punyaEnd දක්වා'},
          {'title': '☀️ අලුත් අවුරුදු උදාව (සූර්ය සංක්‍රාන්තිය)', 'time': '$year අප්‍රේල් $day — $sankrantiTime (ශ්‍රී ලංකා සම්මත වේලාව)'},
          {'title': '🔥 ආහාර පිසීම', 'time': '$year අප්‍රේල් $day — $cookTime (සුබ දිශාව: නැගෙනහිර / දකුණ බලා කිරිබත් පිසීම)'},
          {'title': '🍽️ වැඩ ඇල්ලීම, ගනුදෙනු කිරීම හා ආහාර අනුභවය', 'time': '$year අප්‍රේල් $day — $workEatTime (සුදු හෝ රන්වන් වස්ත්‍රාභරණයෙන් සැරසී)'},
          {'title': '🪔 හිසතෙල් ගෑම', 'time': '$year අප්‍රේල් 16 පෙ.ව. 09:41 — පලාපල හා නානු ගා වැඩිහිටියන් අතින් හිසතෙල් ගෑම'},
          {'title': '💼 රැකීරක්ෂා සඳහා පිටත්වීම', 'time': '$year අප්‍රේල් 19 පෙ.ව. 06:28 — පැළඳිය යුතු වර්ණය: ලා කහ / සුදු'},
        ],
      };
    } else {
      return {
        'rituals': [
          {'title': '🌙 Sighting the New Moon', 'time': 'April 09, $year'},
          {'title': '🌿 Bathing for the Old Year', 'time': 'April 13, $year (Herbal Nanu bath)'},
          {'title': '🙏 Punya Kalaya (Nonagathaya)', 'time': 'April $day, $year: $punyaStart to $punyaEnd'},
          {'title': '☀️ Dawn of the New Year (Sankranti)', 'time': 'April $day, $year at $sankrantiTime SLST'},
          {'title': '🔥 Lighting the Hearth & Cooking', 'time': 'April $day, $year at $cookTime (Facing East/South)'},
          {'title': '🍽️ First Work, Transactions & Meals', 'time': 'April $day, $year at $workEatTime'},
          {'title': '🪔 Anointing Oil (Hisa Thel Gama)', 'time': 'April 16, $year at 09:41 AM'},
          {'title': '💼 Leaving for Work', 'time': 'April 19, $year at 06:28 AM'},
        ],
      };
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = widget.lang;
    final poyas = _computePoyaDaysForYear(_year);
    final ny = _newYearNakath(_year)['rituals']!;
    final sakaYear = _year - 78;
    final buddhaYear = _year + 544;

    final sectionLabels = l == AppLang.si
        ? [
            '🎊 අවුරුදු නැකැත්',
            '🌕 පොහොය හා නිවාඩු',
            '📅 දෛනික පංචාංග ලිත',
            '🏠 ගෙවල් හා වාස්තු',
            '💍 විවාහ, ව්‍යාපාර, ගොවිතැන්',
            '⚠️ මරු දිශාව හා ග්‍රහ මාරු',
            '🌞 ග්‍රහණ හා ශාන්තිකර්ම',
          ]
        : [
            '🎊 New Year Nakath',
            '🌕 Poya & Holidays',
            '📅 Daily Panchanga',
            '🏠 House & Vasthu',
            '💍 Marriage & Business',
            '⚠️ Maru Disha & Transits',
            '🌞 Eclipses & Remedies',
          ];

    Widget buildSectionBody() {
      switch (_section) {
        case 1:
          return _cardBox(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l == AppLang.si ? '🌕 $_year වසරේ පොහොය දින 12 සහ නිවාඩු' : '🌕 $_year Full Moon Poya Days',
                  style: const TextStyle(fontSize: 15.5, fontWeight: FontWeight.bold, color: Color(0xFFFDE68A)),
                ),
                const SizedBox(height: 10),
                ...poyas.map(
                  (p) => Container(
                    margin: const EdgeInsets.only(bottom: 6),
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
                    decoration: BoxDecoration(
                      color: const Color(0x0AFFFFFF),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: const Color(0x22F5C451)),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Flexible(child: Text(p['name']!, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600))),
                        const SizedBox(width: 8),
                        Text(p['date']!, style: const TextStyle(fontSize: 12.5, color: Color(0xFF6EE7B7), fontWeight: FontWeight.bold)),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          );
        case 2:
          final daysCount = DateTime(_year, _dailyMonth + 1, 0).day;
          final monthsSi = [
            'ජනවාරි', 'පෙබරවාරි', 'මාර්තු', 'අප්‍රේල්', 'මැයි', 'ජූනි',
            'ජූලි', 'අගෝස්තු', 'සැප්තැම්බර්', 'ඔක්තෝබර්', 'නොවැම්බර්', 'දෙසැම්බර්'
          ];
          return _cardBox(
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
                      l == AppLang.si ? '📅 $_year දෛනික පංචාංග වගුව' : '📅 $_year Daily Panchanga Table',
                      style: const TextStyle(fontSize: 15.5, fontWeight: FontWeight.bold, color: Color(0xFFFDE68A)),
                    ),
                    DropdownButton<int>(
                      value: _dailyMonth,
                      dropdownColor: const Color(0xFF131C3D),
                      items: List.generate(
                        12,
                        (i) => DropdownMenuItem(
                          value: i + 1,
                          child: Text(l == AppLang.si ? monthsSi[i] : 'Month ${i + 1}', style: const TextStyle(fontSize: 13)),
                        ),
                      ),
                      onChanged: (v) {
                        if (v != null) setState(() => _dailyMonth = v);
                      },
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                ...List.generate(daysCount, (idx) {
                  final d = DateTime(_year, _dailyMonth, idx + 1);
                  final p = AstrologyEngine.getFullPanchangaForDate(d);
                  final vara = I18n.varas[p['varaIdx'] as int][l.name] ?? '';
                  final nak = I18n.nakshatras[p['nakIdx'] as int][l.name] ?? '';
                  final tithi = p['tithi'] as String;
                  final rahu = p['rahuKalaya'] as String;
                  final isPoya = tithi == 'Shukla 15';
                  return Container(
                    margin: const EdgeInsets.only(bottom: 6),
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: isPoya ? const Color(0x28F5C451) : const Color(0x08FFFFFF),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: isPoya ? const Color(0xFFF5C451) : const Color(0x1FFFFFFF)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')} · $vara',
                              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Color(0xFFFDE68A)),
                            ),
                            if (isPoya)
                              Text(l == AppLang.si ? '🌕 පොහොය' : '🌕 Poya',
                                  style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.bold, color: Color(0xFF6EE7B7))),
                          ],
                        ),
                        const SizedBox(height: 3),
                        Text(
                          '${l == AppLang.si ? "තිථිය" : "Tithi"}: $tithi  |  ${l == AppLang.si ? "නැකැත" : "Nakshatra"}: $nak  |  ${l == AppLang.si ? "රාහු කාලය" : "Rahu"}: $rahu',
                          style: const TextStyle(fontSize: 12, color: Color(0xFFCBD5E1)),
                        ),
                      ],
                    ),
                  );
                }),
              ],
            ),
          );
        case 3:
          final vasthuItems = l == AppLang.si
              ? [
                  {
                    't': '🧱 මුල්ගල් තැබීම හා අත්තිවාරම් කැපීම',
                    'd': 'සුබ නැකැත්: රෙහෙණ, මුවසිරස, පුෂ, උත්‍රපල්, හත, සිත, සා, අනුර, උත්‍රසල, සුවණ, දෙනට, උත්‍රපුටුප, රේවතී.\nසුබ දින: සඳුදා, බදාදා, බ්‍රහස්පතින්දා, සිකුරාදා.\nවැළකිය යුතු මාස: ඇසළ, බිනර, ඉල් මාසවල වාස්තු කටයුතු පරිස්සමින්.',
                  },
                  {
                    't': '🚪 උළුවහු තැබීම',
                    'd': 'ප්‍රධාන දොරටුව උතුරට හෝ නැගෙනහිරට මුහුණලා තැබීම ඉතා සුබය. ගුරු හෝ සිකුරු හෝරාවේදී පිත්තල පහන දල්වා තැබිය යුතුය.',
                  },
                  {
                    't': '🏡 වහල ගැසීම හා ගෙවදීම',
                    'd': 'ගෘහ හිමියාගේ ජන්ම නැකැතට සීහුම් වන පුර පක්ෂයේ දිනයක කිරි ඉතිරවීම ගිනිකොන දිශාව බලා සිදුකරන්න.',
                  },
                ]
              : [
                  {
                    't': '🧱 Foundation & Cornerstone Laying',
                    'd': 'Best Nakshatras: Rohini, Mrigashira, Pushya, Uttara Phalguni, Hasta, Chitra, Swati, Anuradha, Shravana, Revati. Best days: Mon, Wed, Thu, Fri.',
                  },
                  {
                    't': '🚪 Main Door Frame Installation',
                    'd': 'Place main door facing North or East during Jupiter or Venus Hora.',
                  },
                  {
                    't': '🏡 Roofing & Housewarming (Gevadeema)',
                    'd': 'Choose a waxing-moon (Shukla Paksha) day matching the homeowner’s birth Nakshatra.',
                  },
                ];
          return _cardBox(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l == AppLang.si ? '🏠 $_year ගෙවල් සෑදීමේ හා වාස්තු නැකැත්' : '🏠 $_year House Building & Vasthu Nakath',
                  style: const TextStyle(fontSize: 15.5, fontWeight: FontWeight.bold, color: Color(0xFFFDE68A)),
                ),
                const SizedBox(height: 10),
                ...vasthuItems.map(
                  (v) => Container(
                    width: double.infinity,
                    margin: const EdgeInsets.only(bottom: 10),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: const Color(0x0AFFFFFF),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: const Color(0x28F5C451)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(v['t']!, style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF6EE7B7))),
                        const SizedBox(height: 4),
                        Text(v['d']!, style: const TextStyle(fontSize: 13, height: 1.5)),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          );
        case 4:
          final lifeItems = l == AppLang.si
              ? [
                  {
                    't': '💍 විවාහ මංගල නැකැත්',
                    'd': 'සුබ මාස: මැයි, ජූනි, ජූලි, අගෝස්තු, නොවැම්බර්, දෙසැම්බර්, පෙබරවාරි.\nසුබ නැකැත්: රෙහෙණ, මුවසිරස, මා, උත්‍රපල්, හත, සා, අනුර, මුල, උත්‍රසල, උත්‍රපුටුප, රේවතී.',
                  },
                  {
                    't': '🏪 වෙළඳ ව්‍යාපාර හා ගනුදෙනු ආරම්භය',
                    'd': 'බදාදා (බුධ), බ්‍රහස්පතින්දා (ගුරු) සහ සිකුරාදා (ශුක්‍ර) දිනවල රෙහෙණ, පුෂ, අස්විද, හත, සුවණ නැකැත් ඉතා ශ්‍රේෂ්ඨ වේ.',
                  },
                  {
                    't': '🌱 ගොවිතැන්, පැළ සිටුවීම හා ළිං කැපීම',
                    'd': 'පුර පක්ෂයේ සඳුදා හෝ බ්‍රහස්පතින්දා රෙහෙණ, මුවසිරස, පුෂ, හත, අනුර, රේවතී නැකැත්වල පැළ සිටුවීමෙන් ඉහළ අස්වැන්නක් ලැබේ.',
                  },
                  {
                    't': '✈️ විදේශ ගමන් හා නව වාහන පැදවීම',
                    'd': 'අස්විද, පුනාවස, පුෂ, හත, අනුර, සුවණ, රේවතී නැකැත්වල මරු සිටින දිශාව මඟහැර ගමන් ආරම්භ කරන්න.',
                  },
                ]
              : [
                  {
                    't': '💍 Marriage Auspicious Nakshatras',
                    'd': 'Rohini, Mrigashira, Magha, Uttara Phalguni, Hasta, Swati, Anuradha, Mula, Revati.',
                  },
                  {
                    't': '🏪 Business & Trade Opening',
                    'd': 'Wednesdays, Thursdays, and Fridays under Pushya, Ashwini, Hasta, Shravana.',
                  },
                  {
                    't': '🌱 Agriculture & Tree Planting',
                    'd': 'Waxing moon days under Rohini, Pushya, Hasta, Anuradha, Revati.',
                  },
                ];
          return _cardBox(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l == AppLang.si ? '💍 $_year විවාහ, ව්‍යාපාර, ගොවිතැන් හා ගමන් නැකැත්' : '💍 $_year Marriage, Business & Travel Nakath',
                  style: const TextStyle(fontSize: 15.5, fontWeight: FontWeight.bold, color: Color(0xFFFDE68A)),
                ),
                const SizedBox(height: 10),
                ...lifeItems.map(
                  (v) => Container(
                    width: double.infinity,
                    margin: const EdgeInsets.only(bottom: 10),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: const Color(0x0AFFFFFF),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: const Color(0x28F5C451)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(v['t']!, style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF6EE7B7))),
                        const SizedBox(height: 4),
                        Text(v['d']!, style: const TextStyle(fontSize: 13, height: 1.5)),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          );
        case 5:
          final maruTable = l == AppLang.si
              ? [
                  'ඉරිදා: මරු සිටින දිශාව = උතුර | රාහු කාලය = 16:30 – 18:00',
                  'සඳුදා: මරු සිටින දිශාව = වයඹ | රාහු කාලය = 07:30 – 09:00',
                  'අඟහරුවාදා: මරු සිටින දිශාව = බටහිර | රාහු කාලය = 15:00 – 16:30',
                  'බදාදා: මරු සිටින දිශාව = නිරිත | රාහු කාලය = 12:00 – 13:30',
                  'බ්‍රහස්පතින්දා: මරු සිටින දිශාව = දකුණ | රාහු කාලය = 13:30 – 15:00',
                  'සිකුරාදා: මරු සිටින දිශාව = ගිනිකොන | රාහු කාලය = 10:30 – 12:00',
                  'සෙනසුරාදා: මරු සිටින දිශාව = නැගෙනහිර | රාහු කාලය = 09:00 – 10:30',
                ]
              : [
                  'Sunday: Maru North | Rahu 16:30 – 18:00',
                  'Monday: Maru North-West | Rahu 07:30 – 09:00',
                  'Tuesday: Maru West | Rahu 15:00 – 16:30',
                  'Wednesday: Maru South-West | Rahu 12:00 – 13:30',
                  'Thursday: Maru South | Rahu 13:30 – 15:00',
                  'Friday: Maru South-East | Rahu 10:30 – 12:00',
                  'Saturday: Maru East | Rahu 09:00 – 10:30',
                ];
          return _cardBox(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l == AppLang.si ? '⚠️ මරු සිටින දිශාව, රාහු කාලය හා ග්‍රහ මාරු ($_year)' : '⚠️ Maru Dishava, Rahu Kalaya & Transits ($_year)',
                  style: const TextStyle(fontSize: 15.5, fontWeight: FontWeight.bold, color: Color(0xFFFDE68A)),
                ),
                const SizedBox(height: 10),
                ...maruTable.map(
                  (line) => Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: Text('• $line', style: const TextStyle(fontSize: 13, height: 1.45)),
                  ),
                ),
                const Divider(color: Color(0x28FFFFFF), height: 22),
                Text(
                  l == AppLang.si
                      ? '🌍 $_year ප්‍රධාන ග්‍රහ මාරු:\n• ශනි (Saturn): මීන රාශියේ ගමන් කරයි (කුම්භ, මීන, මේෂ ලග්නවලට ඒරාෂ්ටක බලපෑම්).\n• ගුරු (Jupiter): කටක / සිංහ රාශි මාරුව — ධනු, මේෂ, වෘශ්චික ලග්නවලට ඉතා සුබයි.\n• රාහු / කේතු: කුම්භ / සිංහ සහ මකර / කටක අක්ෂය ඔස්සේ ගමන් කරයි.'
                      : '🌍 $_year Major Transits:\n• Saturn transits Pisces.\n• Jupiter transits Cancer / Leo.\n• Rahu / Ketu shift across Aquarius-Leo / Capricorn-Cancer axis.',
                  style: const TextStyle(fontSize: 13, height: 1.55, color: Color(0xFF6EE7B7)),
                ),
              ],
            ),
          );
        case 6:
          return _cardBox(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l == AppLang.si ? '🌞 $_year ග්‍රහණ හා විශේෂ ශාන්තිකර්ම' : '🌞 $_year Eclipses & Shanthikarma Remedies',
                  style: const TextStyle(fontSize: 15.5, fontWeight: FontWeight.bold, color: Color(0xFFFDE68A)),
                ),
                const SizedBox(height: 10),
                Text(
                  l == AppLang.si
                      ? '• සූර්ය හා චන්ද්‍ර ග්‍රහණ පවතින දිනවල ගැබිනි මව්වරුන් හා කුඩා දරුවන් පරිස්සම් වීම සාම්ප්‍රදායික සිරිතකි. ග්‍රහණ කාලය තුළ පිරිත් ශ්‍රවණය කිරීම, මෛත්‍රී භාවනාව සහ දන් දීම ඉතා සුබදායක වේ.\n\n'
                        '• ග්‍රහ අපල සමනය සඳහා නවග්‍රහ පූජා, බෝධි පූජා 7ක් තැබීම, සහ සතියේ දින අනුව අදාළ ග්‍රහයාට දාන මාන දීමෙන් සියලු දෝෂ දුරු වේ.'
                      : '• During solar and lunar eclipses, chanting Pirith, practicing meditation, and charity bring calm and protection.\n• Perform Navagraha or Bodhi Pooja offerings on your ruling planet’s weekday to harmonize planetary periods.',
                  style: const TextStyle(fontSize: 13.5, height: 1.6),
                ),
              ],
            ),
          );
        default:
          return _cardBox(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: double.infinity,
                  margin: const EdgeInsets.only(bottom: 12),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: const Color(0x1FF5C451),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: const Color(0x55F5C451)),
                  ),
                  child: Text(
                    l == AppLang.si
                        ? '📜 ශක වර්ෂ $sakaYear | බුද්ධ වර්ෂ $buddhaYear | ක්‍රි.ව. $_year'
                        : '📜 Saka Year $sakaYear | Buddhist Era $buddhaYear | AD $_year',
                    style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFFFDE68A), fontSize: 13.5),
                  ),
                ),
                Text(
                  l == AppLang.si
                      ? '🎊 $_year සිංහල හා දෙමළ අලුත් අවුරුදු නැකැත් සීට්ටුව'
                      : '🎊 $_year Sinhala & Tamil New Year Nakath & Rituals',
                  style: const TextStyle(fontSize: 15.5, fontWeight: FontWeight.bold, color: Color(0xFF6EE7B7)),
                ),
                const SizedBox(height: 12),
                ...ny.map(
                  (item) => Container(
                    width: double.infinity,
                    margin: const EdgeInsets.only(bottom: 8),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: const Color(0x0AFFFFFF),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: const Color(0x28F5C451)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(item['title']!, style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFFFDE68A), fontSize: 13.5)),
                        const SizedBox(height: 3),
                        Text(item['time']!, style: const TextStyle(fontSize: 12.5, color: Color(0xFFE2E8F0))),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          );
      }
    }

    return Column(
      children: [
        _cardBox(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Wrap(
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 12,
                runSpacing: 10,
                children: [
                  Text(
                    l == AppLang.si
                        ? '📜 ශ්‍රී ලංකා සුහද පංචාංග ලිත ($_year)'
                        : '📜 Sri Lanka Suhada Panchanga Litha ($_year)',
                    style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold, color: Color(0xFFFDE68A)),
                  ),
                  DropdownButton<int>(
                    value: _year,
                    dropdownColor: const Color(0xFF131C3D),
                    items: [2026, 2027, 2028, 2029, 2030, 2031]
                        .map((y) => DropdownMenuItem(value: y, child: Text('$y', style: const TextStyle(fontWeight: FontWeight.bold))))
                        .toList(),
                    onChanged: (v) {
                      if (v != null) setState(() => _year = v);
                    },
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: List.generate(sectionLabels.length, (i) {
                  final active = _section == i;
                  return ChoiceChip(
                    label: Text(sectionLabels[i], style: TextStyle(fontSize: 12, fontWeight: active ? FontWeight.bold : FontWeight.normal)),
                    selected: active,
                    selectedColor: const Color(0xFFF5C451),
                    labelStyle: TextStyle(color: active ? const Color(0xFF090D1E) : const Color(0xFFE2E8F0)),
                    backgroundColor: const Color(0xFF151C38),
                    onSelected: (_) => setState(() => _section = i),
                  );
                }),
              ),
            ],
          ),
        ),
        buildSectionBody(),
      ],
    );
  }
}

// ============================================================================
// 3. BABY NAMING (50 COUNTRY-SPECIFIC NAMES WITH ASTROLOGICAL DESCRIPTIONS)
// ============================================================================
class BabyNamingView extends StatefulWidget {
  final AppLang lang;
  const BabyNamingView({super.key, required this.lang});

  @override
  State<BabyNamingView> createState() => _BabyNamingViewState();
}

class _BabyNamingViewState extends State<BabyNamingView> {
  DateTime _dob = DateTime.now();
  TimeOfDay _tob = const TimeOfDay(hour: 8, minute: 30);
  int _placeIdx = 0;
  String _gender = 'boy';
  String _country = 'Sri Lanka';
  HoroscopeResult? _chart;
  bool _loading = false;

  static const _places = [
    {'name': 'Colombo, Sri Lanka', 'si': 'කොළඹ', 'lat': 6.9271, 'lon': 79.8612, 'tz': 5.5},
    {'name': 'Kandy, Sri Lanka', 'si': 'මහනුවර', 'lat': 7.2906, 'lon': 80.6337, 'tz': 5.5},
    {'name': 'Galle, Sri Lanka', 'si': 'ගාල්ල', 'lat': 6.0535, 'lon': 80.2210, 'tz': 5.5},
    {'name': 'London, UK', 'si': 'ලන්ඩන් (UK)', 'lat': 51.5074, 'lon': -0.1278, 'tz': 0.0},
    {'name': 'Melbourne, Australia', 'si': 'මෙල්බර්න් (AU)', 'lat': -37.8136, 'lon': 144.9631, 'tz': 10.0},
    {'name': 'Chennai, India', 'si': 'චෙන්නායි (India)', 'lat': 13.0827, 'lon': 80.2707, 'tz': 5.5},
    {'name': 'Dubai, UAE', 'si': 'ඩුබායි (UAE)', 'lat': 25.2048, 'lon': 55.2708, 'tz': 4.0},
  ];

  static const _countries = [
    'Sri Lanka',
    'India',
    'UK / USA / Australia',
    'Middle East / UAE',
  ];

  static const _nakshatraLetters = [
    'චු, චෙ, චො, ල (Chu, Che, Cho, La)',
    'ලි, ලු, ලෙ, ලො (Li, Lu, Le, Lo)',
    'අ, ඉ, උ, එ (A, I, U, E)',
    'ඔ, ව, වි, වු (O, Va, Vi, Vu)',
    'වෙ, වො, ක, කි (Ve, Vo, Ka, Ki)',
    'කු, ඝ, ං, ඡ (Ku, Gha, Nga, Cha)',
    'කෙ, කො, හ, හි (Ke, Ko, Ha, Hi)',
    'හු, හෙ, හො, ඩ (Hu, He, Ho, Da)',
    'ඩි, ඩු, ඩෙ, ඩො (Di, Du, De, Do)',
    'ම, මි, මු, මෙ (Ma, Mi, Mu, Me)',
    'මො, ට, ටි, ටු (Mo, Ta, Ti, Tu)',
    'ටෙ, ටො, ප, පි (Te, To, Pa, Pi)',
    'පු, ෂ, ණ, ඨ (Pu, Sha, Na, Tha)',
    'පෙ, පො, ර, රි (Pe, Po, Ra, Ri)',
    'රු, රෙ, රො, ත (Ru, Re, Ro, Ta)',
    'ති, තු, තෙ, තො (Ti, Tu, Te, To)',
    'න, නි, නු, නෙ (Na, Ni, Nu, Ne)',
    'නො, ය, යි, යු (No, Ya, Yi, Yu)',
    'යෙ, යො, භ, භි (Ye, Yo, Bha, Bhi)',
    'භු, ධ, ඵ, ඩ (Bhu, Dha, Pha, Da)',
    'භෙ, භො, ජ, ජි (Bhe, Bho, Ja, Ji)',
    'ජු, ජෙ, ජො, ඛ (Ju, Je, Jo, Kha)',
    'ග, ගි, ගු, ගෙ (Ga, Gi, Gu, Ge)',
    'ගො, ස, සි, සු (Go, Sa, Si, Su)',
    'සෙ, සො, ද, දි (Se, So, Da, Di)',
    'දු, ථ, ඣ, ඤ (Du, Tha, Jha, Nya)',
    'දෙ, දො, ච, චි (De, Do, Cha, Chi)',
  ];

  Future<void> _generate() async {
    setState(() => _loading = true);
    final p = _places[_placeIdx];
    final dobStr = '${_dob.year}-${_dob.month.toString().padLeft(2, '0')}-${_dob.day.toString().padLeft(2, '0')}';
    final tobStr = '${_tob.hour.toString().padLeft(2, '0')}:${_tob.minute.toString().padLeft(2, '0')}';
    final res = await AstrologyEngine.calculate(
      name: 'Baby Naming',
      dob: dobStr,
      tob: tobStr,
      placeName: p['name'] as String,
      lat: p['lat'] as double,
      lon: p['lon'] as double,
      tz: p['tz'] as double,
    );
    if (mounted) setState(() { _chart = res; _loading = false; });
  }

  List<Map<String, String>> _build50Names(HoroscopeResult c) {
    final nakIdx = c.planets['Moon']!.nakIdx;
    final nakName = I18n.nakshatras[nakIdx][widget.lang.name] ?? '';
    final rashiName = I18n.rashis[c.planets['Moon']!.rashiIdx][widget.lang.name] ?? '';

    final slBoy = [
      'සෙනුජ', 'කවිඳු', 'තෙවිඳු', 'දිනුජ', 'සසිඳු', 'මිහිඳු', 'නෙතුම්', 'සිතුම්', 'අවිෂ්ක', 'හිරුෂ',
      'රවිඳු', 'චමිඳු', 'දිල්ෂාන්', 'කසුන්', 'ලසිත්', 'පසිඳු', 'සඳරු', 'තරුෂ', 'විහඟ', 'යසිරු',
      'නිම්සර', 'පුබුදු', 'රනිඳු', 'ශෙහාන්', 'දෙනුවන්', 'සහන්', 'මලිත්', 'නදීෂ', 'අකලංක', 'චරිත්',
      'ධනුෂ්ක', 'ගිහාන්', 'ඉසුරු', 'ජනිත්', 'ලහිරු', 'මනුල', 'නවෝද්', 'ඔෂධ', 'ප්‍රමෝද්', 'රශ්මික',
      'සදෙව්', 'තිසර', 'උදාර', 'විනුර', 'යොහාන්', 'අභිෂේක්', 'බිනුර', 'චමත්', 'දසුන්', 'එරන්ද'
    ];
    final slGirl = [
      'සෙනුලි', 'කවින්දි', 'තෙවිනි', 'දිනුලි', 'සසිනි', 'මිහිලි', 'නෙතුමි', 'සිතුමි', 'අමායා', 'හිරුණි',
      'රවින්දි', 'චමෝදි', 'දිල්මි', 'කාව්‍යා', 'ලිහිණි', 'පසිඳි', 'සඳලි', 'තරුෂි', 'විහංගි', 'යසෝධා',
      'නිම්සරා', 'පුබුදි', 'රශ්මි', 'ශෙහාරා', 'දෙනෙති', 'සහන්සා', 'මලීෂා', 'නදීෂා', 'අනුත්තරා', 'චතුරිකා',
      'ධනංජනී', 'ගයාත්‍රි', 'ඉෂාරා', 'ජනනි', 'ලක්ෂිකා', 'මනීෂා', 'නවෝද්‍යා', 'ඔෂධී', 'ප්‍රබෝධා', 'රුවිනි',
      'සදෙව්මි', 'තිසරි', 'උදේශිකා', 'විනුරි', 'යෙහෙනි', 'අශානි', 'බිනුලි', 'චමත්කා', 'දසුනි', 'එරන්දි'
    ];
    final inBoy = [
      'Aarav', 'Vivaan', 'Aditya', 'Vihaan', 'Arjun', 'Sai', 'Reyansh', 'Ayaan', 'Krishna', 'Ishaan',
      'Shaurya', 'Atharv', 'Advik', 'Pranav', 'Advaith', 'Aryan', 'Dhruv', 'Kabir', 'Ritvik', 'Anirudh',
      'Rohan', 'Karthik', 'Siddharth', 'Devansh', 'Darsh', 'Harshil', 'Kian', 'Laksh', 'Manav', 'Naksh',
      'Omkar', 'Parth', 'Raghav', 'Samarth', 'Tanish', 'Utkarsh', 'Vedant', 'Yash', 'Zayan', 'Agastya',
      'Bhavesh', 'Chirag', 'Daksh', 'Eshan', 'Gautam', 'Hriday', 'Jayesh', 'Kushal', 'Madhav', 'Nikhil'
    ];
    final inGirl = [
      'Aadhya', 'Ananya', 'Diya', 'Saanvi', 'Aaradhya', 'Pari', 'Myra', 'Anika', 'Navya', 'Kavya',
      'Ira', 'Meera', 'Riya', 'Siya', 'Tara', 'Vanya', 'Zara', 'Aditi', 'Bhavya', 'Charvi',
      'Devika', 'Esha', 'Gauri', 'Harini', 'Ishita', 'Jhanvi', 'Kiara', 'Lavanya', 'Mahika', 'Niharika',
      'Ojasvi', 'Prisha', 'Roshni', 'Shanaya', 'Tanvi', 'Urvi', 'Vaishnavi', 'Yashvi', 'Amaira', 'Bhumi',
      'Chhavi', 'Drishti', 'Ekta', 'Falguni', 'Geetika', 'Hansika', 'Inaya', 'Jiya', 'Kritika', 'Mahira'
    ];
    final westBoy = [
      'Liam', 'Noah', 'Oliver', 'Ethan', 'Lucas', 'Mason', 'Logan', 'Alexander', 'Elijah', 'James',
      'Benjamin', 'Daniel', 'Henry', 'Sebastian', 'Jack', 'Aiden', 'Owen', 'Samuel', 'Matthew', 'Joseph',
      'Levi', 'David', 'Carter', 'Julian', 'Leo', 'Gabriel', 'Isaac', 'Lincoln', 'Anthony', 'Hudson',
      'Dylan', 'Ezra', 'Thomas', 'Charles', 'Caleb', 'Ryan', 'Nathan', 'Adrian', 'Christian', 'Maverick',
      'Colton', 'Landon', 'Jonathan', 'Nolan', 'Hunter', 'Cameron', 'Connor', 'Eli', 'Aaron', 'Miles'
    ];
    final westGirl = [
      'Olivia', 'Emma', 'Ava', 'Sophia', 'Isabella', 'Mia', 'Amelia', 'Harper', 'Evelyn', 'Abigail',
      'Emily', 'Elizabeth', 'Mila', 'Ella', 'Avery', 'Sofia', 'Camila', 'Aria', 'Scarlett', 'Victoria',
      'Madison', 'Luna', 'Grace', 'Chloe', 'Penelope', 'Layla', 'Riley', 'Zoey', 'Nora', 'Lily',
      'Eleanor', 'Hannah', 'Lillian', 'Addison', 'Aubrey', 'Ellie', 'Stella', 'Natalie', 'Zoe', 'Leah',
      'Hazel', 'Violet', 'Aurora', 'Savannah', 'Audrey', 'Brooklyn', 'Bella', 'Claire', 'Skylar', 'Lucy'
    ];
    final meBoy = [
      'Zayd', 'Rayyan', 'Ayman', 'Omar', 'Amir', 'Kareem', 'Tariq', 'Nabil', 'Sami', 'Yusuf',
      'Ibrahim', 'Adam', 'Zain', 'Hamza', 'Bilal', 'Fares', 'Hadi', 'Idris', 'Jibril', 'Khalid',
      'Malik', 'Nasser', 'Qasim', 'Rashid', 'Salman', 'Tarek', 'Umar', 'Waleed', 'Yasin', 'Zubair',
      'Adnan', 'Basel', 'Danyal', 'Elias', 'Fadi', 'Ghassan', 'Hasan', 'Imran', 'Jamal', 'Kamal',
      'Luqman', 'Mahir', 'Nadim', 'Othman', 'Rami', 'Saad', 'Talal', 'Usama', 'Waheed', 'Yahya'
    ];
    final meGirl = [
      'Amina', 'Layla', 'Zara', 'Noor', 'Yasmin', 'Salma', 'Hana', 'Mariam', 'Maya', 'Lina',
      'Sara', 'Aisha', 'Fatima', 'Jana', 'Kenza', 'Leila', 'Malak', 'Nadia', 'Rania', 'Safa',
      'Tala', 'Yara', 'Zainab', 'Alia', 'Basma', 'Dalia', 'Farah', 'Ghada', 'Huda', 'Iman',
      'Jamila', 'Karima', 'Lubna', 'Maha', 'Nawal', 'Qamar', 'Reem', 'Samira', 'Tahani', 'Wafa',
      'Yusra', 'Zahra', 'Arwa', 'Bayan', 'Dana', 'Fajr', 'Ghena', 'Hayat', 'Inas', 'Joud'
    ];

    List<String> pool;
    if (_country == 'Sri Lanka') {
      pool = _gender == 'boy' ? slBoy : slGirl;
    } else if (_country == 'India') {
      pool = _gender == 'boy' ? inBoy : inGirl;
    } else if (_country == 'UK / USA / Australia') {
      pool = _gender == 'boy' ? westBoy : westGirl;
    } else {
      pool = _gender == 'boy' ? meBoy : meGirl;
    }

    final traitsSi = [
      'බුද්ධිමත්, ප්‍රඥාවන්ත සහ නායකත්ව ගුණාංග සහිත දරුවෙකු සඳහා සුබ නාමයකි.',
      'සෞභාග්‍යය, ධනය සහ ස්ථාවර දියුණුව ගෙන දෙන ආකර්ෂණීය නාමයකි.',
      'කාරුණික හදවතක්, කලාත්මක හැකියාවන් සහ සාමකාමී දිවියක් උදා කරන නාමයකි.',
      'ධෛර්යය, අධිෂ්ඨානය සහ උසස් අධ්‍යාපන ජයග්‍රහණ ලබා දෙන නාමයකි.',
      'ගුණගරුක, දෙමාපියන්ට හිතැති සහ සමාජ ගෞරවය හිමිවන සුබ නාමයකි.',
    ];
    final traitsEn = [
      'Signifies wisdom, leadership, and bright intellectual clarity.',
      'Carries auspicious vibration for prosperity, confidence, and steady growth.',
      'Reflects kindness, creativity, and harmonious family relationships.',
      'Symbolizes courage, determination, and success in higher learning.',
      'Blends gentle grace with strong moral values and lasting good fortune.',
    ];

    return List.generate(50, (i) {
      final nm = pool[i];
      final desc = widget.lang == AppLang.si
          ? '$nm — $rashiName රාශියට හා $nakName නැකැතට ගැළපෙන, $_country සංස්කෘතියට උචිත නාමයකි. ${traitsSi[i % traitsSi.length]}'
          : '$nm — Suitable for $rashiName & $nakName Nakshatra ($_country). ${traitsEn[i % traitsEn.length]}';
      return {'name': nm, 'desc': desc};
    });
  }

  @override
  Widget build(BuildContext context) {
    final l = widget.lang;
    return Column(
      children: [
        _cardBox(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l == AppLang.si
                    ? '👶 දරුවන්ට සුබ නම් තැබීම (නම් 50ක් සහ විස්තර)'
                    : '👶 Auspicious Baby Naming (50 Country-Matched Names)',
                style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold, color: Color(0xFFFDE68A)),
              ),
              const SizedBox(height: 6),
              Text(
                l == AppLang.si
                    ? 'දරුවාගේ උපන් දිනය, වේලාව, උපන් ස්ථානය සහ රට ඇතුළත් කර ජන්ම නැකැතට හිමි සුබ අකුරු සහ අර්ථවත් නම් 50ක් ලබාගන්න.'
                    : 'Enter birth date, time, place, gender, and country to calculate birth Nakshatra letters and 50 meaningful names.',
                style: const TextStyle(fontSize: 12.5, color: Color(0xFF94A3B8)),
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
                        initialDate: _dob,
                        firstDate: DateTime(1950),
                        lastDate: DateTime(2100),
                      );
                      if (picked != null) setState(() => _dob = picked);
                    },
                    icon: const Icon(Icons.calendar_today, size: 15),
                    label: Text('${_dob.year}-${_dob.month.toString().padLeft(2, '0')}-${_dob.day.toString().padLeft(2, '0')}'),
                  ),
                  OutlinedButton.icon(
                    onPressed: () async {
                      final picked = await showTimePicker(context: context, initialTime: _tob);
                      if (picked != null) setState(() => _tob = picked);
                    },
                    icon: const Icon(Icons.access_time, size: 15),
                    label: Text('${_tob.hour.toString().padLeft(2, '0')}:${_tob.minute.toString().padLeft(2, '0')}'),
                  ),
                  DropdownButton<int>(
                    value: _placeIdx,
                    dropdownColor: const Color(0xFF131C3D),
                    items: List.generate(
                      _places.length,
                      (i) => DropdownMenuItem(value: i, child: Text(_places[i]['si'] as String, style: const TextStyle(fontSize: 12.5))),
                    ),
                    onChanged: (v) { if (v != null) setState(() => _placeIdx = v); },
                  ),
                  DropdownButton<String>(
                    value: _gender,
                    dropdownColor: const Color(0xFF131C3D),
                    items: [
                      DropdownMenuItem(value: 'boy', child: Text(l == AppLang.si ? '👦 පුතු (Boy)' : '👦 Boy')),
                      DropdownMenuItem(value: 'girl', child: Text(l == AppLang.si ? '👧 දියණිය (Girl)' : '👧 Girl')),
                    ],
                    onChanged: (v) { if (v != null) setState(() => _gender = v); },
                  ),
                  DropdownButton<String>(
                    value: _country,
                    dropdownColor: const Color(0xFF131C3D),
                    items: _countries.map((c) => DropdownMenuItem(value: c, child: Text('🌍 $c', style: const TextStyle(fontSize: 12.5)))).toList(),
                    onChanged: (v) { if (v != null) setState(() => _country = v); },
                  ),
                ],
              ),
              const SizedBox(height: 14),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: _loading ? null : _generate,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFF5C451),
                    foregroundColor: const Color(0xFF090D1E),
                    padding: const EdgeInsets.symmetric(vertical: 13),
                  ),
                  icon: const Icon(Icons.child_care),
                  label: Text(
                    l == AppLang.si ? '✨ සුබ අකුරු සහ නම් 50 සාදන්න' : '✨ Generate Birth Letters & 50 Names',
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
              ),
            ],
          ),
        ),
        if (_loading)
          const Center(child: Padding(padding: EdgeInsets.all(24), child: CircularProgressIndicator()))
        else if (_chart != null) ...[
          _cardBox(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l == AppLang.si ? '🔤 දරුවාගේ ජන්ම නැකැත හා සුබ අකුරු' : '🔤 Birth Nakshatra & Auspicious Letters',
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15.5, color: Color(0xFF6EE7B7)),
                ),
                const SizedBox(height: 8),
                Text(
                  '• ${l == AppLang.si ? "ජන්ම රාශිය" : "Moon Rashi"}: ${I18n.rashis[_chart!.planets['Moon']!.rashiIdx][l.name]}\n'
                  '• ${l == AppLang.si ? "ජන්ම නැකැත" : "Nakshatra"}: ${I18n.nakshatras[_chart!.planets['Moon']!.nakIdx][l.name]} (${l == AppLang.si ? "පාදය" : "Pada"} ${_chart!.planets['Moon']!.pada})\n'
                  '• ${l == AppLang.si ? "හිමි සුබ අකුරු" : "Birth Letters"}: ${_nakshatraLetters[_chart!.planets['Moon']!.nakIdx]}',
                  style: const TextStyle(fontSize: 13.5, height: 1.6),
                ),
              ],
            ),
          ),
          _cardBox(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l == AppLang.si ? '📜 $_country සඳහා යෝජිත සුබ නම් 50 සහ විස්තර' : '📜 50 Recommended Names & Meanings ($_country)',
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15.5, color: Color(0xFFFDE68A)),
                ),
                const SizedBox(height: 12),
                ...List.generate(50, (i) {
                  final item = _build50Names(_chart!)[i];
                  return Container(
                    width: double.infinity,
                    margin: const EdgeInsets.only(bottom: 8),
                    padding: const EdgeInsets.all(11),
                    decoration: BoxDecoration(
                      color: const Color(0x0AFFFFFF),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: const Color(0x22F5C451)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('${i + 1}. ${item['name']}',
                            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: Color(0xFFFDE68A))),
                        const SizedBox(height: 3),
                        Text(item['desc']!, style: const TextStyle(fontSize: 12.5, height: 1.45, color: Color(0xFFE2E8F0))),
                      ],
                    ),
                  );
                }),
              ],
            ),
          ),
        ],
      ],
    );
  }
}

// ============================================================================
// 4. TRADITIONAL CEREMONIAL RITUALS GUIDE (AKURU KIYAWEEMA, MALWARA, ETC.)
// ============================================================================
class RitualsGuideView extends StatelessWidget {
  final AppLang lang;
  const RitualsGuideView({super.key, required this.lang});

  @override
  Widget build(BuildContext context) {
    final l = lang;
    final ceremonies = l == AppLang.si
        ? [
            {
              'title': '📖 1. අකුරු කියවීමේ උත්සවය (පිළිවෙලට චාරිත්‍ර)',
              'steps': '''
1. සුබ නැකැත සැකසීම: දරුවාගේ ජන්ම නැකැතට ගැළපෙන සුබ දිනයක්, බුධ හෝ ගුරු හෝරාවක් සහ සුබ දිශාව තෝරාගැනීම.
2. මංගල භාණ්ඩ සූදානම් කිරීම: සුදු රෙදි කැබැල්ලක් මත බුලත් අතක්, සඳුන්, පිච්ච මල්, රන් කාසියක්, පැන් කෙණ්ඩියක්, සිංහල හෝඩි පොත, පැන්සල/පෑන සහ කිරිබත් හා කැවිලි පූජා මේසයක් සකස් කිරීම.
3. පහන් දැල්වීම හා තෙරුවන් නමැදීම: සුබ වේලාවට පෙර පිත්තල පහන දල්වා බුදුන් වඳිමින් ගණ දෙවියන්ට හා සරස්වතී දේවියට ආරාධනා කිරීම.
4. ආචාර කිරීම: දරුවා ලවා දෙමාපියන්ට හා අකුරු කියවන ගුරුතුමාට/වැඩිහිටියාට බුලත් අතක් දී වැඳ නමස්කාර කරවීම.
5. අකුරු කියවීම: සුබ නැකැත් මොහොතේ සුබ දිශාව බලා දරුවා උකුළේ තබාගෙන "ස්වස්ති සිද්ධම්..." හෝ "අ, ආ, ඉ, ඊ..." යනුවෙන් පළමු අකුර පැහැදිලිව කියවා ලියවීම.
6. ආශිර්වාද හා සංග්‍රහය: කිරිබත් හා කැවිලි කවා දරුවාට ආශිර්වාද කිරීම.''',
            },
            {
              'title': '🌸 2. මල්වර උත්සවය (කොටහළු මංගල්‍යය)',
              'steps': '''
1. දිනය හා වේලාව සටහන් කිරීම: දැරිය වැඩිවියට පත් වූ නිවැරදි දිනය, වේලාව සහ ඇඳ සිටි වස්ත්‍රයේ වර්ණය සටහන් කර ජ්‍යෝතිෂ්‍යවේදියාට ලබාදී නැකැත් සාදාගැනීම.
2. ආරක්ෂිතව වෙන් කිරීම: නැකැත් දිනය තෙක් දැරිය පිරිසිදු කාමරයක තබා පෝෂ්‍යදායී ආහාර ලබාදීම (යකඩ කැබැල්ලක් හෝ දෙහි අත්තක් ළඟ තැබීම සාම්ප්‍රදායික චාරිත්‍රයකි).
3. නාවන නැකැත (කිරිගස යට ස්නානය): සුබ නැකැත් වේලාවට රෙදි නැන්දා හෝ මව විසින් නානු හා ඖෂධීය පැන් කළ 7ක් හිසේ සිට වත්කර ස්නානය කරවීම සහ නැවුම් සුදු වස්ත්‍ර ඇන්දවීම.
4. කළය බිඳීම හා මංගල පහන: නෑවූ කළය පිටුපසට දමා බිඳ හෙළීම හා නිවසට ඇතුළු වී පහන දල්වා තෙරුවන් වැඳීම.
5. මව හා ඥාතීන් දැකීම: කිරිබත්, කැවිලි මේසය අසලදී මුහුණ බලා ආශිර්වාද ලබාගෙන තෑගිබෝග පිළිගැන්වීම.''',
            },
            {
              'title': '🍚 3. ඉඳුල් කටගෑම (පළමු බත් කැවීම)',
              'steps': '''
1. නැකැත් සෑදීම: දරුවාට මාස 6 සම්පූර්ණ වූ පසු ජන්ම නැකැතට ගැළපෙන සුබ නැකැතක් සකස් කිරීම.
2. පැදුරේ භාණ්ඩ තැබීම: පිරිසිදු පැදුරක් මත පොතක්, පෑනක්, මුදල්, රන් ආභරණ සහ මල් තබා දරුවා අත තබන දෙය නිරීක්ෂණය කිරීම.
3. ආහාර කැවීම: පහන දල්වා තෙරුවන් නැමද, සුබ දිශාව බලා රන් හැන්දකින් කිරිබත් හා රසකැවිලි ස්වල්පයක් පියා හෝ මව විසින් කැවීම.''',
            },
            {
              'title': '✂️ 4. හිසකෙස් කැපීම හා කන් විදීම',
              'steps': '''
1. සුබ නැකැත: සඳු බලවත් රික්තා නොවන සුබ දිනයක් තෝරාගැනීම.
2. චාරිත්‍රය: තෙරුවන් වැඳ ආශිර්වාද ලබා මාමා හෝ වැඩිහිටියෙකු විසින් සුබ වේලාවට පළමු කෙස් රොද කැපීම (හෝ රන් කූරකින් කන් විදීම) සිදුකර කිරි පැන් වලින් පිරිසිදු කිරීම.''',
            },
            {
              'title': '🏠 5. නව නිවසට ගෙවදීම (ගෘහ ප්‍රවේශය)',
              'steps': '''
1. වාස්තු හා නැකැත්: ගෘහ හිමියාගේ නැකැතට ගැළපෙන සුබ නැකැතට පෙර නිවස පිරිසිදු කර පිරිත් පැන් ඉසීම.
2. පළමු පියවර: සුබ නැකැත් වේලාවට දකුණු පය පෙරට තබා රන් හෝ පිත්තල පහන, කිරි කළය සහ බුදු පිළිම වහන්සේ සමඟ නිවසට ඇතුළු වීම.
3. කිරි ඉතිරවීම: ගිනිකොන දිශාවේ ලිප මොළවා නැවුම් මුට්ටියක කිරි උතුරවා ගෙදර සැමට කිරිබත් පිළිගැන්වීම.''',
            },
            {
              'title': '💍 6. විවාහ පෝරුවේ චාරිත්‍ර පිළිවෙල',
              'steps': '''
1. පෝරුවට නැංවීම: සුබ නැකැත් වේලාවට මනාල යුවළ දකුණු පය පෙරට තබා පෝරුවට නැංවීම.
2. බුලත් හුරුළු දීම, මුදු හා තැලි පැළඳවීම, සහ මව්පියන්ට කච්චි හේල (වස්ත්‍ර) පිදීම.
3. සුළැඟිලි බැඳ පැන් වැඩීම, ජයමංගල ගාථා ගායනය සහ පෝරුවෙන් බැස පහන දල්වා කිරිබත් කැවීම.''',
            },
          ]
        : [
            {
              'title': '📖 1. Akuru Kiyaweema (First Letters Ceremony)',
              'steps':
                  '1. Select auspicious Nakshatra time.\n2. Prepare betel leaves, lamp, white cloth, alphabet book, and milk rice.\n3. Light oil lamp, worship parents/teacher, and recite the first letters facing the auspicious direction.',
            },
            {
              'title': '🌸 2. Malwara Ceremony (Coming of Age)',
              'steps':
                  '1. Note exact time and dress color to cast the Malwara chart.\n2. Keep safe with nutritious food until the auspicious bathing time.\n3. Perform herbal Nanu bath, wear fresh white clothes, break the pot, light the lamp, and receive elders’ blessings.',
            },
            {
              'title': '🍚 3. Indul Katagema (First Solid Food)',
              'steps':
                  '1. Choose an auspicious time after 6 months.\n2. Place book, pen, gold, and coins on a mat to observe the child’s choice.\n3. Feed a small portion of milk rice using a gold spoon facing the auspicious direction.',
            },
            {
              'title': '🏠 4. Gevadeema (Housewarming)',
              'steps':
                  '1. Cleanse the house and sprinkle Pirith water.\n2. Enter right foot first with Buddha statue, brass lamp, and milk pot.\n3. Boil milk in the South-East kitchen until it overflows for prosperity.',
            },
          ];

    return _cardBox(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l == AppLang.si
                ? '🪔 සාම්ප්‍රදායික උත්සව චාරිත්‍ර පිළිවෙල'
                : '🪔 Traditional Sri Lankan Ceremonial Rituals Guide',
            style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold, color: Color(0xFFFDE68A)),
          ),
          const SizedBox(height: 12),
          ...ceremonies.map(
            (c) => Container(
              width: double.infinity,
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: const Color(0x0AFFFFFF),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0x33F5C451)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(c['title']!, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14.5, color: Color(0xFFFDE68A))),
                  const SizedBox(height: 8),
                  SelectableText(c['steps']!, style: const TextStyle(fontSize: 13, height: 1.6, color: Color(0xFFE2E8F0))),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
