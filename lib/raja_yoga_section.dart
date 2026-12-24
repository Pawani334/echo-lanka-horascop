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

  const RajaYogaInfo({
    required this.nameSi,
    required this.nameEn,
    required this.nameTa,
    required this.detailSi,
    required this.detailEn,
    required this.detailTa,
  });
}

List<RajaYogaInfo> analyzeRajaYogasDetailed(HoroscopeResult c) {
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

  final lagnaNameSi = I18n.rashis[lagnaIdx]['si'] ?? '';
  final lagnaNameEn = I18n.rashis[lagnaIdx]['en'] ?? '';
  final mahaSi = I18n.planetName(AppLang.si, c.currentMaha.planet);
  final antarSi = I18n.planetName(AppLang.si, c.currentAntar.planet);

  final list = <RajaYogaInfo>[];

  if (inKendra(mars.house) && [0, 7, 9].contains(mars.rashiIdx)) {
    list.add(RajaYogaInfo(
      nameSi: '👑 රුචක මහා පුරුෂ රාජයෝගය (කුජ බලය)',
      nameEn: '👑 Ruchaka Mahapurusha Raja Yoga',
      nameTa: '👑 ருசக மகாபுருஷ ராஜயோகம்',
      detailSi: '''
• ග්‍රහ පිහිටීම හා පදනම: ඔබේ $lagnaNameSi කේන්දරයේ ${mars.house} වන කේන්ද්‍රස්ථානයේ කුජ ග්‍රහයා ස්වක්ෂේත්‍රව හෝ උච්චව පිහිටීමෙන් ශ්‍රේෂ්ඨ "රුචක මහා පුරුෂ රාජයෝගය" උදා වී ඇත.
• නායකත්වය හා වෘත්තීය බලය: ආරක්ෂක අංශ, ඉංජිනේරු, ඉඩකඩම්, කළමනාකරණ, වෛද්‍ය හෝ ව්‍යාපාරික ක්ෂේත්‍රවල ඉහළම නායකත්ව තනතුරු හිමිවීමේ ප්‍රබල වාසනාවක් පවතී. අභියෝග ඉදිරියේ පසුබට නොවන අභීත චරිත ලක්ෂණ ඔබට හිමිය.
• ධනය, දේපළ හා සමාජ ගෞරවය: ජීවිතයේ මැද භාගය වන විට තමන්ගේම උත්සාහයෙන් ගොඩනගාගත් විශාල නිවාස, ඉඩකඩම් සහ වාහන සම්පත් හිමිවේ. සතුරන් හා බාධක පරාජය කර ජයග්‍රහණය කිරීමේ ශක්තිය ලැබේ.
• ක්‍රියාත්මක වන කාලය සහ ශාන්තිකර්ම: වර්තමාන $mahaSi මහා දශාවේ $antarSi අතුරු දශාව තුළත්, විශේෂයෙන් කුජ දශා/අතුරු දශා කාලවලදීත් මෙම රාජයෝගය උපරිමයෙන් ක්‍රියාත්මක වේ. කෝපය පාලනය කර ඉවසීමෙන් කටයුතු කිරීමෙන් හා අඟහරුවාදා දිනවල දන් දීමෙන් රාජයෝග බලය තවදුරටත් වර්ධනය වේ.''',
      detailEn:
          'Mars in Kendra House ${mars.house} forms the powerful Ruchaka Mahapurusha Raja Yoga, granting fearless leadership, high authority in engineering/defense/business, major real-estate assets, and victory over obstacles.',
      detailTa:
          'செவ்வாய் கேந்திரத்தில் (${mars.house}-ஆம் வீடு) ஆட்சி/உச்சம் பெறுவதால் ருசக மகாபுருஷ ராஜயோகம் உண்டாகி தலைமைத்துவம், சொத்து மற்றும் உயர் பதவி கிடைக்கும்.',
    ));
  }

  if (inKendra(mer.house) && [2, 5].contains(mer.rashiIdx)) {
    list.add(RajaYogaInfo(
      nameSi: '👑 භද්‍ර මහා පුරුෂ රාජයෝගය (බුධ බලය)',
      nameEn: '👑 Bhadra Mahapurusha Raja Yoga',
      nameTa: '👑 பத்ர மகாபுருஷ ராஜயோகம்',
      detailSi: '''
• ග්‍රහ පිහිටීම හා පදනම: ඔබේ කේන්දරයේ ${mer.house} වන කේන්ද්‍රස්ථානයේ බුධ ග්‍රහයා මිථුන හෝ කන්‍යා රාශියේ බලවත්ව පිහිටීමෙන් "භද්‍ර මහා පුරුෂ රාජයෝගය" සෑදී ඇත.
• බුද්ධිය, අධ්‍යාපනය හා ව්‍යාපාර: තීක්ෂණ බුද්ධිය, විශ්ලේෂණ ශක්තිය, බහුභාෂා දැනුම, තොරතුරු තාක්ෂණය, ගණකාධිකරණය හා වෙළඳ ව්‍යාපාරවලින් අසාමාන්‍ය දියුණුවක් හිමිවේ. ඔබේ කථිකත්වය හා සන්නිවේදන හැකියාව අන් අය ආකර්ෂණය කරයි.
• ධනය හා සමාජ පිළිගැනීම: බුද්ධිමත් ආයෝජන මගින් බහුවිධ ආදායම් මාර්ග ගොඩනගා ගැනීමට හැකියාව ලැබෙන අතර, උගත් සමාජයේ ඉහළ ගෞරවයක් හිමිවේ.
• ක්‍රියාත්මක වන කාලය සහ ශාන්තිකර්ම: බුධ මහා දශා හා අතුරු දශා කාලවලදී විශේෂ උසස්වීම් හා ව්‍යාපාරික ජයග්‍රහණ උදා වේ. බදාදා දිනවල සිසුන්ට පොත්පත් දන් දීමෙන් මෙම බලය දෙගුණ වේ.''',
      detailEn:
          'Mercury in Kendra House ${mer.house} forms Bhadra Mahapurusha Raja Yoga, conferring sharp intellect, business/IT mastery, persuasive communication, and lasting financial prosperity.',
      detailTa:
          'புதன் கேந்திரத்தில் (${mer.house}-ஆம் வீடு) வலுவாக இருப்பதால் பத்ர ராஜயோகம் உருவாகி புத்திசாலித்தனம் மற்றும் வியாபார வெற்றி கிட்டும்.',
    ));
  }

  if (inKendra(jup.house) && [3, 8, 11].contains(jup.rashiIdx)) {
    list.add(RajaYogaInfo(
      nameSi: '👑 හංස මහා පුරුෂ රාජයෝගය (ගුරු බලය)',
      nameEn: '👑 Hamsa Mahapurusha Raja Yoga',
      nameTa: '👑 ஹம்ச மகாபுருஷ ராஜயோகம்',
      detailSi: '''
• ග්‍රහ පිහිටීම හා පදනම: ප්‍රඥාවට හා ධනයට අධිපති ගුරු ග්‍රහයා ${jup.house} වන කේන්ද්‍රස්ථානයේ උච්චව හෝ ස්වක්ෂේත්‍රව පිහිටීමෙන් අතිශය ශුභදායක "හංස මහා පුරුෂ රාජයෝගය" උදා වී ඇත.
• ධාර්මික බලය හා උසස් තනතුරු: නීතිය, අධ්‍යාපනය, බැංකු, පරිපාලනය සහ උපදේශන ක්ෂේත්‍රවල ඉහළම පිළිගැනීම හිමිවේ. සෑම අර්බුදයකදීම දේව ආශිර්වාදය හා යහපත් මිතුරන්ගේ උපකාරය ඔබ වෙත ලැබේ.
• පවුල් සමගිය හා ධන සම්පත්: ධාර්මිකව උපයන ස්ථාවර ධනය, යහපත් විවාහ ජීවිතයක් සහ ගුණගරුක දරු සම්පත් හිමිවීමේ භාග්‍යය පවතී.
• ක්‍රියාත්මක වන කාලය සහ ශාන්තිකර්ම: ගුරු මහා දශාව හා ගුරු අතුරු දශා කාලවලදී ජීවිතයේ ස්වර්ණමය යුගය උදා වේ. බ්‍රහස්පතින්දා දිනවල ධාර්මික කටයුතුවල නිරත වීම ඉතා සුබය.''',
      detailEn:
          'Jupiter in Kendra House ${jup.house} creates Hamsa Mahapurusha Raja Yoga, blessing the chart with wisdom, ethical wealth, respected authority, and harmonious family life.',
      detailTa:
          'குரு கேந்திரத்தில் (${jup.house}-ஆம் வீடு) இருப்பதால் ஹம்ச ராஜயோகம் ஏற்பட்டு ஞானம், செல்வம் மற்றும் மரியாதை பெருகும்.',
    ));
  }

  if (inKendra(ven.house) && [1, 6, 11].contains(ven.rashiIdx)) {
    list.add(RajaYogaInfo(
      nameSi: '👑 මාලව්‍ය මහා පුරුෂ රාජයෝගය (ශුක්‍ර බලය)',
      nameEn: '👑 Malavya Mahapurusha Raja Yoga',
      nameTa: '👑 மாளவ்ய மகாபுருஷ ராஜயோகம்',
      detailSi: '''
• ග්‍රහ පිහිටීම හා පදනම: සැප සම්පත් හා කලාවට අධිපති ශුක්‍ර ග්‍රහයා ${ven.house} වන කේන්ද්‍රස්ථානයේ ස්වක්ෂේත්‍ර/උච්ච බලයෙන් පිහිටීමෙන් "මාලව්‍ය මහා පුරුෂ රාජයෝගය" උදා වී ඇත.
• සුඛෝපභෝගී දිවිය හා ආකර්ෂණය: අලංකාර නිවාස, නවීන යාන වාහන, විලාසිතා, කලා, සංගීත හා සංචාරක ක්ෂේත්‍රවලින් ඉහළ ආදායම් සහ සමාජ ජනප්‍රියත්වය හිමිවේ.
• ප්‍රේමය හා විවාහ වාසනාව: ප්‍රීතිමත් හා සෙනෙහසින් පිරි යුග දිවියක්ද, විවාහයෙන් පසු විශේෂ ආර්ථික දියුණුවක්ද අත්වේ.
• ක්‍රියාත්මක වන කාලය සහ ශාන්තිකර්ම: ශුක්‍ර දශා හා අතුරු දශා කාලවලදී සියලු සැප සම්පත් සපිරේ. සිකුරාදා දිනවල පිරිසිදු සුදු වස්ත්‍ර හා සුවඳ මල් පූජා කිරීම සුබදායකය.''',
      detailEn:
          'Venus in Kendra House ${ven.house} forms Malavya Mahapurusha Raja Yoga, granting comfort, artistic/luxury success, vehicles, and a blissful marriage.',
      detailTa:
          'சுக்கிரன் கேந்திரத்தில் (${ven.house}-ஆம் வீடு) இருப்பதால் மாளவ்ய ராஜயோகம் உருவாகி சுகபோக வாழ்க்கையும் செல்வமும் கிடைக்கும்.',
    ));
  }

  if (inKendra(sat.house) && [6, 9, 10].contains(sat.rashiIdx)) {
    list.add(RajaYogaInfo(
      nameSi: '👑 ශශ මහා පුරුෂ රාජයෝගය (ශනි බලය)',
      nameEn: '👑 Shasha Mahapurusha Raja Yoga',
      nameTa: '👑 சச மகாபுருஷ ராஜயோகம்',
      detailSi: '''
• ග්‍රහ පිහිටීම හා පදනම: කර්මයට හා පරිපාලනයට අධිපති ශනි ග්‍රහයා ${sat.house} වන කේන්ද්‍රස්ථානයේ බලවත්ව පිහිටීමෙන් "ශශ මහා පුරුෂ රාජයෝගය" සෑදී ඇත.
• පරිපාලන බලය හා දීර්ඝකාලීන දියුණුව: දේශපාලනය, රාජ්‍ය පරිපාලනය, කර්මාන්ත, ඉදිකිරීම් හා මහා පරිමාණ ව්‍යාපාරවල විශාල පිරිසක් මෙහෙයවීමේ බලය ලැබේ. මුල් කාලයේ කැපවීමෙන් වැඩ කළද, වයස අවුරුදු 35න් පසු අතිවිශාල ස්ථාවර දියුණුවක් හිමිවේ.
• දේපළ හා භූමි ලාභ: විශාල ඉඩකඩම්, ගොඩනැගිලි සහ ස්ථාවර ආයෝජන හිමිවේ.
• ක්‍රියාත්මක වන කාලය සහ ශාන්තිකර්ම: ශනි මහා දශා හා අතුරු දශා කාලවලදී බලය තහවුරු වේ. සෙනසුරාදා දිනවල වැඩිහිටියන්ට හා අසරණ අයට උපකාර කිරීම ඉතා ශුභය.''',
      detailEn:
          'Saturn in Kendra House ${sat.house} creates Shasha Mahapurusha Raja Yoga, giving mass leadership, administrative authority, industrial/property wealth, and enduring stability.',
      detailTa:
          'சனி கேந்திரத்தில் (${sat.house}-ஆம் வீடு) இருப்பதால் சச ராஜயோகம் உண்டாகி நிர்வாக அதிகாரமும் நிலையான செல்வமும் சேரும்.',
    ));
  }

  final jupFromMoon = ((jup.rashiIdx - moon.rashiIdx + 12) % 12) + 1;
  if ([1, 4, 7, 10].contains(jupFromMoon)) {
    list.add(RajaYogaInfo(
      nameSi: '👑 ගජකේසරී රාජයෝගය (සඳු + ගුරු බලය)',
      nameEn: '👑 Gajakesari Raja Yoga',
      nameTa: '👑 கஜகேசரி ராஜயோகம்',
      detailSi: '''
• ග්‍රහ පිහිටීම හා පදනම: ඔබේ කේන්දරයේ චන්ද්‍රයාගෙන් $jupFromMoon වන කේන්ද්‍රස්ථානයේ ගුරු ග්‍රහයා පිහිටීමෙන් ජ්‍යෝතිෂ්‍යයේ අතිශය ප්‍රසිද්ධ "ගජකේසරී රාජයෝගය" උදා වී ඇත.
• කීර්තිය, ප්‍රඥාව හා සමාජ බලය: ඇතෙකුගේ ශක්තියත් සිංහයෙකුගේ තේජසත් මෙන් ඔබ සිටින සමාජයේ කැපී පෙනෙන පුද්ගලයෙකු බවට පත්වේ. බුද්ධිමත් තීරණ ගැනීමේ හැකියාව, උසස් සමාජ සබඳතා සහ ආයතනික නායකත්වය නිතැතින්ම හිමිවේ.
• ආර්ථික ආරක්ෂාව: ජීවිතයේ කිසිදු අවස්ථාවක අන්ත අසරණභාවයට පත් නොවන අතර, අවශ්‍ය මොහොතේදී උදව් උපකාර ලැබී ධනය හා සැප සම්පත් රැකේ.
• ක්‍රියාත්මක වන කාලය: සඳු සහ ගුරු දශා/අතුරු දශා කාලවලදී විශේෂ කීර්තිය හා ධන ලාභ හිමිවේ.''',
      detailEn:
          'Jupiter placed in House $jupFromMoon from Moon forms Gajakesari Raja Yoga, granting noble character, public fame, wise decision-making, and lifelong financial resilience.',
      detailTa:
          'சந்திரனுக்கு கேந்திரத்தில் ($jupFromMoon-ஆம் வீடு) குரு இருப்பதால் கஜகேசரி ராஜயோகம் ஏற்பட்டு புகழ், அறிவு மற்றும் செல்வம் பெருகும்.',
    ));
  }

  final rashi9 = (lagnaIdx + 8) % 12;
  final rashi10 = (lagnaIdx + 9) % 12;
  final lord9 = I18n.rashis[rashi9]['lord']!;
  final lord10 = I18n.rashis[rashi10]['lord']!;
  final p9 = c.planets[lord9];
  final p10 = c.planets[lord10];
  if (p9 != null &&
      p10 != null &&
      ((p9.rashiIdx == p10.rashiIdx) ||
          ((p9.rashiIdx - p10.rashiIdx).abs() == 6) ||
          (inKendra(p9.house) && inTrikona(p10.house)))) {
    list.add(RajaYogaInfo(
      nameSi: '👑 ධර්ම-කර්මාධිපති මහා රාජයෝගය ($lord9 + $lord10)',
      nameEn: '👑 Dharma-Karmadhipati Raja Yoga ($lord9 + $lord10)',
      nameTa: '👑 தர்ம-கர்மாதிபதி ராஜயோகம் ($lord9 + $lord10)',
      detailSi: '''
• ග්‍රහ පිහිටීම හා පදනම: භාග්‍යස්ථානය වන 9 වැන්නාධිපති ($lord9) සහ කර්මස්ථානය වන 10 වැන්නාධිපති ($lord10) සුබ සම්බන්ධයකින් පිහිටීම නිසා පරම ශ්‍රේෂ්ඨ "ධර්ම-කර්මාධිපති රාජයෝගය" උදා වී ඇත.
• වෘත්තීය උච්චත්වය හා වාසනාව: ඔබ කරන සෑම රැකියාවකම හෝ ව්‍යාපාරයකම ඉහළම තලයට ගමන් කිරීමේ භාග්‍යය හිමිවේ. උත්සාහයට වඩා වැඩි වාසනා බලයක් ක්‍රියාත්මක වන අතර, රාජ්‍ය හෝ ජාත්‍යන්තර මට්ටමේ පිළිගැනීමක් ලැබිය හැක.
• ධනය හා සමාජ සේවය: උපයන ධනයෙන් පුණ්‍ය කටයුතු හා සමාජ සේවාවන් සිදුකරන ගෞරවනීය පුද්ගලයෙකු බවට පත්වේ.
• ක්‍රියාත්මක වන කාලය: $lord9 සහ $lord10 ග්‍රහයන්ගේ මහා දශා හා අතුරු දශා කාලවලදී අතිවිශාල දියුණුවක් අත්වේ.''',
      detailEn:
          'Favorable connection between 9th lord ($lord9) and 10th lord ($lord10) creates Dharma-Karmadhipati Raja Yoga, the premier combination for career peaks, authority, and fortune.',
      detailTa:
          '9-ஆம் அதிபதி ($lord9) மற்றும் 10-ஆம் அதிபதி ($lord10) இணைவதால் தொழில் உச்சம், புகழ் மற்றும் அதிர்ஷ்டம் கிட்டும்.',
    ));
  }

  if (sun.rashiIdx == mer.rashiIdx) {
    list.add(const RajaYogaInfo(
      nameSi: '👑 බුධාදිත්‍ය රාජයෝගය (රවි + බුධ සංයෝගය)',
      nameEn: '👑 Budhaditya Raja Yoga',
      nameTa: '👑 புதாதித்ய ராஜயோகம்',
      detailSi: '''
• ග්‍රහ පිහිටීම හා පදනම: රවි හා බුධ එකම රාශියේ සංයෝග වීමෙන් ප්‍රඥාව හා නායකත්වය එක් කරන "බුධාදිත්‍ය රාජයෝගය" ඔබේ කේන්දරයේ පිහිටා ඇත.
• අධ්‍යාපන හා පරිපාලන ජය: තියුණු බුද්ධිය, ඕනෑම සංකීර්ණ ගැටලුවක් ඉක්මනින් විසඳීමේ හැකියාව, උසස් විභාග ජයග්‍රහණ සහ රාජ්‍ය හෝ පෞද්ගලික අංශයේ ඉහළ පරිපාලන තනතුරු හිමිවේ.
• කීර්තිය හා ධනය: තමන්ගේම දැනුම හා කුසලතාවයන් මගින් ස්ථාවර ආදායම් සහ සමාජ ගෞරවය දිනාගනී.''',
      detailEn:
          'Conjunction of Sun and Mercury produces Budhaditya Raja Yoga, bestowing brilliance, administrative capability, academic excellence, and respected leadership.',
      detailTa:
          'சூரியன் மற்றும் புதன் இணைவதால் புதாதித்ய ராஜயோகம் உருவாகி அறிவாற்றலும் நிர்வாகத் திறனும் வளரும்.',
    ));
  }

  final rashi5 = (lagnaIdx + 4) % 12;
  final rashi11 = (lagnaIdx + 10) % 12;
  final p5 = c.planets[I18n.rashis[rashi5]['lord']!];
  final p11 = c.planets[I18n.rashis[rashi11]['lord']!];
  if ((p5 != null && (inKendra(p5.house) || inTrikona(p5.house))) ||
      (p11 != null && [1, 2, 5, 9, 11].contains(p11.house))) {
    list.add(const RajaYogaInfo(
      nameSi: '👑 ලක්ෂ්මී / ධන රාජයෝගය',
      nameEn: '👑 Lakshmi / Dhana Raja Yoga',
      nameTa: '👑 லட்சுமி / தன ராஜயோகம்',
      detailSi: '''
• ග්‍රහ පිහිටීම හා පදනම: ධන, පුණ්‍ය සහ ලාභ ස්ථානාධිපතීන් (2, 5, 9, 11) බලවත්ව පිහිටීම නිසා ඔබේ කේන්දරයේ "ලක්ෂ්මී / ධන රාජයෝගය" ක්‍රියාත්මක වේ.
• ආර්ථික සමෘද්ධිය: දිගුකාලීන ඉතුරුම්, ඉඩකඩම් ආයෝජන, ව්‍යාපාරික ලාභ සහ අනපේක්ෂිත ධන ලාභ හිමිවීමේ හැකියාව පවතී. දෙමාපියන්ගෙන් හෝ උරුමයෙන්ද දේපළ ලැබීමට ඉඩ ඇත.
• ස්ථාවරත්වය: වයසින් වැඩෙත්ම ආර්ථික ශක්තිය ක්‍රමයෙන් ඉහළ යන අතර පවුලේ සැමට සැපවත් දිවියක් ගත කිරීමට හැකි වේ.''',
      detailEn:
          'Strong wealth and fortune lords create Lakshmi / Dhana Raja Yoga, ensuring progressive financial abundance, property accumulation, and long-term security.',
      detailTa:
          'தன மற்றும் பாக்கிய ஸ்தான அதிபதிகள் வலுவாக இருப்பதால் செல்வ வளமும் சொத்து சேர்க்கையும் பெருகும்.',
    ));
  }

  if (list.isEmpty) {
    final lagnaLordName = I18n.rashis[lagnaIdx]['lord']!;
    final lagnaLord = c.planets[lagnaLordName]!;
    list.add(RajaYogaInfo(
      nameSi: '✨ කේන්ද්‍ර-ත්‍රිකෝණ බල යෝගය ($lagnaLordName)',
      nameEn: '✨ Kendra-Trikona Strength Yoga ($lagnaLordName)',
      nameTa: '✨ கேந்திர-திரிகோண யோகம் ($lagnaLordName)',
      detailSi: '''
• ග්‍රහ පිහිටීම හා පදනම: ඔබේ $lagnaNameSi ලග්නයේ ලග්නාධිපති $lagnaLordName ග්‍රහයා ${lagnaLord.house} වන භාවයේ සිටීමෙන් "කේන්ද්‍ර-ත්‍රිකෝණ බල යෝගය" ගොඩනැගී ඇත.
• උත්සාහයෙන් ලැබෙන රාජයෝග බලය: ජීවිතයේ මුල් කාලයේ යම් අභියෝග පැවතියද, ඔබේ නොපසුබට උත්සාහය, ඉවසීම සහ නිවැරදි සැලසුම් නිසා ක්‍රමයෙන් උසස් තත්ත්වයකට පත්වේ.
• දශා බලපෑම: වර්තමාන $mahaSi මහා දශාව හා ඉදිරි ගුරු/ශුක්‍ර/බුධ අතුරු දශා කාලවලදී විශේෂ රැකියා, ධන සහ පවුල් දියුණුවක් උදා වේ.''',
      detailEn:
          'Lagna Lord $lagnaLordName in House ${lagnaLord.house} builds steady Kendra-Trikona strength, transforming sustained effort into lasting career and financial elevation.',
      detailTa:
          'லக்னாதிபதி $lagnaLordName ${lagnaLord.house}-வது வீட்டில் இருப்பதால் முயற்சியால் உயர்வு கிட்டும்.',
    ));
  }

  // Comprehensive summary & activation timeline card (~1500+ chars overall depth)
  list.add(RajaYogaInfo(
    nameSi: '📜 සමස්ත රාජයෝග සාරාංශය, දශා කාලසටහන හා බලගැන්වීමේ ශාන්තිකර්ම',
    nameEn: '📜 Overall Raja Yoga Summary, Activation Timeline & Remedies ($lagnaNameEn)',
    nameTa: '📜 முழு ராஜயோக சுருக்கம் & பரிகாரங்கள்',
    detailSi: '''
1. කේන්දරයේ සමස්ත රාජයෝග ශක්තිය:
ඔබේ $lagnaNameSi ලග්න කේන්දරය තුළ ඉහත සඳහන් ප්‍රබල රාජයෝග පිහිටා තිබීමෙන් පෙනී යන්නේ සාමාන්‍ය ජීවිතයකට වඩා ඉහළ නායකත්වයක්, සමාජ පිළිගැනීමක් සහ ආර්ථික ස්ථාවරත්වයක් ගොඩනගා ගැනීමේ ශක්තිය ඔබ සතු බවයි. විශේෂයෙන් ගුරු (${jup.house} වැන්න), ශුක්‍ර (${ven.house} වැන්න) සහ ශනි (${sat.house} වැන්න) යන ග්‍රහයන්ගේ බලය ඔබගේ ජීවිතයේ විවිධ අවධීන්හිදී පියවරෙන් පියවර ඉහළට ඔසවා තබයි.

2. රාජයෝග ක්‍රියාත්මක වන කාල වකවානුව:
දැනට ඔබ ගත කරන $mahaSi මහා දශාවේ $antarSi අතුරු දශාව තුළ මෙම යෝග බලයන්ගේ ආරම්භක ප්‍රතිඵල දැකගත හැක. යම් ග්‍රහයෙකුගේ මහා දශාවක් හෝ අතුරු දශාවක් උදා වූ විට එම ග්‍රහයා සම්බන්ධ රාජයෝගය සම්පූර්ණයෙන්ම විවෘත වේ.

3. රාජයෝග බලය උපරිමයෙන් ලබාගැනීමට කළ යුතු පිළිවෙත්:
• දෙමාපියන්ට, ගුරුවරුන්ට සහ වැඩිහිටියන්ට නිරන්තර ගෞරව සැලකිලි දක්වන්න.
• උපයන ආදායමෙන් කුඩා කොටසක් හෝ අසරණ අයට, රෝගීන්ට හෝ සතුන්ට දන් දීමෙන් රාජයෝග අවහිර කරන කර්ම දෝෂ දුරු වේ.
• සත්‍යවාදීව, ධාර්මිකව හා කැපවීමෙන් කටයුතු කිරීමෙන් ඔබේ කේන්දරයේ ඇති රාජයෝග බලය ජීවිත කාලය පුරාම ස්ථිරව පවතී.''',
    detailEn:
        'Your $lagnaNameEn chart carries strong Raja Yoga potential across leadership, wealth, and recognition. These yogas activate most strongly during the Maha Dasha and Antardasha of the participating planets. Practicing integrity, honoring elders, and regular charity maximize their lifelong results.',
    detailTa:
        'உங்கள் ஜாதகத்தில் உள்ள ராஜயோகங்கள் தசை மற்றும் புத்தி காலங்களில் முழுமையான பலனைத் தரும். தர்மம் மற்றும் பெரியோர்களை மதித்தல் நன்மை தரும்.',
  ));

  return list;
}

