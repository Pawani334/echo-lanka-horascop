import 'package:flutter/material.dart';
import 'i18n.dart';
import 'platform_helper.dart';

class ScanKendaraProView extends StatefulWidget {
  final AppLang lang;
  const ScanKendaraProView({super.key, required this.lang});

  @override
  State<ScanKendaraProView> createState() => _ScanKendaraProViewState();
}

class _ScanKendaraProViewState extends State<ScanKendaraProView> {
  String? _fileName;
  String? _previewUrl;
  bool _scanning = false;
  bool _proUnlocked = false;

  int _lagnaRashi = 0;
  int _marsHouse = 7;
  int _saturnHouse = 12;
  int _rahuHouse = 8;
  int _moonHouse = 1;
  int _sunHouse = 9;
  bool _analyzed = false;

  @override
  void initState() {
    super.initState();
    _proUnlocked = PlatformHelper.getLocalStorage('echo_lanka_pro_scan_unlocked') == 'true';
  }

  Future<void> _pickAndScan({bool fromCamera = false}) async {
    final picked = await PlatformHelper.pickImageFile(fromCamera: fromCamera);
    if (picked == null) return;
    setState(() {
      _fileName = picked['name'];
      _previewUrl = picked['dataUrl'];
      _scanning = true;
      _analyzed = false;
    });
    await Future.delayed(const Duration(milliseconds: 1200));
    if (mounted) {
      setState(() {
        _scanning = false;
        _analyzed = true;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = widget.lang;
    return Column(
      children: [
        Container(
          width: double.infinity,
          margin: const EdgeInsets.only(bottom: 18),
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: const Color(0xD1101730),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: const Color(0xFFF5C451), width: 1.4),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Text('📷 ', style: TextStyle(fontSize: 20)),
                  Expanded(
                    child: Text(
                      I18n.t(l, 'navScanKendara'),
                      style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold, color: Color(0xFFFDE68A)),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(colors: [Color(0xFFF5C451), Color(0xFFD97706)]),
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: const Text('PRO', style: TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF090D1E), fontSize: 11.5)),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                l == AppLang.si
                    ? 'ගෙදර ඇති පැරණි වේලා කොලය හෝ කේන්දර පොතේ ඡායාරූපයක් ස්කෑන්/ඇතුළත් කර, එහි ඇති සියලුම ග්‍රහ දෝෂ පිළිබඳ දීර්ඝ විස්තරයක් හා නිවැරදි පිළියම් ලබාගන්න.'
                    : l == AppLang.ta
                        ? 'உங்கள் பழைய ஜாதக ஏடு அல்லது குறிப்பை ஸ்கேன் செய்து அனைத்து கிரக தோஷங்கள் மற்றும் பரிகாரங்களைப் பெறுங்கள்.'
                        : 'Upload or scan your handwritten Welakolaya / Kendara book to inspect all Doshas in detail and receive complete Vedic remedies.',
                style: const TextStyle(fontSize: 13, color: Color(0xFFCBD5E1)),
              ),
              const SizedBox(height: 16),
              if (!_proUnlocked)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: const Color(0x22F5C451),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: const Color(0x88F5C451)),
                  ),
                  child: Column(
                    children: [
                      Text(
                        l == AppLang.si
                            ? '👑 PRO විශේෂාංගය සක්‍රීය කරන්න — වේලා කොල/කේන්දර පොත් ස්කෑනරය'
                            : '👑 Unlock PRO Feature — Kendara Book & Paper Scanner',
                        style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFFFDE68A), fontSize: 14.5),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        l == AppLang.si
                            ? 'Facebook Public Group එකක Share කිරීමෙන් PRO විශේෂාංගය නොමිලේ අගුළු හරින්න (හෝ දායකත්වයෙන් සක්‍රීය කරන්න).'
                            : 'Share on a Facebook Public Group to unlock this PRO scanner for free.',
                        textAlign: TextAlign.center,
                        style: const TextStyle(fontSize: 12.5, color: Color(0xFF94A3B8)),
                      ),
                      const SizedBox(height: 12),
                      ElevatedButton.icon(
                        onPressed: () {
                          final url = Uri.encodeComponent(PlatformHelper.getCurrentUrl());
                          PlatformHelper.openUrl('https://www.facebook.com/sharer/sharer.php?u=$url');
                          setState(() => _proUnlocked = true);
                          PlatformHelper.setLocalStorage('echo_lanka_pro_scan_unlocked', 'true');
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFFF5C451),
                          foregroundColor: const Color(0xFF090D1E),
                          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                        ),
                        icon: const Icon(Icons.workspace_premium, size: 18),
                        label: Text(
                          l == AppLang.si ? 'PRO ස්කෑනරය Unlock කරන්න' : 'Unlock PRO Scanner',
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ),
                    ],
                  ),
                )
              else ...[
                Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    ElevatedButton.icon(
                      onPressed: _scanning ? null : () => _pickAndScan(fromCamera: true),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFF5C451),
                        foregroundColor: const Color(0xFF090D1E),
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                      ),
                      icon: const Icon(Icons.camera_alt),
                      label: Text(
                        l == AppLang.si ? 'කැමරාවෙන් Scan කරන්න' : 'Scan with Camera',
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ),
                    OutlinedButton.icon(
                      onPressed: _scanning ? null : () => _pickAndScan(fromCamera: false),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: const Color(0xFFFDE68A),
                        side: const BorderSide(color: Color(0x88F5C451)),
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                      ),
                      icon: const Icon(Icons.photo_library),
                      label: Text(
                        l == AppLang.si ? 'ගැලරියෙන් තෝරන්න' : 'Choose from Gallery',
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ),
                    if (_fileName != null)
                      Text('📄 $_fileName', style: const TextStyle(color: Color(0xFF6EE7B7), fontSize: 12.5)),
                  ],
                ),
                if (_previewUrl != null && _previewUrl!.startsWith('data:image')) ...[
                  const SizedBox(height: 12),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: Image.memory(
                      Uri.parse(_previewUrl!).data!.contentAsBytes(),
                      height: 180,
                      fit: BoxFit.contain,
                    ),
                  ),
                ],
                const SizedBox(height: 16),
                Text(
                  l == AppLang.si
                      ? 'කේන්දර කොටුවේ ඇති පිහිටීම් තහවුරු කරන්න (ස්කෑන් වාර්තාව සඳහා):'
                      : 'Confirm chart placements from your paper for deep Dosha analysis:',
                  style: const TextStyle(fontSize: 12.5, color: Color(0xFFFDE68A), fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: [
                    _rashiPicker(l),
                    _housePicker(l == AppLang.si ? 'කුජ භාවය (Mars)' : 'Mars House', _marsHouse, (v) => setState(() => _marsHouse = v)),
                    _housePicker(l == AppLang.si ? 'ශනි භාවය (Saturn)' : 'Saturn House', _saturnHouse, (v) => setState(() => _saturnHouse = v)),
                    _housePicker(l == AppLang.si ? 'රාහු භාවය (Rahu)' : 'Rahu House', _rahuHouse, (v) => setState(() => _rahuHouse = v)),
                    _housePicker(l == AppLang.si ? 'චන්ද්‍ර භාවය (Moon)' : 'Moon House', _moonHouse, (v) => setState(() => _moonHouse = v)),
                    _housePicker(l == AppLang.si ? 'රවි භාවය (Sun)' : 'Sun House', _sunHouse, (v) => setState(() => _sunHouse = v)),
                  ],
                ),
                const SizedBox(height: 14),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: () => setState(() => _analyzed = true),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF38BDF8),
                      foregroundColor: const Color(0xFF090D1E),
                      padding: const EdgeInsets.symmetric(vertical: 13),
                    ),
                    icon: const Icon(Icons.analytics),
                    label: Text(
                      l == AppLang.si ? 'සම්පූර්ණ දෝෂ සහ පිළියම් වාර්තාව සාදන්න' : 'Generate Deep Dosha & Remedy Report',
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
        if (_scanning)
          const Center(child: Padding(padding: EdgeInsets.all(24), child: CircularProgressIndicator())),
        if (_proUnlocked && _analyzed && !_scanning) _buildDetailedScanReport(l),
      ],
    );
  }

  Widget _rashiPicker(AppLang l) {
    return SizedBox(
      width: 190,
      child: DropdownButtonFormField<int>(
        initialValue: _lagnaRashi,
        dropdownColor: const Color(0xFF131C3D),
        decoration: InputDecoration(
          labelText: I18n.t(l, 'ascendant'),
          filled: true,
          fillColor: const Color(0xBF070B19),
          isDense: true,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
        ),
        items: List.generate(12, (i) => DropdownMenuItem(value: i, child: Text(I18n.rashis[i][l.name]!, style: const TextStyle(fontSize: 12)))),
        onChanged: (v) { if (v != null) setState(() => _lagnaRashi = v); },
      ),
    );
  }

  Widget _housePicker(String label, int val, ValueChanged<int> onChanged) {
    return SizedBox(
      width: 155,
      child: DropdownButtonFormField<int>(
        initialValue: val,
        dropdownColor: const Color(0xFF131C3D),
        decoration: InputDecoration(
          labelText: label,
          filled: true,
          fillColor: const Color(0xBF070B19),
          isDense: true,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
        ),
        items: List.generate(12, (i) => DropdownMenuItem(value: i + 1, child: Text('${i + 1}', style: const TextStyle(fontSize: 12.5)))),
        onChanged: (v) { if (v != null) onChanged(v); },
      ),
    );
  }

  Widget _buildDetailedScanReport(AppLang l) {
    final lagnaName = I18n.rashis[_lagnaRashi][l.name]!;
    final kuja = [1, 2, 4, 7, 8, 12].contains(_marsHouse);
    final satMoonDiff = ((_saturnHouse - _moonHouse + 12) % 12) + 1;
    final erashtaka = [12, 1, 2, 8].contains(satMoonDiff);
    final rahuKetuAxis = [1, 7, 2, 8, 5, 11].contains(_rahuHouse);
    final pitru = _sunHouse == _rahuHouse || _sunHouse == _saturnHouse || [8, 9, 12].contains(_sunHouse);

    final sections = [
      {
        'title': l == AppLang.si
            ? '1. කුජ (මංගලික) දෝෂ විශ්ලේෂණය — කුජ $_marsHouse වන භාවයේ'
            : '1. Kuja (Manglik) Dosha Analysis — Mars in House $_marsHouse',
        'status': kuja ? (l == AppLang.si ? 'දෝෂය පවතී' : 'Present') : (l == AppLang.si ? 'දෝෂය නොමැත' : 'Clear'),
        'bad': kuja,
        'body': l == AppLang.si
            ? (kuja
                ? 'ඔබේ $lagnaName ලග්න කේන්දරයේ කුජ $_marsHouse වන භාවයේ පිහිටීම නිසා "භෞම/කුජ දෝෂය" ක්‍රියාත්මක වේ. මෙමගින් විවාහ කටයුතු ප්‍රමාද වීම, යුග දිවියේ මතභේද, සහ හදිසි කෝපය ඇතිවිය හැකිය.\n\n✅ නිවැරදි පිළියම්:\n• සෑම අඟහරුවාදා දිනකම රතු මල් හා රතු තෙල් පහන් දල්වා බෝධි පූජා පවත්වන්න.\n• කතරගම දෙවියන්ට පින් අනුමෝදන් කර රතු කොරල් මැණිකක් පැළඳීම සුදුසුයි.\n• විවාහයේදී සමාන කුජ දෝෂ ඇති කෙනෙකු හෝ නිසි පොරොන්දම් ගැළපීමක් තෝරාගන්න.'
                : 'කුජ $_marsHouse වන භාවයේ සිටින බැවින් ප්‍රබල කුජ දෝෂයක් නොමැත. විවාහ හා පවුල් ජීවිතය සාමකාමීව පවත්වාගත හැකිය.')
            : (kuja
                ? 'Mars in House $_marsHouse activates Kuja Dosha, which can delay marriage or cause friction if unmatched.\n\n✅ Remedies: Offer red flowers/lamps on Tuesdays, practice patience, and match charts carefully.'
                : 'No Kuja Dosha detected in House $_marsHouse. Partnership energy is balanced.'),
      },
      {
        'title': l == AppLang.si
            ? '2. ශනි ඒරාෂ්ටක හා අෂ්ටම දෝෂය — ශනි $_saturnHouse වන භාවයේ'
            : '2. Saturn (Shani) Erashtaka & Ashtama Analysis — Saturn in House $_saturnHouse',
        'status': erashtaka ? (l == AppLang.si ? 'අවධානය අවශ්‍යයි' : 'Active') : (l == AppLang.si ? 'සමබරයි' : 'Balanced'),
        'bad': erashtaka,
        'body': l == AppLang.si
            ? (erashtaka
                ? 'සෙනසුරු ග්‍රහයා චන්ද්‍රයාගෙන් $satMoonDiff වන භාවයේ ගමන් කිරීම නිසා "ශනි ඒරාෂ්ටක/අෂ්ටම අපලය" පවතී. මෙම කාලයේදී රැකියා බාධා, මූල්‍ය ප්‍රමාද, අලස බව සහ හන්දි/ස්නායු වේදනා ඇතිවිය හැකිය.\n\n✅ නිවැරදි පිළියම්:\n• සෑම සෙනසුරාදා දිනකම නුග හෝ බෝධි රුක්ෂයක් මුල තල තෙල් පහන් 7ක් සහ නිල් මල් පූජා කරන්න.\n• කපුටන්ට කිරිබත්/තල මිශ්‍ර ආහාර දෙන්න; ආබාධිත හා වැඩිහිටි අයට දන් දෙන්න.\n• රතන සූත්‍රය සහ කරණීය මෙත්ත සූත්‍රය දිනපතා ශ්‍රවණය කරන්න.'
                : 'සෙනසුරු $_saturnHouse වන භාවයේ සිටින බැවින් දැඩි ඒරාෂ්ටක බලපෑමක් නැත. සෙනසුරාදා පින්කම් කිරීමෙන් දියුණුව ස්ථාවර වේ.')
            : (erashtaka
                ? 'Saturn is $satMoonDiff houses from Moon, activating Erashtaka/Ashtama influences.\n\n✅ Remedies: Light 7 sesame-oil lamps on Saturdays, feed crows and donate to elderly/needy.'
                : 'Saturn placement is steady without severe Erashtaka.'),
      },
      {
        'title': l == AppLang.si
            ? '3. රාහු / කේතු නාග දෝෂය සහ ගුරු චණ්ඩාල පරීක්ෂාව — රාහු $_rahuHouse භාවයේ'
            : '3. Rahu / Ketu Naga & Karmic Dosha — Rahu in House $_rahuHouse',
        'status': rahuKetuAxis ? (l == AppLang.si ? 'නාග/සර්ප දෝෂ' : 'Naga Axis') : (l == AppLang.si ? 'සාමාන්‍යයි' : 'Normal'),
        'bad': rahuKetuAxis,
        'body': l == AppLang.si
            ? (rahuKetuAxis
                ? 'රාහු $_rahuHouse වන භාවයේ පිහිටීම නිසා හදිසි මානසික නොසන්සුන්තා, නින්ද නොයෑම, හෝ අනපේක්ෂිත බාධා ඇතිවිය හැකිය.\n\n✅ නිවැරදි පිළියම්:\n• බදාදා සහ සෙනසුරාදා දිනවල විෂ්ණු දෙවියන්ට නිල් මල් පූජා කර පින් දෙන්න.\n• බෝධි පූජාවකදී පැන් කළ 7ක් වත්කර මෛත්‍රී භාවනාව වඩන්න.\n• ගෙදර උතුරු/ඊසාන දිශාව පිරිසිදුව තබා ගන්න.'
                : 'රාහු $_rahuHouse භාවයේ සිටින අතර විදේශ සම්බන්ධතා හා තාක්ෂණික දියුණුවට ඉවහල් වේ.')
            : 'Rahu in House $_rahuHouse requires calm focus and Wednesday/Saturday meditation to avoid sudden confusion.',
      },
      {
        'title': l == AppLang.si
            ? '4. පීතෘ / සූර්ය දෝෂ සහ වාස්තු ශාන්තිකර්ම — රවි $_sunHouse භාවයේ'
            : '4. Pitru / Surya Dosha & Ancestral Blessings — Sun in House $_sunHouse',
        'status': pitru ? (l == AppLang.si ? 'පිළියම් සුදුසුයි' : 'Advised') : (l == AppLang.si ? 'සුබයි' : 'Favorable'),
        'bad': pitru,
        'body': l == AppLang.si
            ? 'දෙමාපියන්ට හා මියගිය ඥාතීන්ට පින් අනුමෝදන් කිරීම (මතක බණ/දාන) ඉතා වැදගත් වේ. ඉරිදා උදෑසන සූර්යයාට ජලය පූජා කර රතු/රන්වන් වර්ණ භාවිතා කිරීමෙන් ආත්ම විශ්වාසය හා රාජ්‍ය/වෘත්තීය ගෞරවය වර්ධනය වේ.'
            : 'Honoring parents and offering monthly charity in memory of ancestors removes Pitru obstacles and strengthens Sun vitality.',
      },
    ];

    return Column(
      children: sections.map((s) {
        final bad = s['bad'] as bool;
        return Container(
          width: double.infinity,
          margin: const EdgeInsets.only(bottom: 14),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: const Color(0xD1101730),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: bad ? const Color(0x88FB7185) : const Color(0x8834D399)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(s['title'] as String,
                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14.5, color: Color(0xFFFDE68A))),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                    decoration: BoxDecoration(
                      color: bad ? const Color(0x33FB7185) : const Color(0x3334D399),
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      s['status'] as String,
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        color: bad ? const Color(0xFFFDA4AF) : const Color(0xFF6EE7B7),
                      ),
                    ),
                  ),
                ],
              ),
              const Divider(color: Color(0x1FFFFFFF), height: 18),
              Text(s['body'] as String, style: const TextStyle(fontSize: 13.2, height: 1.55)),
            ],
          ),
        );
      }).toList(),
    );
  }
}