Future<void> showRajaYogaPayDialog({
  required BuildContext context,
  required HoroscopeResult chart,
  required AppLang lang,
  required String userId,
  VoidCallback? onUnlocked,
}) async {
  final storageKey = 'echo_lanka_rajayoga_paid_$userId';
  await showDialog(
    context: context,
    builder: (ctx) => AlertDialog(
      backgroundColor: const Color(0xFF101730),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: const BorderSide(color: Color(0x88F5C451), width: 1.4),
      ),
      title: Text(
        lang == AppLang.si
            ? '👑 රාජයෝග සම්පූර්ණ වාර්තාව (රු. 400.00)'
            : '👑 Unlock Full Raja Yoga Report (Rs. 400.00)',
        style: const TextStyle(color: Color(0xFFFDE68A), fontSize: 16, fontWeight: FontWeight.bold),
      ),
      content: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 420),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              lang == AppLang.si
                  ? 'ඔබේ කේන්දරයේ ඇති සියලුම රාජයෝග, ඒවා ක්‍රියාත්මක වන දශා කාලසටහන සහ දීර්ඝ විග්‍රහය බැලීමට PayHere හරහා රු. 400.00 ක් ගෙවන්න.\n\nගෙවීම අවසන් වූ වහාම රාජයෝග විස්තරය ස්වයංක්‍රීයව විවෘත (Unlock) වේ.'
                  : 'Pay Rs. 400.00 via PayHere to unlock your complete Raja Yoga analysis and activation timeline. Unlocks automatically once payment completes.',
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 13.2, height: 1.5, color: Color(0xFFE2E8F0)),
            ),
            const SizedBox(height: 16),
            PayHereButtonWidget(
              onPaymentCompleted: () async {
                PlatformHelper.setLocalStorage(storageKey, 'true');
                if (userId != 'guest') {
                  try {
                    await FirebaseFirestore.instance.collection('users').doc(userId).set(
                      {'rajayoga_paid': true, 'rajayoga_paid_at': FieldValue.serverTimestamp()},
                      SetOptions(merge: true),
                    );
                  } catch (_) {}
                }
                if (ctx.mounted) Navigator.of(ctx).pop();
                onUnlocked?.call();
              },
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(ctx).pop(),
          child: Text(lang == AppLang.si ? 'වසන්න' : 'Close',
              style: const TextStyle(color: Color(0xFF94A3B8))),
        ),
      ],
    ),
  );
}

class RajaYogaSection extends StatefulWidget {
  final HoroscopeResult chart;
  final AppLang lang;
  final String userId;
  final bool externalUnlocked;
  final VoidCallback? onUnlocked;

  const RajaYogaSection({
    super.key,
    required this.chart,
    required this.lang,
    required this.userId,
    this.externalUnlocked = false,
    this.onUnlocked,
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
    _unlocked = widget.externalUnlocked || PlatformHelper.getLocalStorage(_storageKey) == 'true';
    _checkFirestore();
  }

  @override
  void didUpdateWidget(covariant RajaYogaSection oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.externalUnlocked && !_unlocked) {
      setState(() => _unlocked = true);
    }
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
    widget.onUnlocked?.call();
    if (widget.userId != 'guest') {
      try {
        await FirebaseFirestore.instance.collection('users').doc(widget.userId).set(
          {'rajayoga_paid': true, 'rajayoga_paid_at': FieldValue.serverTimestamp()},
          SetOptions(merge: true),
        );
      } catch (_) {}
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = widget.lang;
    final yogas = analyzeRajaYogasDetailed(widget.chart);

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
                        ? '🔒 ඔබේ කේන්දරයේ හඳුනාගත් රාජයෝග ${yogas.length - 1}ක් සහ සම්පූර්ණ දශා විග්‍රහය ඇත!\nදීර්ඝ රාජයෝග විස්තරය බැලීමට රු. 400.00 ක් ගෙවා විවෘත කරන්න.'
                        : '🔒 ${yogas.length - 1} Raja Yoga(s) detected in your birth chart!\nPay LKR 400.00 via PayHere to unlock the complete Raja Yoga report.',
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontSize: 13.5, height: 1.5, color: Color(0xFFE2E8F0)),
                  ),
                  const SizedBox(height: 14),
                  PayHereButtonWidget(onPaymentCompleted: _markUnlocked),
                ],
              ),
            ),
          ] else ...[
            ...yogas.map(
              (y) => Container(
                width: double.infinity,
                margin: const EdgeInsets.only(bottom: 12),
                padding: const EdgeInsets.all(16),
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
                      style: const TextStyle(fontSize: 15.5, fontWeight: FontWeight.bold, color: Color(0xFFFDE68A)),
                    ),
                    const SizedBox(height: 8),
                    SelectableText(
                      l == AppLang.si
                          ? y.detailSi
                          : l == AppLang.ta
                              ? y.detailTa
                              : y.detailEn,
                      style: const TextStyle(fontSize: 13.5, height: 1.65, color: Color(0xFFE2E8F0)),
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