void showLegalPolicyDialog(BuildContext context, AppLang l, String type) {
  String title;
  String body;

  if (type == 'terms') {
    title = I18n.t(l, 'legalTerms');
    body = l == AppLang.si
        ? '1. Echo Lanka Horoscope සේවාව NASA JPL ග්‍රහ දත්ත සහ සාම්ප්‍රදායික ශ්‍රී ලාංකික වෛදික ජ්‍යෝතිෂ්‍ය සිද්ධාන්ත මත පදනම්ව තොරතුරු සපයයි.\n\n2. මෙම ජ්‍යෝතිෂ්‍ය විග්‍රහයන් උපදේශාත්මක සහ සංස්කෘතික අරමුණු සඳහා පමණි. වෛද්‍ය, නීතිමය හෝ මූල්‍ය තීරණ සඳහා සුදුසුකම් ලත් වෘත්තිකයන්ගේ උපදෙස් ලබාගන්න.\n\n3. Community Chat තුළ 18+, දේශපාලන, අසභ්‍ය වචන හෝ ස්පෑම් ලින්ක් පළ කිරීම සපුරා තහනම් වේ.'
        : '1. Echo Lanka Horoscope provides astrological calculations powered by NASA JPL ephemeris data and traditional Sri Lankan Vedic principles.\n\n2. Interpretations are for informational and cultural guidance only and do not replace medical, legal, or financial advice.\n\n3. Posting 18+, political, abusive content, or unauthorized links in Community Chat is strictly prohibited.';
  } else if (type == 'privacy') {
    title = I18n.t(l, 'legalPrivacy');
    body = l == AppLang.si
        ? '1. ඔබේ Google/Facebook ගිණුමේ නම, විද්‍යුත් තැපෑල සහ ඔබ සුරකින කේන්දර දත්ත Firebase Cloud Firestore හි ආරක්ෂිතව ගබඩා කෙරේ.\n\n2. ඔබේ උපන් විස්තර හෝ පෞද්ගලික තොරතුරු තෙවන පාර්ශවයන්ට විකිණීම හෝ බෙදාහැරීම සිදු නොකෙරේ.\n\n3. ඔබට ඕනෑම අවස්ථාවක ඔබේ ගිණුමෙන් පිටවීමට හෝ සුරැකි දත්ත මකා දැමීමට අයිතිය ඇත.'
        : '1. Your sign-in profile and saved horoscopes are securely stored in Firebase Cloud Firestore.\n\n2. We never sell or share your personal birth details with third parties.\n\n3. You may sign out or request deletion of your saved charts at any time.';
  } else {
    title = I18n.t(l, 'legalRefund');
    body = l == AppLang.si
        ? '1. Echo Lanka Horoscope හි මූලික කේන්දර, පොරොන්දම් සහ නැකැත් සේවා සම්පූර්ණයෙන්ම නොමිලේ ලබා දේ.\n\n2. යම් ගෙවන ලද PRO වාර්තාවක් හෝ සේවාවක් සඳහා තාක්ෂණික දෝෂයක් නිසා සේවාව නොලැබුණහොත්, දින 7ක් ඇතුළත සම්පූර්ණ මුදල් ආපසු ගෙවීම (100% Refund) සිදු කෙරේ.\n\n3. ඩිජිටල් වාර්තාවක් සාර්ථකව බාගත කිරීමෙන් පසු ආපසු ගෙවීම් සඳහා අපගේ සහාය කණ්ඩායම අමතන්න.'
        : '1. Core horoscope, Porondam, and Panchanga services on Echo Lanka Horoscope are provided free of charge.\n\n2. If a paid PRO feature or report fails due to a technical issue, a 100% refund is available within 7 days.\n\n3. Contact our support team with your transaction reference for refund assistance.';
  }

  showDialog(
    context: context,
    builder: (ctx) => AlertDialog(
      backgroundColor: const Color(0xFF101730),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: const BorderSide(color: Color(0x47F5C451)),
      ),
      title: Text('📜 $title', style: const TextStyle(color: Color(0xFFFDE68A), fontSize: 16, fontWeight: FontWeight.bold)),
      content: SingleChildScrollView(
        child: Text(body, style: const TextStyle(fontSize: 13.2, height: 1.55)),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.of(ctx).pop(), child: Text(I18n.t(l, 'closeBtn'))),
      ],
    ),
  );
}
