enum AppLang { si, en, ta }

class PlacePreset {
  final String name;
  final String nameSi;
  final String nameTa;
  final double lat;
  final double lon;
  final double tz;

  const PlacePreset({
    required this.name,
    required this.nameSi,
    required this.nameTa,
    required this.lat,
    required this.lon,
    required this.tz,
  });

  String label(AppLang lang) {
    switch (lang) {
      case AppLang.si:
        return nameSi;
      case AppLang.ta:
        return nameTa;
      case AppLang.en:
        return name;
    }
  }
}

// ─── ALL PLACES (Sri Lanka + World) ──────────────────────────────────────────
// Searchable in English, Sinhala, and Tamil across all entries.
// World entries use their local name in both nameSi and nameTa fields so that
// typing any language still surfaces them through the contains() search.

const List<PlacePreset> sriLankaPlaces = [
  // ── SRI LANKA – Hospitals ──────────────────────────────────────────────────
  PlacePreset(name: "National Hospital of Sri Lanka (Colombo)", nameSi: "ජාතික රෝහල - කොළඹ", nameTa: "தேசிய வைத்தியசாலை - கொழும்பு", lat: 6.9186, lon: 79.8690, tz: 5.5),
  PlacePreset(name: "Castle Street Hospital for Women (Colombo)", nameSi: "කාසල් වීදියේ කාන්තා රෝහල - කොළඹ", nameTa: "காசல் வீதி மகளிர் வைத்தியசாலை - கொழும்பு", lat: 6.9114, lon: 79.8825, tz: 5.5),
  PlacePreset(name: "De Soysa Maternity Hospital (Colombo)", nameSi: "ද සොයිසා මාතෘ රෝහල - කොළඹ", nameTa: "டி சொய்சா மகப்பேறு வைத்தியசாலை - கொழும்பு", lat: 6.9168, lon: 79.8668, tz: 5.5),
  PlacePreset(name: "Lady Ridgeway Hospital (Colombo)", nameSi: "රිජ්වේ ආර්යා ළමා රෝහල - කොළඹ", nameTa: "சீமாட்டி ரிட்ஜ்வே சிறுவர் வைத்தியசாலை - கொழும்பு", lat: 6.9177, lon: 79.8767, tz: 5.5),
  PlacePreset(name: "Colombo South Teaching Hospital (Kalubowila)", nameSi: "කළුබෝවිල ශික්ෂණ රෝහල", nameTa: "களுபோவில போதனா வைத்தியசாலை", lat: 6.8673, lon: 79.8768, tz: 5.5),
  PlacePreset(name: "Colombo North Teaching Hospital (Ragama)", nameSi: "රාගම ශික්ෂණ රෝහල", nameTa: "ராகம போதனா வைத்தியசாலை", lat: 7.0289, lon: 79.9219, tz: 5.5),
  PlacePreset(name: "Sri Jayewardenepura General Hospital", nameSi: "ශ්‍රී ජයවර්ධනපුර මහ රෝහල", nameTa: "ஸ்ரீ ஜயவர்தனபுர பொது வைத்தியசாலை", lat: 6.8681, lon: 79.9277, tz: 5.5),
  PlacePreset(name: "Teaching Hospital Kandy", nameSi: "මහනුවර ජාතික රෝහල", nameTa: "கண்டி தேசிய வைத்தியசாலை", lat: 7.2870, lon: 80.6315, tz: 5.5),
  PlacePreset(name: "Teaching Hospital Peradeniya", nameSi: "පේරාදෙණිය ශික්ෂණ රෝහල", nameTa: "பேராதனை போதனா வைத்தியசாலை", lat: 7.2625, lon: 80.5973, tz: 5.5),
  PlacePreset(name: "Teaching Hospital Karapitiya (Galle)", nameSi: "කරාපිටිය ශික්ෂණ රෝහල - ගාල්ල", nameTa: "கராப்பிட்டிய போதனா வைத்தியசாலை - காலி", lat: 6.0664, lon: 80.2263, tz: 5.5),
  PlacePreset(name: "Teaching Hospital Jaffna", nameSi: "යාපනය ශික්ෂණ රෝහල", nameTa: "யாழ்ப்பாணம் போதனா வைத்தியசாலை", lat: 9.6657, lon: 80.0155, tz: 5.5),
  PlacePreset(name: "Teaching Hospital Kurunegala", nameSi: "කුරුණෑගල ශික්ෂණ රෝහල", nameTa: "குருநாகல் போதனா வைத்தியசாலை", lat: 7.4863, lon: 80.3623, tz: 5.5),
  PlacePreset(name: "Teaching Hospital Anuradhapura", nameSi: "අනුරාධපුර ශික්ෂණ රෝහල", nameTa: "அனுராதபுரம் போதனா வைத்தியசாலை", lat: 8.3270, lon: 80.4137, tz: 5.5),
  PlacePreset(name: "District General Hospital Matara", nameSi: "මාතර මහ රෝහල", nameTa: "மாத்தறை பொது வைத்தியசாலை", lat: 5.9485, lon: 80.5484, tz: 5.5),
  PlacePreset(name: "Provincial General Hospital Ratnapura", nameSi: "රත්නපුර මහ රෝහල", nameTa: "இரத்தினபுரி பொது வைத்தியசாலை", lat: 6.6828, lon: 80.4024, tz: 5.5),
  PlacePreset(name: "Provincial General Hospital Badulla", nameSi: "බදුල්ල මහ රෝහල", nameTa: "பதுளை பொது வைத்தியசாலை", lat: 6.9895, lon: 81.0550, tz: 5.5),
  PlacePreset(name: "Teaching Hospital Batticaloa", nameSi: "මඩකලපුව ශික්ෂණ රෝහල", nameTa: "மட்டக்களப்பு போதனா வைத்தியசாலை", lat: 7.7170, lon: 81.7010, tz: 5.5),
  PlacePreset(name: "District General Hospital Negombo", nameSi: "මීගමුව මහ රෝහල", nameTa: "நீர்கொழும்பு பொது வைத்தியசாலை", lat: 7.2094, lon: 79.8407, tz: 5.5),
  PlacePreset(name: "District General Hospital Gampaha", nameSi: "ගම්පහ මහ රෝහල", nameTa: "கம்பஹா பொது வைத்தியசாலை", lat: 7.0917, lon: 79.9958, tz: 5.5),
  PlacePreset(name: "Base Hospital Trincomalee", nameSi: "ත්‍රිකුණාමළය මූලික රෝහල", nameTa: "திருகோணமலை அடிப்படை வைத்தியசாலை", lat: 8.5674, lon: 81.2334, tz: 5.5),
  PlacePreset(name: "Base Hospital Vavuniya", nameSi: "වවුනියා මූලික රෝහල", nameTa: "வவுனியா அடிப்படை வைத்தியசாலை", lat: 8.7514, lon: 80.4974, tz: 5.5),
  PlacePreset(name: "Teaching Hospital Ampara", nameSi: "අම්පාර ශික්ෂණ රෝහල", nameTa: "அம்பாறை போதனா வைத்தியசாலை", lat: 7.3002, lon: 81.6724, tz: 5.5),
  PlacePreset(name: "District General Hospital Polonnaruwa", nameSi: "පොළොන්නරුව මහ රෝහල", nameTa: "பொலொன்னறுவை பொது வைத்தியசாலை", lat: 7.9403, lon: 81.0188, tz: 5.5),
  PlacePreset(name: "District General Hospital Monaragala", nameSi: "මොනරාගල මහ රෝහල", nameTa: "மொனராகல பொது வைத்தியசாலை", lat: 6.8730, lon: 81.3480, tz: 5.5),
  PlacePreset(name: "District General Hospital Hambantota", nameSi: "හම්බන්තොට මහ රෝහල", nameTa: "ஹம்பாந்தோட்டை பொது வைத்தியசாலை", lat: 6.1241, lon: 81.1185, tz: 5.5),
  PlacePreset(name: "District General Hospital Nuwara Eliya", nameSi: "නුවරඑළිය මහ රෝහල", nameTa: "நுவரெலியா பொது வைத்தியசாலை", lat: 6.9497, lon: 80.7891, tz: 5.5),
  PlacePreset(name: "District General Hospital Kalutara", nameSi: "කළුතර මහ රෝහල", nameTa: "களுத்துறை பொது வைத்தியசாலை", lat: 6.5854, lon: 79.9607, tz: 5.5),
  PlacePreset(name: "District General Hospital Puttalam", nameSi: "පුත්තලම මහ රෝහල", nameTa: "புத்தளம் பொது வைத்தியசாலை", lat: 8.0344, lon: 79.8283, tz: 5.5),
  PlacePreset(name: "District General Hospital Mannar", nameSi: "මන්නාරම මහ රෝහල", nameTa: "மன்னார் பொது வைத்தியசாலை", lat: 8.9767, lon: 79.9044, tz: 5.5),
  PlacePreset(name: "District General Hospital Mullaitivu", nameSi: "මුලතිව් මහ රෝහල", nameTa: "முல்லைத்தீவு பொது வைத்தியசாலை", lat: 9.2671, lon: 80.8142, tz: 5.5),
  PlacePreset(name: "District General Hospital Kilinochchi", nameSi: "කිලිනොච්චි මහ රෝහල", nameTa: "கிளிநொச்சி பொது வைத்தியசாலை", lat: 9.3804, lon: 80.3996, tz: 5.5),
  // ── SRI LANKA – Cities / Towns ─────────────────────────────────────────────
  PlacePreset(name: "Colombo, Sri Lanka", nameSi: "කොළඹ, ශ්‍රී ලංකාව", nameTa: "கொழும்பு, இலங்கை", lat: 6.9271, lon: 79.8612, tz: 5.5),
  PlacePreset(name: "Kandy, Sri Lanka", nameSi: "මහනුවර, ශ්‍රී ලංකාව", nameTa: "கண்டி, இலங்கை", lat: 7.2906, lon: 80.6337, tz: 5.5),
  PlacePreset(name: "Galle, Sri Lanka", nameSi: "ගාල්ල, ශ්‍රී ලංකාව", nameTa: "காலி, இலங்கை", lat: 6.0535, lon: 80.2210, tz: 5.5),
  PlacePreset(name: "Jaffna, Sri Lanka", nameSi: "යාපනය, ශ්‍රී ලංකාව", nameTa: "யாழ்ப்பாணம், இலங்கை", lat: 9.6615, lon: 80.0255, tz: 5.5),
  PlacePreset(name: "Trincomalee, Sri Lanka", nameSi: "ත්‍රිකුණාමළය, ශ්‍රී ලංකාව", nameTa: "திருகோணமலை, இலங்கை", lat: 8.5874, lon: 81.2152, tz: 5.5),
  PlacePreset(name: "Batticaloa, Sri Lanka", nameSi: "මඩකලපුව, ශ්‍රී ලංකාව", nameTa: "மட்டக்களப்பு, இலங்கை", lat: 7.7102, lon: 81.6924, tz: 5.5),
  PlacePreset(name: "Negombo, Sri Lanka", nameSi: "මීගමුව, ශ්‍රී ලංකාව", nameTa: "நீர்கொழும்பு, இலங்கை", lat: 7.2008, lon: 79.8384, tz: 5.5),
  PlacePreset(name: "Anuradhapura, Sri Lanka", nameSi: "අනුරාධපුරය, ශ්‍රී ලංකාව", nameTa: "அனுராதபுரம், இலங்கை", lat: 8.3114, lon: 80.4037, tz: 5.5),
  PlacePreset(name: "Polonnaruwa, Sri Lanka", nameSi: "පොළොන්නරුව, ශ්‍රී ලංකාව", nameTa: "பொலொன்னறுவை, இலங்கை", lat: 7.9397, lon: 81.0005, tz: 5.5),
  PlacePreset(name: "Kurunegala, Sri Lanka", nameSi: "කුරුණෑගල, ශ්‍රී ලංකාව", nameTa: "குருநாகல், இலங்கை", lat: 7.4867, lon: 80.3647, tz: 5.5),
  PlacePreset(name: "Ratnapura, Sri Lanka", nameSi: "රත්නපුරය, ශ්‍රී ලංකාව", nameTa: "இரத்தினபுரி, இலங்கை", lat: 6.6885, lon: 80.3990, tz: 5.5),
  PlacePreset(name: "Badulla, Sri Lanka", nameSi: "බදුල්ල, ශ්‍රී ලංකාව", nameTa: "பதுளை, இலங்கை", lat: 6.9934, lon: 81.0550, tz: 5.5),
  PlacePreset(name: "Matara, Sri Lanka", nameSi: "මාතර, ශ්‍රී ලංකාව", nameTa: "மாத்தறை, இலங்கை", lat: 5.9549, lon: 80.5550, tz: 5.5),
  PlacePreset(name: "Hambantota, Sri Lanka", nameSi: "හම්බන්තොට, ශ්‍රී ලංකාව", nameTa: "ஹம்பாந்தோட்டை, இலங்கை", lat: 6.1241, lon: 81.1185, tz: 5.5),
  PlacePreset(name: "Nuwara Eliya, Sri Lanka", nameSi: "නුවරඑළිය, ශ්‍රී ලංකාව", nameTa: "நுவரெலியா, இலங்கை", lat: 6.9497, lon: 80.7891, tz: 5.5),
  PlacePreset(name: "Vavuniya, Sri Lanka", nameSi: "වවුනියාව, ශ්‍රී ලංකාව", nameTa: "வவுனியா, இலங்கை", lat: 8.7514, lon: 80.4974, tz: 5.5),
  PlacePreset(name: "Ampara, Sri Lanka", nameSi: "අම්පාර, ශ්‍රී ලංකාව", nameTa: "அம்பாறை, இலங்கை", lat: 7.3002, lon: 81.6724, tz: 5.5),
  PlacePreset(name: "Puttalam, Sri Lanka", nameSi: "පුත්තලම, ශ්‍රී ලංකාව", nameTa: "புத்தளம், இலங்கை", lat: 8.0344, lon: 79.8283, tz: 5.5),
  PlacePreset(name: "Kalutara, Sri Lanka", nameSi: "කළුතර, ශ්‍රී ලංකාව", nameTa: "களுத்துறை, இலங்கை", lat: 6.5854, lon: 79.9607, tz: 5.5),
  PlacePreset(name: "Gampaha, Sri Lanka", nameSi: "ගම්පහ, ශ්‍රී ලංකාව", nameTa: "கம்பஹா, இலங்கை", lat: 7.0917, lon: 79.9958, tz: 5.5),
  PlacePreset(name: "Kegalle, Sri Lanka", nameSi: "කෑගල්ල, ශ්‍රී ලංකාව", nameTa: "கேகாலை, இலங்கை", lat: 7.2513, lon: 80.3464, tz: 5.5),
  PlacePreset(name: "Avissawella, Sri Lanka", nameSi: "අවිස්සාවේල්ල, ශ්‍රී ලංකාව", nameTa: "அவிஸ்ஸாவெல்ல, இலங்கை", lat: 6.9478, lon: 80.2117, tz: 5.5),
  PlacePreset(name: "Embilipitiya, Sri Lanka", nameSi: "එඹිලිපිටිය, ශ්‍රී ලංකාව", nameTa: "எம்பிலிபிட்டிய, இலங்கை", lat: 6.3415, lon: 80.8498, tz: 5.5),
  PlacePreset(name: "Weligama, Sri Lanka", nameSi: "වැලිගම, ශ්‍රී ලංකාව", nameTa: "வேலிகம, இலங்கை", lat: 5.9742, lon: 80.4288, tz: 5.5),
  PlacePreset(name: "Dambulla, Sri Lanka", nameSi: "දඹුල්ල, ශ්‍රී ලංකාව", nameTa: "தம்புள்ள, இலங்கை", lat: 7.8675, lon: 80.6519, tz: 5.5),
  PlacePreset(name: "Sigiriya, Sri Lanka", nameSi: "සීගිරිය, ශ්‍රී ලංකාව", nameTa: "சிகிரியா, இலங்கை", lat: 7.9570, lon: 80.7603, tz: 5.5),
  PlacePreset(name: "Hikkaduwa, Sri Lanka", nameSi: "හික්කඩුව, ශ්‍රී ලංකාව", nameTa: "ஹிக்கடுவா, இலங்கை", lat: 6.1395, lon: 80.1057, tz: 5.5),
  PlacePreset(name: "Mirissa, Sri Lanka", nameSi: "මිරිස්ස, ශ්‍රී ලංකාව", nameTa: "மிரிஸ்ஸா, இலங்கை", lat: 5.9455, lon: 80.4595, tz: 5.5),
  PlacePreset(name: "Tangalle, Sri Lanka", nameSi: "තංගල්ල, ශ්‍රී ලංකාව", nameTa: "தங்கல்லை, இலங்கை", lat: 6.0239, lon: 80.7994, tz: 5.5),
  PlacePreset(name: "Chilaw, Sri Lanka", nameSi: "හලාවත, ශ්‍රී ලංකාව", nameTa: "சிலாபம், இலங்கை", lat: 7.5765, lon: 79.7956, tz: 5.5),
  PlacePreset(name: "Kaduwela, Sri Lanka", nameSi: "කඩුවෙල, ශ්‍රී ලංකාව", nameTa: "கடுவெல, இலங்கை", lat: 6.9340, lon: 79.9893, tz: 5.5),
  PlacePreset(name: "Panadura, Sri Lanka", nameSi: "පානදුර, ශ්‍රී ලංකාව", nameTa: "பாணந்துறை, இலங்கை", lat: 6.7127, lon: 79.9036, tz: 5.5),
  PlacePreset(name: "Ja-Ela, Sri Lanka", nameSi: "ජා-ඇල, ශ්‍රී ලංකාව", nameTa: "ஜாலா, இலங்கை", lat: 7.0745, lon: 79.8912, tz: 5.5),
  PlacePreset(name: "Horana, Sri Lanka", nameSi: "හොරණ, ශ්‍රී ලංකාව", nameTa: "ஹொரண, இலங்கை", lat: 6.7158, lon: 80.0609, tz: 5.5),
  PlacePreset(name: "Maharagama, Sri Lanka", nameSi: "මහරගම, ශ්‍රී ලංකාව", nameTa: "மஹரகம, இலங்கை", lat: 6.8482, lon: 79.9263, tz: 5.5),
  PlacePreset(name: "Moratuwa, Sri Lanka", nameSi: "මොරටුව, ශ්‍රී ලංකාව", nameTa: "மொரட்டுவ, இலங்கை", lat: 6.7730, lon: 79.8810, tz: 5.5),
  PlacePreset(name: "Mount Lavinia, Sri Lanka", nameSi: "මවුන්ට් ලවිනියා, ශ්‍රී ලංකාව", nameTa: "மவுண்ட் லவீனியா, இலங்கை", lat: 6.8389, lon: 79.8676, tz: 5.5),

  // ── INDIA – Major Hospitals ────────────────────────────────────────────────
  PlacePreset(name: "🇮🇳 All India Institute of Medical Sciences (AIIMS) New Delhi", nameSi: "AIIMS නව දිල්ලිය, ඉන්දියාව", nameTa: "AIIMS புது டெல்லி, இந்தியா", lat: 28.5672, lon: 77.2100, tz: 5.5),
  PlacePreset(name: "🇮🇳 Apollo Hospital Chennai", nameSi: "Apollo රෝහල - චෙන්නේ, ඉන්දියාව", nameTa: "அப்பல்லோ மருத்துவமனை - சென்னை", lat: 13.0623, lon: 80.2160, tz: 5.5),
  PlacePreset(name: "🇮🇳 Fortis Hospital Bangalore", nameSi: "Fortis රෝහල - බැංගලෝර්", nameTa: "ஃபோர்டிஸ் மருத்துவமனை - பெங்களூரு", lat: 12.9292, lon: 77.6908, tz: 5.5),
  PlacePreset(name: "🇮🇳 KEM Hospital Mumbai", nameSi: "KEM රෝහල - මුම්බේ", nameTa: "KEM மருத்துவமனை - மும்பை", lat: 18.9969, lon: 72.8402, tz: 5.5),
  PlacePreset(name: "🇮🇳 Christian Medical College (CMC) Vellore", nameSi: "CMC රෝහල - වෙල්ලෝරය", nameTa: "CMC மருத்துவக்கல்லூரி - வேலூர்", lat: 12.9154, lon: 79.1324, tz: 5.5),
  PlacePreset(name: "🇮🇳 Jawaharlal Nehru Medical College Aligarh", nameSi: "JNMC රෝහල - Aligarh", nameTa: "ஜவஹர்லால் நேரு மருத்துவக்கல்லூரி", lat: 27.8956, lon: 78.0892, tz: 5.5),
  PlacePreset(name: "🇮🇳 Nizam's Institute of Medical Sciences Hyderabad", nameSi: "NIMS රෝහල - හයිද්‍රාබාද්", nameTa: "நிஸாம் மருத்துவ அறிவியல் நிறுவனம் - ஐதராபாத்", lat: 17.4219, lon: 78.4480, tz: 5.5),
  PlacePreset(name: "🇮🇳 PGI Chandigarh", nameSi: "PGI රෝහල - චණ්ඩිගාර්", nameTa: "PGI சண்டிகர்", lat: 30.7649, lon: 76.7760, tz: 5.5),
  PlacePreset(name: "🇮🇳 Seth GS Medical College Mumbai", nameSi: "GSMC රෝහල - මුම්බේ", nameTa: "GSMC மருத்துவக்கல்லூரி - மும்பை", lat: 18.9980, lon: 72.8373, tz: 5.5),
  PlacePreset(name: "🇮🇳 Safdarjung Hospital New Delhi", nameSi: "Safdarjung රෝහල - නව දිල්ලිය", nameTa: "சஃபர்ஜங் மருத்துவமனை - புது டெல்லி", lat: 28.5679, lon: 77.2026, tz: 5.5),
  // ── INDIA – Cities ─────────────────────────────────────────────────────────
  PlacePreset(name: "🇮🇳 New Delhi, India", nameSi: "නව දිල්ලිය, ඉන්දියාව", nameTa: "புது டெல்லி, இந்தியா", lat: 28.6139, lon: 77.2090, tz: 5.5),
  PlacePreset(name: "🇮🇳 Mumbai, India", nameSi: "මුම්බේ, ඉන්දියාව", nameTa: "மும்பை, இந்தியா", lat: 19.0760, lon: 72.8777, tz: 5.5),
  PlacePreset(name: "🇮🇳 Chennai, India", nameSi: "චෙන්නේ, ඉන්දියාව", nameTa: "சென்னை, இந்தியா", lat: 13.0827, lon: 80.2707, tz: 5.5),
  PlacePreset(name: "🇮🇳 Bangalore, India", nameSi: "බැංගලෝරය, ඉන්දියාව", nameTa: "பெங்களூரு, இந்தியா", lat: 12.9716, lon: 77.5946, tz: 5.5),
  PlacePreset(name: "🇮🇳 Kolkata, India", nameSi: "කොල්කතා, ඉන්දියාව", nameTa: "கொல்கத்தா, இந்தியா", lat: 22.5726, lon: 88.3639, tz: 5.5),
  PlacePreset(name: "🇮🇳 Hyderabad, India", nameSi: "හයිද්‍රාබාද්, ඉන්දියාව", nameTa: "ஐதராபாத்", lat: 17.3850, lon: 78.4867, tz: 5.5),
  PlacePreset(name: "🇮🇳 Pune, India", nameSi: "පූනේ, ඉන්දියාව", nameTa: "புணே, இந்தியா", lat: 18.5204, lon: 73.8567, tz: 5.5),
  PlacePreset(name: "🇮🇳 Ahmedabad, India", nameSi: "අහමදාබාද්, ඉන්දියාව", nameTa: "அகமதாபாத்", lat: 23.0225, lon: 72.5714, tz: 5.5),
  PlacePreset(name: "🇮🇳 Jaipur, India", nameSi: "ජයිපූර්, ඉන්දියාව", nameTa: "ஜெய்ப்பூர்", lat: 26.9124, lon: 75.7873, tz: 5.5),
  PlacePreset(name: "🇮🇳 Lucknow, India", nameSi: "ලක්නෝ, ඉන්දියාව", nameTa: "லக்னோ", lat: 26.8467, lon: 80.9462, tz: 5.5),
  PlacePreset(name: "🇮🇳 Surat, India", nameSi: "සූරත්, ඉන්දියාව", nameTa: "சூரத்", lat: 21.1702, lon: 72.8311, tz: 5.5),
  PlacePreset(name: "🇮🇳 Nagpur, India", nameSi: "නාග්පූර්, ඉන්දියාව", nameTa: "நாக்பூர்", lat: 21.1458, lon: 79.0882, tz: 5.5),
  PlacePreset(name: "🇮🇳 Coimbatore, India", nameSi: "කොයිම්බතූර්, ඉන්දියාව", nameTa: "கோயம்புத்தூர்", lat: 11.0168, lon: 76.9558, tz: 5.5),
  PlacePreset(name: "🇮🇳 Madurai, India", nameSi: "මදුරේ, ඉන්දියාව", nameTa: "மதுரை", lat: 9.9252, lon: 78.1198, tz: 5.5),
  PlacePreset(name: "🇮🇳 Visakhapatnam, India", nameSi: "විශාකාපට්නම, ඉන්දියාව", nameTa: "விசாகப்பட்டினம்", lat: 17.6868, lon: 83.2185, tz: 5.5),
  PlacePreset(name: "🇮🇳 Kochi, India", nameSi: "කොච්චිය, ඉන්දියාව", nameTa: "கொச்சி", lat: 9.9312, lon: 76.2673, tz: 5.5),
  PlacePreset(name: "🇮🇳 Thiruvananthapuram, India", nameSi: "තිරුවනන්තපුරම, ඉන්දියාව", nameTa: "திருவனந்தபுரம்", lat: 8.5241, lon: 76.9366, tz: 5.5),
  PlacePreset(name: "🇮🇳 Varanasi, India", nameSi: "වාරාණාසිය, ඉන්දියාව", nameTa: "வாரணாசி", lat: 25.3176, lon: 82.9739, tz: 5.5),
  PlacePreset(name: "🇮🇳 Amritsar, India", nameSi: "අමෘතසරස්, ඉන්දියාව", nameTa: "அமிர்தசரஸ்", lat: 31.6340, lon: 74.8723, tz: 5.5),

  // ── UK ─────────────────────────────────────────────────────────────────────
  PlacePreset(name: "🇬🇧 London, United Kingdom", nameSi: "ලන්ඩනය, එක්සත් රාජධානිය", nameTa: "லண்டன், யுனைடெட் கிங்டம்", lat: 51.5074, lon: -0.1278, tz: 0.0),
  PlacePreset(name: "🇬🇧 Manchester, UK", nameSi: "මැන්චෙස්ටර්, එ.රා.", nameTa: "மான்செஸ்டர், யூகே", lat: 53.4808, lon: -2.2426, tz: 0.0),
  PlacePreset(name: "🇬🇧 Birmingham, UK", nameSi: "බර්මිංහැම්, එ.රා.", nameTa: "பர்மிங்ஹாம், யூகே", lat: 52.4862, lon: -1.8904, tz: 0.0),
  PlacePreset(name: "🇬🇧 Glasgow, UK", nameSi: "ග්ලාස්ගෝ, සු.රා.", nameTa: "கிளாஸ்கோ, யூகே", lat: 55.8642, lon: -4.2518, tz: 0.0),
  PlacePreset(name: "🇬🇧 St Thomas' Hospital London", nameSi: "St Thomas රෝහල - ලන්ඩනය", nameTa: "செயின்ட் தாமஸ் மருத்துவமனை - லண்டன்", lat: 51.4985, lon: -0.1180, tz: 0.0),
  PlacePreset(name: "🇬🇧 Queen Elizabeth Hospital Birmingham", nameSi: "රාජිනී එලිසබෙත් රෝහල - බර්මිංහැම්", nameTa: "மகாராணி எலிசபெத் மருத்துவமனை - பர்மிங்ஹாம்", lat: 52.4544, lon: -1.9440, tz: 0.0),
  PlacePreset(name: "🇬🇧 Manchester Royal Infirmary", nameSi: "Manchester Royal රෝහල", nameTa: "மான்செஸ்டர் ராயல் மருத்துவமனை", lat: 53.4617, lon: -2.2242, tz: 0.0),

  // ── USA ────────────────────────────────────────────────────────────────────
  PlacePreset(name: "🇺🇸 New York City, USA", nameSi: "නිව් යෝර්ක්, ඇ.එ.ජ.", nameTa: "நியூ யார்க், அமெரிக்கா", lat: 40.7128, lon: -74.0060, tz: -5.0),
  PlacePreset(name: "🇺🇸 Los Angeles, USA", nameSi: "ලොස් ඇන්ජලීස්, ඇ.එ.ජ.", nameTa: "லாஸ் ஏஞ்சல்ஸ், அமெரிக்கா", lat: 34.0522, lon: -118.2437, tz: -8.0),
  PlacePreset(name: "🇺🇸 Chicago, USA", nameSi: "චිකාගෝ, ඇ.එ.ජ.", nameTa: "சிகாகோ, அமெரிக்கா", lat: 41.8781, lon: -87.6298, tz: -6.0),
  PlacePreset(name: "🇺🇸 Houston, USA", nameSi: "හූස්ටන්, ඇ.එ.ජ.", nameTa: "ஹூஸ்டன், அமெரிக்கா", lat: 29.7604, lon: -95.3698, tz: -6.0),
  PlacePreset(name: "🇺🇸 Washington DC, USA", nameSi: "වොෂිංටන් ඩීසී, ඇ.එ.ජ.", nameTa: "வாஷிங்டன் டிசி, அமெரிக்கா", lat: 38.9072, lon: -77.0369, tz: -5.0),
  PlacePreset(name: "🇺🇸 Johns Hopkins Hospital Baltimore", nameSi: "Johns Hopkins රෝහල - Baltimore", nameTa: "ஜான்ஸ் ஹாப்கின்ஸ் மருத்துவமனை", lat: 39.2960, lon: -76.5918, tz: -5.0),
  PlacePreset(name: "🇺🇸 Mayo Clinic Rochester MN", nameSi: "Mayo Clinic රෝහල - Rochester", nameTa: "மேயோ கிளினிக் - ரோசெஸ்டர்", lat: 44.0225, lon: -92.4669, tz: -6.0),
  PlacePreset(name: "🇺🇸 Cleveland Clinic Ohio", nameSi: "Cleveland Clinic - Ohio", nameTa: "கிளீவ்லேண்ட் கிளினிக் - ஒஹியோ", lat: 41.5031, lon: -81.6203, tz: -5.0),
  PlacePreset(name: "🇺🇸 Massachusetts General Hospital Boston", nameSi: "MGH - Boston", nameTa: "மாசச்சூசெட்ஸ் பொது மருத்துவமனை", lat: 42.3630, lon: -71.0686, tz: -5.0),
  PlacePreset(name: "🇺🇸 UCSF Medical Center San Francisco", nameSi: "UCSF - San Francisco", nameTa: "UCSF மருத்துவ மையம்", lat: 37.7627, lon: -122.4580, tz: -8.0),
  PlacePreset(name: "🇺🇸 New York-Presbyterian Hospital", nameSi: "New York-Presbyterian රෝහල", nameTa: "நியூ யார்க்-பிரெஸ்பிட்டேரியன் மருத்துவமனை", lat: 40.7645, lon: -73.9552, tz: -5.0),
  PlacePreset(name: "🇺🇸 Stanford Health Care California", nameSi: "Stanford Health - California", nameTa: "ஸ்டான்ஃபோர்ட் மருத்துவ மையம்", lat: 37.4330, lon: -122.1750, tz: -8.0),
  PlacePreset(name: "🇺🇸 Miami, USA", nameSi: "මියාමි, ඇ.එ.ජ.", nameTa: "மியாமி, அமெரிக்கா", lat: 25.7617, lon: -80.1918, tz: -5.0),
  PlacePreset(name: "🇺🇸 San Francisco, USA", nameSi: "සැන් ෆ්‍රැන්සිස්කෝ, ඇ.එ.ජ.", nameTa: "சான் பிரான்சிஸ்கோ, அமெரிக்கா", lat: 37.7749, lon: -122.4194, tz: -8.0),

  // ── CANADA ─────────────────────────────────────────────────────────────────
  PlacePreset(name: "🇨🇦 Toronto, Canada", nameSi: "ටොරොන්ටෝ, කැනඩාව", nameTa: "டொராண்டோ, கனடா", lat: 43.6532, lon: -79.3832, tz: -5.0),
  PlacePreset(name: "🇨🇦 Vancouver, Canada", nameSi: "වැන්කොවර්, කැනඩාව", nameTa: "வான்கூவர், கனடா", lat: 49.2827, lon: -123.1207, tz: -8.0),
  PlacePreset(name: "🇨🇦 Montreal, Canada", nameSi: "මොන්ට්‍රියල්, කැනඩාව", nameTa: "மாண்ட்ரியல், கனடா", lat: 45.5017, lon: -73.5673, tz: -5.0),
  PlacePreset(name: "🇨🇦 Toronto General Hospital", nameSi: "Toronto General රෝහල", nameTa: "டொராண்டோ ஜெனரல் மருத்துவமனை", lat: 43.6598, lon: -79.3900, tz: -5.0),

  // ── AUSTRALIA ──────────────────────────────────────────────────────────────
  PlacePreset(name: "🇦🇺 Sydney, Australia", nameSi: "සිඩ්නි, ඕස්ට්‍රේලියාව", nameTa: "சிட்னி, ஆஸ்திரேலியா", lat: -33.8688, lon: 151.2093, tz: 10.0),
  PlacePreset(name: "🇦🇺 Melbourne, Australia", nameSi: "මෙල්බෝර්න්, ඕස්ට්‍රේලියාව", nameTa: "மெல்போர்ன், ஆஸ்திரேலியா", lat: -37.8136, lon: 144.9631, tz: 10.0),
  PlacePreset(name: "🇦🇺 Brisbane, Australia", nameSi: "බ්‍රිස්බෙන්, ඕස්ට්‍රේලියාව", nameTa: "பிரிஸ்பேன், ஆஸ்திரேலியா", lat: -27.4698, lon: 153.0251, tz: 10.0),
  PlacePreset(name: "🇦🇺 Perth, Australia", nameSi: "පර්ත්, ඕස්ට්‍රේලියාව", nameTa: "பெர்த், ஆஸ்திரேலியா", lat: -31.9505, lon: 115.8605, tz: 8.0),
  PlacePreset(name: "🇦🇺 Royal Prince Alfred Hospital Sydney", nameSi: "Royal Prince Alfred රෝහල - Sydney", nameTa: "ராயல் பிரின்ஸ் ஆல்ஃபிரெட் மருத்துவமனை", lat: -33.8893, lon: 151.1842, tz: 10.0),
  PlacePreset(name: "🇦🇺 Royal Melbourne Hospital", nameSi: "Royal Melbourne රෝහල", nameTa: "ராயல் மெல்போர்ன் மருத்துவமனை", lat: -37.7993, lon: 144.9553, tz: 10.0),

  // ── NEW ZEALAND ────────────────────────────────────────────────────────────
  PlacePreset(name: "🇳🇿 Auckland, New Zealand", nameSi: "ඕක්ලන්ඩ්, නවසීලන්තය", nameTa: "ஆக்லாந்த், நியூசிலாந்து", lat: -36.8485, lon: 174.7633, tz: 12.0),
  PlacePreset(name: "🇳🇿 Wellington, New Zealand", nameSi: "වෙලිංටන්, නවසීලන්තය", nameTa: "வெலிங்டன், நியூசிலாந்து", lat: -41.2924, lon: 174.7787, tz: 12.0),

  // ── GERMANY ────────────────────────────────────────────────────────────────
  PlacePreset(name: "🇩🇪 Berlin, Germany", nameSi: "බර්ලිනය, ජර්මනිය", nameTa: "பெர்லின், ஜெர்மனி", lat: 52.5200, lon: 13.4050, tz: 1.0),
  PlacePreset(name: "🇩🇪 Munich, Germany", nameSi: "මිනිචය, ජර්මනිය", nameTa: "மியூனிக், ஜெர்மனி", lat: 48.1351, lon: 11.5820, tz: 1.0),
  PlacePreset(name: "🇩🇪 Hamburg, Germany", nameSi: "හැම්බර්ගය, ජර්මනිය", nameTa: "ஹம்பர்க், ஜெர்மனி", lat: 53.5753, lon: 10.0153, tz: 1.0),
  PlacePreset(name: "🇩🇪 Charité Hospital Berlin", nameSi: "Charité රෝහල - බර්ලිනය", nameTa: "சாரிட்டே மருத்துவமனை - பெர்லின்", lat: 52.5262, lon: 13.3774, tz: 1.0),

  // ── FRANCE ─────────────────────────────────────────────────────────────────
  PlacePreset(name: "🇫🇷 Paris, France", nameSi: "පැරීසිය, ප්‍රංශය", nameTa: "பாரிஸ், பிரான்ஸ்", lat: 48.8566, lon: 2.3522, tz: 1.0),
  PlacePreset(name: "🇫🇷 Lyon, France", nameSi: "ලියොන්, ප්‍රංශය", nameTa: "லியான், பிரான்ஸ்", lat: 45.7640, lon: 4.8357, tz: 1.0),
  PlacePreset(name: "🇫🇷 Marseille, France", nameSi: "මාර්සේල්, ප්‍රංශය", nameTa: "மார்செய், பிரான்ஸ்", lat: 43.2965, lon: 5.3698, tz: 1.0),

  // ── ITALY ──────────────────────────────────────────────────────────────────
  PlacePreset(name: "🇮🇹 Rome, Italy", nameSi: "රෝමය, ඉතාලිය", nameTa: "ரோம், இத்தாலி", lat: 41.9028, lon: 12.4964, tz: 1.0),
  PlacePreset(name: "🇮🇹 Milan, Italy", nameSi: "මිලානය, ඉතාලිය", nameTa: "மிலன், இத்தாலி", lat: 45.4654, lon: 9.1859, tz: 1.0),

  // ── SPAIN ──────────────────────────────────────────────────────────────────
  PlacePreset(name: "🇪🇸 Madrid, Spain", nameSi: "මැඩ්‍රිඩ්, ස්පාඤ්ඤය", nameTa: "மேட்ரிட், ஸ்பெயின்", lat: 40.4168, lon: -3.7038, tz: 1.0),
  PlacePreset(name: "🇪🇸 Barcelona, Spain", nameSi: "බාර්සිලෝනා, ස්පාඤ්ඤය", nameTa: "பார்சிலோனா, ஸ்பெயின்", lat: 41.3851, lon: 2.1734, tz: 1.0),

  // ── NETHERLANDS ────────────────────────────────────────────────────────────
  PlacePreset(name: "🇳🇱 Amsterdam, Netherlands", nameSi: "ඇම්ස්ටර්ඩෑම්, නෙදර්ලන්තය", nameTa: "ஆம்ஸ்டர்டாம், நெதர்லாந்து", lat: 52.3676, lon: 4.9041, tz: 1.0),

  // ── SWITZERLAND ────────────────────────────────────────────────────────────
  PlacePreset(name: "🇨🇭 Zurich, Switzerland", nameSi: "සූරිච්, ස්විට්සර්ලන්තය", nameTa: "சூரிக், சுவிட்சர்லாந்து", lat: 47.3769, lon: 8.5417, tz: 1.0),
  PlacePreset(name: "🇨🇭 Geneva, Switzerland", nameSi: "ජිනීවා, ස්විට්සර්ලන්තය", nameTa: "ஜெனீவா, சுவிட்சர்லாந்து", lat: 46.2044, lon: 6.1432, tz: 1.0),

  // ── RUSSIA ─────────────────────────────────────────────────────────────────
  PlacePreset(name: "🇷🇺 Moscow, Russia", nameSi: "මොස්කව්, රුසියාව", nameTa: "மாஸ்கோ, ரஷ்யா", lat: 55.7558, lon: 37.6173, tz: 3.0),
  PlacePreset(name: "🇷🇺 Saint Petersburg, Russia", nameSi: "සේන්ට් පීටර්ස්බර්ග්, රුසියාව", nameTa: "செயின்ட் பீட்டர்ஸ்பர்க்", lat: 59.9311, lon: 30.3609, tz: 3.0),

  // ── UAE ────────────────────────────────────────────────────────────────────
  PlacePreset(name: "🇦🇪 Dubai, UAE", nameSi: "දුබායි, UAE", nameTa: "துபாய், UAE", lat: 25.2048, lon: 55.2708, tz: 4.0),
  PlacePreset(name: "🇦🇪 Abu Dhabi, UAE", nameSi: "අබු ඩාබි, UAE", nameTa: "அபுதாபி, UAE", lat: 24.4539, lon: 54.3773, tz: 4.0),
  PlacePreset(name: "🇦🇪 Rashid Hospital Dubai", nameSi: "Rashid රෝහල - දුබායි", nameTa: "ரஷீத் மருத்துவமனை - துபாய்", lat: 25.2466, lon: 55.3263, tz: 4.0),
  PlacePreset(name: "🇦🇪 Cleveland Clinic Abu Dhabi", nameSi: "Cleveland Clinic - Abu Dhabi", nameTa: "கிளீவ்லேண்ட் கிளினிக் - அபுதாபி", lat: 24.4890, lon: 54.3773, tz: 4.0),

  // ── SAUDI ARABIA ───────────────────────────────────────────────────────────
  PlacePreset(name: "🇸🇦 Riyadh, Saudi Arabia", nameSi: "රියාද්, සවුදි අරාබියාව", nameTa: "ரியாத், சவுதி அரேபியா", lat: 24.7136, lon: 46.6753, tz: 3.0),
  PlacePreset(name: "🇸🇦 Jeddah, Saudi Arabia", nameSi: "ජෙද්දා, සවුදි අරාබියාව", nameTa: "ஜெட்டா, சவுதி அரேபியா", lat: 21.4858, lon: 39.1925, tz: 3.0),
  PlacePreset(name: "🇸🇦 Mecca (Makkah), Saudi Arabia", nameSi: "මක්කාව, සවුදි අරාබියාව", nameTa: "மக்கா, சவுதி அரேபியா", lat: 21.3891, lon: 39.8579, tz: 3.0),
  PlacePreset(name: "🇸🇦 Medina, Saudi Arabia", nameSi: "මදීනාව, සවුදි අරාබියාව", nameTa: "மதீனா, சவுதி அரேபியா", lat: 24.5247, lon: 39.5692, tz: 3.0),

  // ── QATAR ──────────────────────────────────────────────────────────────────
  PlacePreset(name: "🇶🇦 Doha, Qatar", nameSi: "දෝහා, කටාර්", nameTa: "தோஹா, கத்தார்", lat: 25.2854, lon: 51.5310, tz: 3.0),
  PlacePreset(name: "🇶🇦 Hamad General Hospital Doha", nameSi: "Hamad General රෝහල - Doha", nameTa: "ஹமத் ஜெனரல் மருத்துவமனை - தோஹா", lat: 25.3115, lon: 51.4342, tz: 3.0),

  // ── KUWAIT ─────────────────────────────────────────────────────────────────
  PlacePreset(name: "🇰🇼 Kuwait City, Kuwait", nameSi: "කුවේට් නගරය, කුවේට්", nameTa: "குவைத் நகர், குவைத்", lat: 29.3759, lon: 47.9774, tz: 3.0),

  // ── BAHRAIN ────────────────────────────────────────────────────────────────
  PlacePreset(name: "🇧🇭 Manama, Bahrain", nameSi: "මනාමා, බහ්රේනය", nameTa: "மனாமா, பஹ்ரைன்", lat: 26.2235, lon: 50.5876, tz: 3.0),

  // ── OMAN ───────────────────────────────────────────────────────────────────
  PlacePreset(name: "🇴🇲 Muscat, Oman", nameSi: "මස්කට්, ඕමානය", nameTa: "மஸ்கட், ஓமன்", lat: 23.5880, lon: 58.3829, tz: 4.0),
  PlacePreset(name: "🇴🇲 Royal Hospital Muscat", nameSi: "Royal රෝහල - Muscat", nameTa: "ராயல் மருத்துவமனை - மஸ்கட்", lat: 23.6013, lon: 58.5004, tz: 4.0),

  // ── SINGAPORE ──────────────────────────────────────────────────────────────
  PlacePreset(name: "🇸🇬 Singapore", nameSi: "සිංගප්පූරුව", nameTa: "சிங்கப்பூர்", lat: 1.3521, lon: 103.8198, tz: 8.0),
  PlacePreset(name: "🇸🇬 Singapore General Hospital (SGH)", nameSi: "Singapore General රෝහල", nameTa: "சிங்கப்பூர் ஜெனரல் மருத்துவமனை", lat: 1.2800, lon: 103.8352, tz: 8.0),
  PlacePreset(name: "🇸🇬 KK Women's and Children's Hospital Singapore", nameSi: "KKH - Singapore", nameTa: "KK பெண்கள் மற்றும் குழந்தைகள் மருத்துவமனை", lat: 1.3077, lon: 103.8451, tz: 8.0),

  // ── MALAYSIA ───────────────────────────────────────────────────────────────
  PlacePreset(name: "🇲🇾 Kuala Lumpur, Malaysia", nameSi: "කුවාලාලම්පූර්, මැලේසියාව", nameTa: "குவாலாலம்பூர், மலேசியா", lat: 3.1390, lon: 101.6869, tz: 8.0),
  PlacePreset(name: "🇲🇾 Hospital Kuala Lumpur (HKL)", nameSi: "HKL - Kuala Lumpur", nameTa: "குவாலாலம்பூர் மருத்துவமனை", lat: 3.1725, lon: 101.7030, tz: 8.0),
  PlacePreset(name: "🇲🇾 Penang, Malaysia", nameSi: "පෙනාං, මැලේසියාව", nameTa: "பினாங்கு, மலேசியா", lat: 5.4164, lon: 100.3327, tz: 8.0),

  // ── INDONESIA ──────────────────────────────────────────────────────────────
  PlacePreset(name: "🇮🇩 Jakarta, Indonesia", nameSi: "ජකාර්තා, ඉන්දුනේසියාව", nameTa: "ஜகார்த்தா, இந்தோனேசியா", lat: -6.2088, lon: 106.8456, tz: 7.0),
  PlacePreset(name: "🇮🇩 Bali, Indonesia", nameSi: "බාලිය, ඉන්දුනේසියාව", nameTa: "பாலி, இந்தோனேசியா", lat: -8.3405, lon: 115.0920, tz: 8.0),

  // ── THAILAND ───────────────────────────────────────────────────────────────
  PlacePreset(name: "🇹🇭 Bangkok, Thailand", nameSi: "බැංකොක්, තායිලන්තය", nameTa: "பாங்கக், தாய்லாந்து", lat: 13.7563, lon: 100.5018, tz: 7.0),
  PlacePreset(name: "🇹🇭 Bumrungrad International Hospital Bangkok", nameSi: "Bumrungrad රෝහල - Bangkok", nameTa: "பும்ரன்கிராட் மருத்துவமனை - பாங்கக்", lat: 13.7514, lon: 100.5631, tz: 7.0),

  // ── JAPAN ──────────────────────────────────────────────────────────────────
  PlacePreset(name: "🇯🇵 Tokyo, Japan", nameSi: "ටෝකියෝ, ජපානය", nameTa: "டோக்கியோ, ஜப்பான்", lat: 35.6762, lon: 139.6503, tz: 9.0),
  PlacePreset(name: "🇯🇵 Osaka, Japan", nameSi: "ඔසකා, ජපානය", nameTa: "ஒசாகா, ஜப்பான்", lat: 34.6937, lon: 135.5023, tz: 9.0),
  PlacePreset(name: "🇯🇵 Kyoto, Japan", nameSi: "ක්‍යෝතෝ, ජපානය", nameTa: "கியோட்டோ, ஜப்பான்", lat: 35.0116, lon: 135.7681, tz: 9.0),
  PlacePreset(name: "🇯🇵 University of Tokyo Hospital", nameSi: "Tokyo University රෝහල", nameTa: "டோக்கியோ பல்கலைக்கழக மருத்துவமனை", lat: 35.7126, lon: 139.7623, tz: 9.0),

  // ── SOUTH KOREA ────────────────────────────────────────────────────────────
  PlacePreset(name: "🇰🇷 Seoul, South Korea", nameSi: "සෝල්, දකුණු කොරියාව", nameTa: "சியோல், தென் கொரியா", lat: 37.5665, lon: 126.9780, tz: 9.0),
  PlacePreset(name: "🇰🇷 Samsung Medical Center Seoul", nameSi: "Samsung Medical Center - Seoul", nameTa: "சாம்சங் மருத்துவ மையம் - சியோல்", lat: 37.4883, lon: 127.0862, tz: 9.0),

  // ── CHINA ──────────────────────────────────────────────────────────────────
  PlacePreset(name: "🇨🇳 Beijing, China", nameSi: "බීජිං, චීනය", nameTa: "பெய்ஜிங், சீனா", lat: 39.9042, lon: 116.4074, tz: 8.0),
  PlacePreset(name: "🇨🇳 Shanghai, China", nameSi: "ෂැංහායි, චීනය", nameTa: "சாங்காய், சீனா", lat: 31.2304, lon: 121.4737, tz: 8.0),
  PlacePreset(name: "🇨🇳 Guangzhou, China", nameSi: "ගුවාංෂෝ, චීනය", nameTa: "குவாங்சோ, சீனா", lat: 23.1291, lon: 113.2644, tz: 8.0),
  PlacePreset(name: "🇨🇳 Peking Union Medical College Hospital", nameSi: "PUMCH - Beijing", nameTa: "பெய்ஜிங் யூனியன் மருத்துவக்கல்லூரி மருத்துவமனை", lat: 39.9065, lon: 116.4186, tz: 8.0),

  // ── PAKISTAN ───────────────────────────────────────────────────────────────
  PlacePreset(name: "🇵🇰 Karachi, Pakistan", nameSi: "කරාච්චිය, පාකිස්තානය", nameTa: "கராச்சி, பாகிஸ்தான்", lat: 24.8607, lon: 67.0011, tz: 5.0),
  PlacePreset(name: "🇵🇰 Lahore, Pakistan", nameSi: "ලාහෝර්, පාකිස්තානය", nameTa: "லாகூர், பாகிஸ்தான்", lat: 31.5204, lon: 74.3587, tz: 5.0),
  PlacePreset(name: "🇵🇰 Islamabad, Pakistan", nameSi: "ඉස්ලාමාබාද්, පාකිස්තානය", nameTa: "இஸ்லாமாபாத், பாகிஸ்தான்", lat: 33.7294, lon: 73.0931, tz: 5.0),

  // ── BANGLADESH ─────────────────────────────────────────────────────────────
  PlacePreset(name: "🇧🇩 Dhaka, Bangladesh", nameSi: "ඩකා, බංගලාදේශය", nameTa: "டாக்கா, வங்கதேசம்", lat: 23.8103, lon: 90.4125, tz: 6.0),
  PlacePreset(name: "🇧🇩 Dhaka Medical College Hospital", nameSi: "Dhaka Medical College රෝහල", nameTa: "டாக்கா மருத்துவக்கல்லூரி மருத்துவமனை", lat: 23.7265, lon: 90.3866, tz: 6.0),

  // ── NEPAL ──────────────────────────────────────────────────────────────────
  PlacePreset(name: "🇳🇵 Kathmandu, Nepal", nameSi: "කත්මාණ්ඩු, නේපාලය", nameTa: "காத்மாண்டு, நேபாளம்", lat: 27.7172, lon: 85.3240, tz: 5.75),
  PlacePreset(name: "🇳🇵 Tribhuvan University Teaching Hospital Kathmandu", nameSi: "TUTH - Kathmandu", nameTa: "திரிபுவன் பல்கலைக்கழக போதனா மருத்துவமனை", lat: 27.7312, lon: 85.3400, tz: 5.75),

  // ── MYANMAR ────────────────────────────────────────────────────────────────
  PlacePreset(name: "🇲🇲 Yangon, Myanmar", nameSi: "යැංගොන්, මියන්මාරය", nameTa: "யாங்கோன், மியான்மர்", lat: 16.8661, lon: 96.1951, tz: 6.5),

  // ── PHILIPPINES ────────────────────────────────────────────────────────────
  PlacePreset(name: "🇵🇭 Manila, Philippines", nameSi: "මැනිලා, ෆිලිපීනය", nameTa: "மனிலா, பிலிப்பீன்ஸ்", lat: 14.5995, lon: 120.9842, tz: 8.0),
  PlacePreset(name: "🇵🇭 Philippine General Hospital Manila", nameSi: "Philippine General රෝහල - Manila", nameTa: "பிலிப்பைன் ஜெனரல் மருத்துவமனை", lat: 14.5806, lon: 120.9820, tz: 8.0),

  // ── VIETNAM ────────────────────────────────────────────────────────────────
  PlacePreset(name: "🇻🇳 Ho Chi Minh City, Vietnam", nameSi: "හෝ චි මිනි නගරය, වියට්නාමය", nameTa: "ஹோ சி மின் நகரம், வியட்நாம்", lat: 10.8231, lon: 106.6297, tz: 7.0),
  PlacePreset(name: "🇻🇳 Hanoi, Vietnam", nameSi: "හැනෝයි, වියට්නාමය", nameTa: "ஹனோய், வியட்நாம்", lat: 21.0285, lon: 105.8542, tz: 7.0),

  // ── SOUTH AFRICA ───────────────────────────────────────────────────────────
  PlacePreset(name: "🇿🇦 Johannesburg, South Africa", nameSi: "ජොහැනස්බර්ග්, දකුණු අප්‍රිකාව", nameTa: "ஜோகன்னஸ்பர்க், தென் ஆப்பிரிக்கா", lat: -26.2041, lon: 28.0473, tz: 2.0),
  PlacePreset(name: "🇿🇦 Cape Town, South Africa", nameSi: "කේප් ටවුන්, දකුණු අප්‍රිකාව", nameTa: "கேப் டவுன், தென் ஆப்பிரிக்கா", lat: -33.9249, lon: 18.4241, tz: 2.0),
  PlacePreset(name: "🇿🇦 Groote Schuur Hospital Cape Town", nameSi: "Groote Schuur රෝහල - Cape Town", nameTa: "க்ரூட் ஷூர் மருத்துவமனை", lat: -33.9410, lon: 18.4600, tz: 2.0),

  // ── NIGERIA ────────────────────────────────────────────────────────────────
  PlacePreset(name: "🇳🇬 Lagos, Nigeria", nameSi: "ලාගොස්, නයිජීරියාව", nameTa: "லாகோஸ், நைஜீரியா", lat: 6.5244, lon: 3.3792, tz: 1.0),
  PlacePreset(name: "🇳🇬 Lagos University Teaching Hospital (LUTH)", nameSi: "LUTH - Lagos", nameTa: "லாகோஸ் பல்கலைக்கழக போதனா மருத்துவமனை", lat: 6.5173, lon: 3.3570, tz: 1.0),

  // ── KENYA ──────────────────────────────────────────────────────────────────
  PlacePreset(name: "🇰🇪 Nairobi, Kenya", nameSi: "නයිරෝබිය, කෙනියාව", nameTa: "நைரோபி, கென்யா", lat: -1.2921, lon: 36.8219, tz: 3.0),
  PlacePreset(name: "🇰🇪 Kenyatta National Hospital Nairobi", nameSi: "Kenyatta National රෝහල - Nairobi", nameTa: "கென்யாட்டா தேசிய மருத்துவமனை", lat: -1.3003, lon: 36.8061, tz: 3.0),

  // ── ETHIOPIA ───────────────────────────────────────────────────────────────
  PlacePreset(name: "🇪🇹 Addis Ababa, Ethiopia", nameSi: "ඇඩිස් අබාබා, ඉතියෝපියාව", nameTa: "அடிஸ் அபாபா, எத்தியோப்பியா", lat: 9.1450, lon: 40.4897, tz: 3.0),

  // ── EGYPT ──────────────────────────────────────────────────────────────────
  PlacePreset(name: "🇪🇬 Cairo, Egypt", nameSi: "කයිරෝ, ඊජිප්තුව", nameTa: "கெய்ரோ, எகிப்து", lat: 30.0444, lon: 31.2357, tz: 2.0),
  PlacePreset(name: "🇪🇬 Ain Shams University Hospital Cairo", nameSi: "Ain Shams රෝහල - Cairo", nameTa: "ஐன் ஷம்ஸ் பல்கலைக்கழக மருத்துவமனை", lat: 30.0745, lon: 31.2838, tz: 2.0),

  // ── TURKEY ─────────────────────────────────────────────────────────────────
  PlacePreset(name: "🇹🇷 Istanbul, Turkey", nameSi: "ඉස්තාන්බුල්, තුර්කිය", nameTa: "இஸ்தான்புல், துர்க்கி", lat: 41.0082, lon: 28.9784, tz: 3.0),
  PlacePreset(name: "🇹🇷 Ankara, Turkey", nameSi: "අන්කාරා, තුර්කිය", nameTa: "அங்காரா, துர்க்கி", lat: 39.9334, lon: 32.8597, tz: 3.0),
  PlacePreset(name: "🇹🇷 Hacettepe University Hospital Ankara", nameSi: "Hacettepe රෝහල - Ankara", nameTa: "ஹாசெட்டெப்பே பல்கலைக்கழக மருத்துவமனை", lat: 39.9282, lon: 32.8656, tz: 3.0),

  // ── IRAN ───────────────────────────────────────────────────────────────────
  PlacePreset(name: "🇮🇷 Tehran, Iran", nameSi: "ටෙහෙරාන්, ඉරානය", nameTa: "தெஹ்ரான், ஈரான்", lat: 35.6892, lon: 51.3890, tz: 3.5),

  // ── ISRAEL ─────────────────────────────────────────────────────────────────
  PlacePreset(name: "🇮🇱 Tel Aviv, Israel", nameSi: "ටෙල් අවිව්, ඊශ්‍රායලය", nameTa: "தெல் அவீவ், இஸ்ரேல்", lat: 32.0853, lon: 34.7818, tz: 2.0),
  PlacePreset(name: "🇮🇱 Sheba Medical Center Tel Hashomer", nameSi: "Sheba Medical Centre - Tel Hashomer", nameTa: "ஷேபா மருத்துவ மையம் - டெல் ஹஷோமர்", lat: 32.0398, lon: 34.8468, tz: 2.0),

  // ── BRAZIL ─────────────────────────────────────────────────────────────────
  PlacePreset(name: "🇧🇷 São Paulo, Brazil", nameSi: "සාඕ පාවෝලෝ, බ්‍රසීලය", nameTa: "சாவோ பாலோ, பிரேசில்", lat: -23.5505, lon: -46.6333, tz: -3.0),
  PlacePreset(name: "🇧🇷 Rio de Janeiro, Brazil", nameSi: "රියෝ ද ජැනේරෝ, බ්‍රසීලය", nameTa: "ரியோ டி ஜனேரோ, பிரேசில்", lat: -22.9068, lon: -43.1729, tz: -3.0),
  PlacePreset(name: "🇧🇷 Hospital das Clínicas São Paulo (HCFMUSP)", nameSi: "HCFMUSP රෝහල - São Paulo", nameTa: "ஹாஸ்பிட்டல் டாஸ் கிளினிகாஸ் - சாவோ பாலோ", lat: -23.5566, lon: -46.6693, tz: -3.0),

  // ── ARGENTINA ──────────────────────────────────────────────────────────────
  PlacePreset(name: "🇦🇷 Buenos Aires, Argentina", nameSi: "බුවේනස් අයිරිස්, අර්ජන්ටිනාව", nameTa: "புவேனஸ் அயர்ஸ், அர்ஜென்டினா", lat: -34.6037, lon: -58.3816, tz: -3.0),

  // ── MEXICO ─────────────────────────────────────────────────────────────────
  PlacePreset(name: "🇲🇽 Mexico City, Mexico", nameSi: "මෙක්සිකෝ නගරය", nameTa: "மெக்சிகோ நகரம்", lat: 19.4326, lon: -99.1332, tz: -6.0),
  PlacePreset(name: "🇲🇽 Hospital General de Mexico", nameSi: "Hospital General - Mexico City", nameTa: "மெக்சிகோ ஜெனரல் மருத்துவமனை", lat: 19.4078, lon: -99.1562, tz: -6.0),

  // ── SWEDEN ─────────────────────────────────────────────────────────────────
  PlacePreset(name: "🇸🇪 Stockholm, Sweden", nameSi: "ස්ටොක්හෝල්ම්, ස්වීඩනය", nameTa: "ஸ்டாக்ஹோம், ஸ்வீடன்", lat: 59.3293, lon: 18.0686, tz: 1.0),
  PlacePreset(name: "🇸🇪 Karolinska University Hospital Stockholm", nameSi: "Karolinska රෝහල - Stockholm", nameTa: "கரோலின்ஸ்கா பல்கலைக்கழக மருத்துவமனை", lat: 59.3498, lon: 18.0330, tz: 1.0),

  // ── NORWAY ─────────────────────────────────────────────────────────────────
  PlacePreset(name: "🇳🇴 Oslo, Norway", nameSi: "ඔස්ලෝ, නෝර්වේ", nameTa: "ஒஸ்லோ, நோர்வே", lat: 59.9139, lon: 10.7522, tz: 1.0),

  // ── DENMARK ────────────────────────────────────────────────────────────────
  PlacePreset(name: "🇩🇰 Copenhagen, Denmark", nameSi: "කොපන්හේගන්, ඩෙන්මාර්කය", nameTa: "கோபன்ஹேகன், டென்மார்க்", lat: 55.6761, lon: 12.5683, tz: 1.0),

  // ── FINLAND ────────────────────────────────────────────────────────────────
  PlacePreset(name: "🇫🇮 Helsinki, Finland", nameSi: "හෙල්සින්කි, ෆින්ලන්තය", nameTa: "ஹெல்சின்கி, பின்லாந்து", lat: 60.1699, lon: 24.9384, tz: 2.0),

  // ── AUSTRIA ────────────────────────────────────────────────────────────────
  PlacePreset(name: "🇦🇹 Vienna, Austria", nameSi: "වියානාව, ඔස්ට්‍රියාව", nameTa: "வியன்னா, ஆஸ்திரியா", lat: 48.2082, lon: 16.3738, tz: 1.0),
  PlacePreset(name: "🇦🇹 Vienna General Hospital (AKH Wien)", nameSi: "Vienna General රෝහල", nameTa: "வியன்னா ஜெனரல் மருத்துவமனை", lat: 48.2192, lon: 16.3493, tz: 1.0),

  // ── BELGIUM ────────────────────────────────────────────────────────────────
  PlacePreset(name: "🇧🇪 Brussels, Belgium", nameSi: "බ්‍රසල්ස්, බෙල්ජියම", nameTa: "பிரஸ்ஸல்ஸ், பெல்ஜியம்", lat: 50.8503, lon: 4.3517, tz: 1.0),

  // ── PORTUGAL ───────────────────────────────────────────────────────────────
  PlacePreset(name: "🇵🇹 Lisbon, Portugal", nameSi: "ලිස්බන්, පෘතුගාලය", nameTa: "லிஸ்பன், போர்ச்சுக்கல்", lat: 38.7169, lon: -9.1399, tz: 0.0),

  // ── POLAND ─────────────────────────────────────────────────────────────────
  PlacePreset(name: "🇵🇱 Warsaw, Poland", nameSi: "වොර්සෝ, පෝලන්තය", nameTa: "வார்சா, போலந்து", lat: 52.2297, lon: 21.0122, tz: 1.0),

  // ── CZECH REPUBLIC ─────────────────────────────────────────────────────────
  PlacePreset(name: "🇨🇿 Prague, Czech Republic", nameSi: "ප්‍රාග්, චෙක් ජනරජය", nameTa: "பிராக், செக் குடியரசு", lat: 50.0755, lon: 14.4378, tz: 1.0),

  // ── GREECE ─────────────────────────────────────────────────────────────────
  PlacePreset(name: "🇬🇷 Athens, Greece", nameSi: "ඇතන්ස්, ග්‍රීසිය", nameTa: "ஏதென்ஸ், கிரீஸ்", lat: 37.9838, lon: 23.7275, tz: 2.0),

  // ── CANADA – more cities ───────────────────────────────────────────────────
  PlacePreset(name: "🇨🇦 Calgary, Canada", nameSi: "කැල්ගැරී, කැනඩාව", nameTa: "கல்கரி, கனடா", lat: 51.0447, lon: -114.0719, tz: -7.0),
  PlacePreset(name: "🇨🇦 Ottawa, Canada", nameSi: "ඔටාවා, කැනඩාව", nameTa: "ஒட்டாவா, கனடா", lat: 45.4215, lon: -75.6972, tz: -5.0),

  // ── SOUTH AFRICA – more ────────────────────────────────────────────────────
  PlacePreset(name: "🇿🇦 Durban, South Africa", nameSi: "ඩර්බාන්, දකුණු අප්‍රිකාව", nameTa: "டர்பன், தென் ஆப்பிரிக்கா", lat: -29.8587, lon: 31.0218, tz: 2.0),

  // ── PAKISTAN – more ────────────────────────────────────────────────────────
  PlacePreset(name: "🇵🇰 Aga Khan University Hospital Karachi", nameSi: "Aga Khan රෝහල - Karachi", nameTa: "ஆகா கான் பல்கலைக்கழக மருத்துவமனை", lat: 24.8990, lon: 67.0794, tz: 5.0),
  PlacePreset(name: "🇵🇰 Lahore General Hospital", nameSi: "Lahore General රෝහල", nameTa: "லாகூர் ஜெனரல் மருத்துவமனை", lat: 31.5590, lon: 74.3140, tz: 5.0),

  // ── MALDIVES ───────────────────────────────────────────────────────────────
  PlacePreset(name: "🇲🇻 Malé, Maldives", nameSi: "මාලේ, මාල දිවයිනය", nameTa: "மாலே, மாலத்தீவு", lat: 4.1755, lon: 73.5093, tz: 5.0),
  PlacePreset(name: "🇲🇻 Indira Gandhi Memorial Hospital Malé", nameSi: "IGMH - Malé, Maldives", nameTa: "இந்திரா காந்தி நினைவு மருத்துவமனை - மாலே", lat: 4.1748, lon: 73.5086, tz: 5.0),

  // ── BHUTAN ─────────────────────────────────────────────────────────────────
  PlacePreset(name: "🇧🇹 Thimphu, Bhutan", nameSi: "තිම්පූ, භූතානය", nameTa: "திம்பு, பூட்டான்", lat: 27.4728, lon: 89.6390, tz: 6.0),

  // ── CAMBODIA ───────────────────────────────────────────────────────────────
  PlacePreset(name: "🇰🇭 Phnom Penh, Cambodia", nameSi: "ෆ්නොම් පෙන්, කාම්බෝඩියාව", nameTa: "பினோம் பென், கம்போடியா", lat: 11.5564, lon: 104.9282, tz: 7.0),

  // ── LAOS ───────────────────────────────────────────────────────────────────
  PlacePreset(name: "🇱🇦 Vientiane, Laos", nameSi: "වෙන්ටියේන්, ලාඕසය", nameTa: "வியென்டியேன், லாவோஸ்", lat: 17.9757, lon: 102.6331, tz: 7.0),

  // ── MONGOLIA ───────────────────────────────────────────────────────────────
  PlacePreset(name: "🇲🇳 Ulaanbaatar, Mongolia", nameSi: "උලාන්බාතාර්, මොංගෝලියාව", nameTa: "உலன்பாட்டர், மொங்கோலியா", lat: 47.8864, lon: 106.9057, tz: 8.0),

  // ── TAIWAN ─────────────────────────────────────────────────────────────────
  PlacePreset(name: "🇹🇼 Taipei, Taiwan", nameSi: "ටයිපේ, තායිවානය", nameTa: "தைபே, தைவான்", lat: 25.0330, lon: 121.5654, tz: 8.0),
  PlacePreset(name: "🇹🇼 National Taiwan University Hospital Taipei", nameSi: "NTU Hospital - Taipei", nameTa: "தேசிய தைவான் பல்கலைக்கழக மருத்துவமனை", lat: 25.0414, lon: 121.5172, tz: 8.0),

  // ── HONG KONG ──────────────────────────────────────────────────────────────
  PlacePreset(name: "🇭🇰 Hong Kong", nameSi: "හොංකොං", nameTa: "ஹாங்காங்", lat: 22.3193, lon: 114.1694, tz: 8.0),
  PlacePreset(name: "🇭🇰 Queen Mary Hospital Hong Kong", nameSi: "Queen Mary රෝහල - Hong Kong", nameTa: "ராணி மேரி மருத்துவமனை - ஹாங்காங்", lat: 22.2704, lon: 114.1310, tz: 8.0),

  // ── ISRAEL – more ──────────────────────────────────────────────────────────
  PlacePreset(name: "🇮🇱 Jerusalem, Israel", nameSi: "ජෙරුසලෙම්, ඊශ්‍රායලය", nameTa: "ஜெருசலேம், இஸ்ரேல்", lat: 31.7683, lon: 35.2137, tz: 2.0),

  // ── GREECE – more ──────────────────────────────────────────────────────────
  PlacePreset(name: "🇬🇷 Evangelismos Hospital Athens", nameSi: "Evangelismos රෝහල - Athens", nameTa: "ஈவாஞ்சலிஸ்மோஸ் மருத்துவமனை - ஏதென்ஸ்", lat: 37.9752, lon: 23.7408, tz: 2.0),

  // ── USA – more cities ──────────────────────────────────────────────────────
  PlacePreset(name: "🇺🇸 Dallas, USA", nameSi: "ඩලාස්, ඇ.එ.ජ.", nameTa: "டல்லாஸ், அமெரிக்கா", lat: 32.7767, lon: -96.7970, tz: -6.0),
  PlacePreset(name: "🇺🇸 Seattle, USA", nameSi: "සීඇටල්, ඇ.එ.ජ.", nameTa: "சியாட்டில், அமெரிக்கா", lat: 47.6062, lon: -122.3321, tz: -8.0),
  PlacePreset(name: "🇺🇸 Atlanta, USA", nameSi: "ඇට්ලන්ටා, ඇ.එ.ජ.", nameTa: "அட்லாண்டா, அமெரிக்கா", lat: 33.7490, lon: -84.3880, tz: -5.0),
  PlacePreset(name: "🇺🇸 Phoenix, USA", nameSi: "ෆීනික්ස්, ඇ.එ.ජ.", nameTa: "பீனிக்ஸ், அமெரிக்கா", lat: 33.4484, lon: -112.0740, tz: -7.0),

  // ── IRELAND ────────────────────────────────────────────────────────────────
  PlacePreset(name: "🇮🇪 Dublin, Ireland", nameSi: "ඩබ්ලින්, අයර්ලන්තය", nameTa: "டப்லின், அயர்லாந்து", lat: 53.3498, lon: -6.2603, tz: 0.0),
  PlacePreset(name: "🇮🇪 Rotunda Hospital Dublin", nameSi: "Rotunda රෝහල - Dublin", nameTa: "ரோட்டுண்டா மருத்துவமனை - டப்லின்", lat: 53.3534, lon: -6.2616, tz: 0.0),

  // ── SCOTLAND ───────────────────────────────────────────────────────────────
  PlacePreset(name: "🇬🇧 Edinburgh, Scotland", nameSi: "එඩින්බරෝ, ස්කොට්ලන්තය", nameTa: "எடின்பர்க், ஸ்காட்லாந்து", lat: 55.9533, lon: -3.1883, tz: 0.0),

  // ── INDONESIA – more ───────────────────────────────────────────────────────
  PlacePreset(name: "🇮🇩 Surabaya, Indonesia", nameSi: "සූරාබයා, ඉන්දුනේසියාව", nameTa: "சூராபாயா, இந்தோனேசியா", lat: -7.2575, lon: 112.7521, tz: 7.0),
  PlacePreset(name: "🇮🇩 Dr. Soetomo Regional General Hospital Surabaya", nameSi: "Dr. Soetomo රෝහල - Surabaya", nameTa: "டாக்டர் சோட்டோமோ மருத்துவமனை - சூராபாயா", lat: -7.2635, lon: 112.7519, tz: 7.0),
];

class I18n {
  static String t(AppLang lang, String key) {
    return _ui[lang]?[key] ?? _ui[AppLang.en]?[key] ?? key;
  }

  static const Map<AppLang, Map<String, String>> _ui = {
    AppLang.si: {
      'appTitle': 'Echo Lanka Horascop',
      'appSubtitle': 'NASA JPL Horizons ග්‍රහ දත්ත සහ ශ්‍රී ලාංකික වෛදික ජ්‍යෝතිෂ්‍ය විශ්ලේෂණය',
      'loginWelcomeTitle': 'Echo Lanka Horascop වෙත සාදරයෙන් පිළිගනිමු',
      'loginWelcomeDesc': 'NASA JPL ග්‍රහ දත්ත ඇසුරෙන් ඔබේ කේන්දරය බැලීමට සහ Cloud හි සුරැකීමට Google ගිණුමෙන් පිවිසෙන්න.',
      'signInGoogle': 'Google ගිණුමෙන් පිවිසෙන්න',
      'continueGuest': 'ආගන්තුකයෙකු ලෙස පිවිසෙන්න (Guest)',
      'signOut': 'පිටවන්න',
      'birthDetailsTitle': 'උපන් විස්තර ඇතුළත් කරන්න',
      'fullName': 'සම්පූර්ණ නම',
      'dob': 'උපන් දිනය',
      'tob': 'උපන් වේලාව',
      'placeOfBirth': 'උපන් ස්ථානය (රෝහල හෝ නගරය)',
      'placeSearchHint': 'ඉංග්‍රීසි / සිංහල / தமிழ் ෙලස සෙවීම...',
      'latitude': 'අක්ෂාංශ',
      'longitude': 'දේශාංශ',
      'timezone': 'UTC',
      'generateBtn': 'කේන්දරය සාදන්න (NASA JPL)',
      'calculating': 'ගණනය කෙරේ...',
      'savedChartsTitle': 'සුරැකි කේන්දර',
      'noSavedCharts': 'තවම කේන්දර සුරැකී නැත.',
      'saveChartBtn': 'කේන්දරය සුරකින්න',
      'dataSourceJpl': 'NASA JPL Horizons සජීවී දත්ත',
      'dataSourceFallback': 'ඉහළ නිරවද්‍යතා ගණිතමය දත්ත (Offline)',
      'lagnaChartTitle': 'ලග්න කේන්දර සටහන (D-1)',
      'navamsaChartTitle': 'නවාංශක සටහන (D-9)',
      'panchangaTitle': 'පංචාංගය සහ ජන්ම විස්තර',
      'planetsTitle': 'ග්‍රහ පිහිටීම් (නිරයන / සයන)',
      'dashaTitle': 'විංශෝත්තරී මහා දශා සහ අතුරු දශා',
      'yogasTitle': 'විශේෂ ග්‍රහ යෝග සහ දෝෂ පරීක්ෂාව',
      'predictionsTitle': 'සම්පූර්ණ ජීවිත විග්‍රහය සහ පලාපල',
      'colPlanet': 'ග්‍රහයා',
      'colRashi': 'රාශිය',
      'colDegree': 'අංශක (නිරයන)',
      'colTropical': 'සයන',
      'colNakshatra': 'නැකැත / පාදය',
      'colHouse': 'භාවය',
      'colStatus': 'තත්ත්වය',
      'retrograde': 'වක්‍ර (R)',
      'direct': 'ඍජු',
      'exalted': 'උච්ච',
      'debilitated': 'නීච',
      'ownSign': 'ස්වක්ෂේත්‍ර',
      'neutral': 'සම',
      'ascendant': 'ලග්නය',
      'moonSign': 'ජන්ම රාශිය (චන්ද්‍ර)',
      'sunSign': 'සූර්ය රාශිය',
      'nakshatraPada': 'ජන්ම නැකැත හා පාදය',
      'tithi': 'තිථිය',
      'vara': 'දිනය (වාරය)',
      'gana': 'ගණය',
      'yoni': 'යෝනිය',
      'nadi': 'නාඩිය',
      'luckyGem': 'සුබ මැණික',
      'luckyColors': 'සුබ වර්ණ',
      'luckyNumbers': 'සුබ අංක',
      'ayanamsaVal': 'ලාහිරි අයනාංශය',
      'julianDay': 'ජූලියන් දිනය',
      'utcTime': 'UTC වේලාව',
      'currentDasha': 'වර්තමාන මහා දශාව',
      'kujaDosha': 'කුජ දෝෂ පරීක්ෂාව',
      'kujaDoshaYes': 'කුජ දෝෂය පවතී (විවාහ පොරොන්දම් පරීක්ෂාවේදී සැලකිලිමත් වන්න)',
      'kujaDoshaNo': 'කුජ දෝෂය නොමැත',
      'catPersonality': 'පෞරුෂය සහ ලග්න ස්වභාවය',
      'catCareer': 'රැකියාව, ධනය සහ ව්‍යාපාර',
      'catEducation': 'අධ්‍යාපනය සහ බුද්ධිය',
      'catMarriage': 'විවාහය සහ පවුල් ජීවිතය',
      'catHealth': 'සෞඛ්‍යය සහ ආරක්ෂාව',
      'catDasha': 'වර්තමාන දශා සහ අතුරු දශා පලාපල',
      'catForeign': 'විදේශ ගමන්, ඉඩකඩම් සහ ආධ්‍යාත්මික දියුණුව',
      'catRemedies': 'සුබ රත්න, වර්ණ සහ ශාන්තිකර්ම උපදෙස්',
      'savedSuccess': 'කේන්දරය සාර්ථකව සුරකින ලදී!',
      'housePrefix': 'භාවය',
      'chartCenterText': 'ලග්න\nකේන්දරය',
      'navamsaCenterText': 'නවාංශක\nසටහන',
      'tabKendara': 'කේන්දරය (Horoscope)',
      'tabPorondam': 'විවාහ පොරොන්දම් (Porondam)',
      'porondamTitle': 'විවාහ මංගල්‍ය පොරොන්දම් පරීක්ෂාව',
      'groomDetails': 'මනාලයාගේ විස්තර (Groom)',
      'brideDetails': 'මනාලියගේ විස්තර (Bride)',
      'checkPorondamBtn': 'පොරොන්දම් ගැළපීම බලන්න',
      'porondamScore': 'මුළු පොරොන්දම් ලකුණු',
      'rateAppTitle': 'ඇප් එක අගයන්න (Rate Echo Lanka Horascop)',
      'rateThankYou': 'ඔබේ තරු අගය කිරීමට ස්තූතියි!',
      'submitRating': 'අගය කිරීම සුරකින්න',
      'ratingCommentHint': 'ඔබේ අදහස ලියන්න (විකල්ප)...',
      'shareUnlockTitle': 'PDF බාගත කිරීමට මිතුරන් 10 දෙනෙකුට Share කරන්න',
      'shareUnlockDesc': 'කේන්දරය PDF ලෙස ලබාගැනීමට පහත ක්‍රම මගින් අවම වශයෙන් 10 වතාවක් Share කරන්න (WhatsApp 4, Facebook Public Groups 3, TikTok 3 / X / Instagram).',
      'shareWhatsApp': 'WhatsApp Share (4)',
      'shareFacebook': 'Facebook Public Group (3)',
      'shareTikTok': 'TikTok Share (3)',
      'shareX': 'X (Twitter)',
      'shareInstagram': 'Instagram',
      'downloadPdfNow': 'PDF බාගත කරන්න / Print',
      'closeBtn': 'වසන්න',
      'todayRahuKalaya': 'අද දින රාහු කාලය',
      'todaySubhaHora': 'අද දින සුභ හෝරාවන්',
      'todayNakshatra': 'අද නැකැත',
      'dailyLagnaBtn': 'අද දින ලග්න පලාපල බලන්න',
      'dailyLagnaTitle': 'අද දින ලග්න පලාපල (රාශි 12)',
      'tabMuhurtha': 'සුභ මුහුර්ත (නැකැත්)',
      'muhurthaTitle': 'සුභ කටයුතු සඳහා නැකැත් වේලා සැකසීම',
      'eventType': 'සුභ කටයුත්ත තෝරන්න',
      'targetStartDate': 'පරීක්ෂා කරන ආරම්භක දිනය',
      'findMuhurthaBtn': 'සුභ වේලාවන් සොයන්න',
      'bestMuhurthaTimes': 'ඔබේ ජන්ම නැකැතට ගැළපෙන සුභ මුහුර්ත',
      'auspiciousDirection': 'සුභ දිශාව',
      'avoidRahu': 'රාහු කාලය මගහැර සකස් කර ඇත',
      'secAstrology': 'ජ්‍යෝතිෂ්‍ය',
      'secOther': 'අනෙකුත් සේවා',
      'navKendara': 'කේන්දර බැලීම',
      'navThathkala': 'තත්කාල කේන්දරය',
      'navPanchanga': 'පංචාංගය',
      'navGochara': 'ගෝචරය',
      'navDaily': 'දෛනික පලාපල',
      'navPorondam': 'පොරොන්දම්',
      'navMuhurtha': 'සුබ නැකැත්',
      'navYearly': 'වාර්ෂික පලාපල',
      'navLuck': 'අද වාසනාව',
      'navPalmistry': 'හස්ත ශාස්ත්‍ර',
      'navNumerology': 'අංක ශාස්ත්‍රය',
      'navLottery': 'සුභ ලොතරැයි අංක',
      'navGemstone': 'ඔබට සුභ මැණික් ගල',
      'navTarot': 'Tarot Card කියවීම',
      'navChat': '💬 ජ්‍යෝතිෂ් Chat',
    },
    AppLang.en: {
      'appTitle': 'Echo Lanka Horascop',
      'appSubtitle': 'Real-Time NASA JPL Horizons Ephemeris & Sri Lankan Vedic Astrology',
      'loginWelcomeTitle': 'Welcome to Echo Lanka Horascop',
      'loginWelcomeDesc': 'Sign in with your Google account to generate NASA JPL Vedic horoscopes and save them to the cloud.',
      'signInGoogle': 'Sign in with Google',
      'continueGuest': 'Continue as Guest',
      'signOut': 'Sign Out',
      'birthDetailsTitle': 'Enter Birth Details',
      'fullName': 'Full Name',
      'dob': 'Date of Birth',
      'tob': 'Time of Birth',
      'placeOfBirth': 'Place of Birth (Hospital or City)',
      'placeSearchHint': 'Search in English / සිංහල / தமிழ்...',
      'latitude': 'Latitude',
      'longitude': 'Longitude',
      'timezone': 'UTC',
      'generateBtn': 'Generate Horoscope (NASA JPL)',
      'calculating': 'Calculating...',
      'savedChartsTitle': 'Saved Horoscopes',
      'noSavedCharts': 'No saved horoscopes yet.',
      'saveChartBtn': 'Save Horoscope',
      'dataSourceJpl': 'NASA JPL Horizons Live Data',
      'dataSourceFallback': 'High-Precision Analytical Ephemeris (Offline)',
      'lagnaChartTitle': 'Lagna Kundali Chart (D-1)',
      'navamsaChartTitle': 'Navamsa Chart (D-9)',
      'panchangaTitle': 'Panchanga & Birth Attributes',
      'planetsTitle': 'Planetary Positions (Sidereal & Tropical)',
      'dashaTitle': 'Vimshottari Maha Dasha & Antardasha',
      'yogasTitle': 'Planetary Yogas & Dosha Analysis',
      'predictionsTitle': 'Complete Life Interpretation & Predictions',
      'colPlanet': 'Planet',
      'colRashi': 'Rashi (Sign)',
      'colDegree': 'Sidereal Deg',
      'colTropical': 'Tropical',
      'colNakshatra': 'Nakshatra / Pada',
      'colHouse': 'House',
      'colStatus': 'Dignity / Motion',
      'retrograde': 'Retrograde (R)',
      'direct': 'Direct',
      'exalted': 'Exalted',
      'debilitated': 'Debilitated',
      'ownSign': 'Own Sign',
      'neutral': 'Neutral',
      'ascendant': 'Lagna (Ascendant)',
      'moonSign': 'Janma Rashi (Moon)',
      'sunSign': 'Surya Rashi (Sun)',
      'nakshatraPada': 'Janma Nakshatra & Pada',
      'tithi': 'Tithi (Lunar Day)',
      'vara': 'Vara (Weekday)',
      'gana': 'Gana',
      'yoni': 'Yoni',
      'nadi': 'Nadi',
      'luckyGem': 'Lucky Gemstone',
      'luckyColors': 'Lucky Colors',
      'luckyNumbers': 'Lucky Numbers',
      'ayanamsaVal': 'Lahiri Ayanamsa',
      'julianDay': 'Julian Day',
      'utcTime': 'UTC Time',
      'currentDasha': 'Current Maha Dasha',
      'kujaDosha': 'Kuja Dosha (Manglik) Check',
      'kujaDoshaYes': 'Kuja Dosha Present (Consider matching in marriage compatibility)',
      'kujaDoshaNo': 'No Kuja Dosha',
      'catPersonality': 'Personality & Lagna Traits',
      'catCareer': 'Career, Wealth & Prosperity',
      'catEducation': 'Education & Intellect',
      'catMarriage': 'Marriage & Relationships',
      'catHealth': 'Health & Wellbeing',
      'catDasha': 'Current Maha Dasha & Antardasha Forecast',
      'catForeign': 'Foreign Travel, Property & Spiritual Growth',
      'catRemedies': 'Lucky Gemstones, Colors & Vedic Remedies',
      'savedSuccess': 'Horoscope saved successfully!',
      'housePrefix': 'House',
      'chartCenterText': 'Lagna\nKundali',
      'navamsaCenterText': 'Navamsa\nD-9',
      'tabKendara': 'Horoscope (Kendara)',
      'tabPorondam': 'Marriage Porondam',
      'porondamTitle': 'Marriage Compatibility (Porondam & Ashtakoota)',
      'groomDetails': 'Groom Details',
      'brideDetails': 'Bride Details',
      'checkPorondamBtn': 'Check Porondam Compatibility',
      'porondamScore': 'Total Compatibility Score',
      'rateAppTitle': 'Rate Echo Lanka Horascop',
      'rateThankYou': 'Thank you for your 5-star feedback!',
      'submitRating': 'Submit Rating',
      'ratingCommentHint': 'Write a short review (optional)...',
      'shareUnlockTitle': 'Share with 10 People to Unlock PDF Download',
      'shareUnlockDesc': 'To download your 10-page horoscope PDF, please complete 10 shares: WhatsApp (4), Facebook Public Groups (3), TikTok (3), plus X / Instagram.',
      'shareWhatsApp': 'WhatsApp Share (4)',
      'shareFacebook': 'Facebook Public Group (3)',
      'shareTikTok': 'TikTok Share (3)',
      'shareX': 'X (Twitter)',
      'shareInstagram': 'Instagram',
      'downloadPdfNow': 'Download PDF / Print',
      'closeBtn': 'Close',
      'todayRahuKalaya': "Today's Rahu Kalaya",
      'todaySubhaHora': "Today's Subha Hora",
      'todayNakshatra': "Today's Nakshatra",
      'dailyLagnaBtn': "View Today's Lagna Palapala",
      'dailyLagnaTitle': "Today's Daily Horoscope (12 Rashis)",
      'tabMuhurtha': 'Auspicious Times (Nakath)',
      'muhurthaTitle': 'Subha Muhurtha (Auspicious Time) Generator',
      'eventType': 'Select Auspicious Event',
      'targetStartDate': 'Search Start Date',
      'findMuhurthaBtn': 'Find Auspicious Times',
      'bestMuhurthaTimes': 'Recommended Auspicious Muhurtha Windows',
      'auspiciousDirection': 'Auspicious Direction',
      'avoidRahu': 'Rahu Kalaya excluded',
      'secAstrology': 'Astrology',
      'secOther': 'Other Services',
      'navKendara': 'Birth Chart (Kendara)',
      'navThathkala': 'Thathkala Kendraya',
      'navPanchanga': 'Panchangaya',
      'navGochara': 'Gochara Transits',
      'navDaily': 'Daily Horoscope',
      'navPorondam': 'Marriage Porondam',
      'navMuhurtha': 'Subha Nakath',
      'navYearly': 'Yearly Forecast',
      'navLuck': "Today's Luck",
      'navPalmistry': 'Palmistry',
      'navNumerology': 'Numerology',
      'navLottery': 'Lucky Lottery Numbers',
      'navGemstone': 'Lucky Gemstone',
      'navTarot': 'Tarot Card Reading',
      'navChat': '💬 Astrology Chat',
      'appTitle': 'Echo Lanka Horascop',
      'appSubtitle': 'NASA JPL Horizons கிரக தரவு & வேத ஜோதிட ஆய்வு',
      'loginWelcomeTitle': 'Echo Lanka Horascop க்கு வரவேற்கிறோம்',
      'loginWelcomeDesc': 'NASA JPL தரவுகளுடன் உங்கள் ஜாதகத்தைக் கணிக்கவும் சேமிக்கவும் Google கணக்கின் மூலம் உள்நுழையவும்.',
      'signInGoogle': 'Google மூலம் உள்நுழையவும்',
      'continueGuest': 'விருந்தினராகத் தொடரவும் (Guest)',
      'signOut': 'வெளியேறு',
      'birthDetailsTitle': 'பிறப்பு விவரங்களை உள்ளிடவும்',
      'fullName': 'முழு பெயர்',
      'dob': 'பிறந்த திகதி',
      'tob': 'பிறந்த நேரம்',
      'placeOfBirth': 'பிறந்த இடம் (வைத்தியசாலை அல்லது நகரம்)',
      'placeSearchHint': 'தமிழ் / English / සිංහල ෙலස தேடுங்கள்...',
      'latitude': 'அட்சரேகை',
      'longitude': 'தீர்க்கரேகை',
      'timezone': 'UTC',
      'generateBtn': 'ஜாதகம் கணிக்கவும் (NASA JPL)',
      'calculating': 'கணிக்கப்படுகிறது...',
      'savedChartsTitle': 'சேமிக்கப்பட்ட ஜாதகங்கள்',
      'noSavedCharts': 'இன்னும் ஜாதகங்கள் சேமிக்கப்படவில்லை.',
      'saveChartBtn': 'ஜாதகத்தைச் சேமி',
      'dataSourceJpl': 'NASA JPL Horizons நேரடித் தரவு',
      'dataSourceFallback': 'உயர் துல்லிய கணிதத் தரவு (Offline)',
      'lagnaChartTitle': 'லக்ன ராசி சக்கரம் (D-1)',
      'navamsaChartTitle': 'நவாம்ச சக்கரம் (D-9)',
      'panchangaTitle': 'பஞ்சாங்கம் மற்றும் பிறப்பு விவரங்கள்',
      'planetsTitle': 'கிரக நிலைகள் (நிரயன / சயன)',
      'dashaTitle': 'விம்ஷோத்தரி மகா தசை & புத்தி',
      'yogasTitle': 'சிறப்பு யோகங்கள் & தோஷ ஆய்வு',
      'predictionsTitle': 'முழுமையான ஜாதக பலன்கள்',
      'colPlanet': 'கிரகம்',
      'colRashi': 'ராசி',
      'colDegree': 'நிரயன பாகை',
      'colTropical': 'சயன',
      'colNakshatra': 'நட்சத்திரம் / பாதம்',
      'colHouse': 'வீடு',
      'colStatus': 'நிலை',
      'retrograde': 'வக்ரம் (R)',
      'direct': 'நேர்கதி',
      'exalted': 'உச்சம்',
      'debilitated': 'நீசம்',
      'ownSign': 'ஆட்சி',
      'neutral': 'சமம்',
      'ascendant': 'லக்னம்',
      'moonSign': 'ஜென்ம ராசி (சந்திரன்)',
      'sunSign': 'சூரிய ராசி',
      'nakshatraPada': 'நட்சத்திரம் & பாதம்',
      'tithi': 'திதி',
      'vara': 'கிழமை (வாரம்)',
      'gana': 'கணம்',
      'yoni': 'யோனி',
      'nadi': 'நாடி',
      'luckyGem': 'அதிர்ஷ்ட ரத்தினம்',
      'luckyColors': 'அதிர்ஷ்ட நிறங்கள்',
      'luckyNumbers': 'அதிர்ஷ்ட எண்கள்',
      'ayanamsaVal': 'லாஹிரி அயனாம்சம்',
      'julianDay': 'ஜூலியன் நாள்',
      'utcTime': 'UTC நேரம்',
      'currentDasha': 'நடப்பு மகா தசை',
      'kujaDosha': 'செவ்வாய் தோஷ ஆய்வு',
      'kujaDoshaYes': 'செவ்வாய் தோஷம் உள்ளது (திருமணப் பொருத்தத்தில் கவனிக்கவும்)',
      'kujaDoshaNo': 'செவ்வாய் தோஷம் இல்லை',
      'catPersonality': 'ஆளுமை மற்றும் லக்ன இயல்புகள்',
      'catCareer': 'தொழில், செல்வம் மற்றும் வளர்ச்சி',
      'catEducation': 'கல்வி மற்றும் அறிவாற்றல்',
      'catMarriage': 'திருமணம் மற்றும் குடும்ப வாழ்க்கை',
      'catHealth': 'ஆரோக்கியம் மற்றும் நலம்',
      'catDasha': 'நடப்பு மகா தசை & புத்தி பலன்கள்',
      'catForeign': 'வெளிநாட்டுப் பயணம், சொத்து & ஆன்மீகம்',
      'catRemedies': 'அதிர்ஷ்ட ரத்தினம், நிறம் & பரிகாரங்கள்',
      'savedSuccess': 'ஜாதகம் வெற்றிகரமாக சேமிக்கப்பட்டது!',
      'housePrefix': 'வீடு',
      'chartCenterText': 'லக்ன\nசக்கரம்',
      'navamsaCenterText': 'நவாம்ச\nசக்கரம்',
      'tabKendara': 'ஜாதகம் (Horoscope)',
      'tabPorondam': 'திருமணப் பொருத்தம்',
      'porondamTitle': 'திருமணப் பொருத்தம் (Porondam & Ashtakoota)',
      'groomDetails': 'மணமகன் விவரங்கள்',
      'brideDetails': 'மணமகள் விவரங்கள்',
      'checkPorondamBtn': 'பொருத்தம் பார்க்கவும்',
      'porondamScore': 'மொத்த பொருத்த மதிப்பெண்',
      'rateAppTitle': 'செயலியை மதிப்பிடுங்கள்',
      'rateThankYou': 'உங்கள் மதிப்பீட்டிற்கு நன்றி!',
      'submitRating': 'மதிப்பீட்டைச் சேமி',
      'ratingCommentHint': 'உங்கள் கருத்தை எழுதவும் (விருப்பம்)...',
      'shareUnlockTitle': 'PDF பதிவிறக்க 10 பேருக்குப் பகிரவும்',
      'shareUnlockDesc': 'உங்கள் ஜாதக PDF ஐப் பெற 10 முறை பகிரவும்: WhatsApp (4), Facebook Public Groups (3), TikTok (3), X / Instagram.',
      'shareWhatsApp': 'WhatsApp பகிர்வு (4)',
      'shareFacebook': 'Facebook Group (3)',
      'shareTikTok': 'TikTok பகிர்வு (3)',
      'shareX': 'X (Twitter)',
      'shareInstagram': 'Instagram',
      'downloadPdfNow': 'PDF பதிவிறக்கு / Print',
      'closeBtn': 'மூடு',
      'todayRahuKalaya': 'இன்றைய ராகு காலம்',
      'todaySubhaHora': 'இன்றைய சுப ஹோரைகள்',
      'todayNakshatra': 'இன்றைய நட்சத்திரம்',
      'dailyLagnaBtn': 'இன்றைய ராசி பலன் பார்க்கவும்',
      'dailyLagnaTitle': 'இன்றைய ராசி பலன்கள் (12 ராசிகள்)',
      'tabMuhurtha': 'சுப முகூர்த்தம் (நல்ல நேரம்)',
      'muhurthaTitle': 'சுப காரியங்களுக்கான நல்ல நேரம் கணிப்பான்',
      'eventType': 'சுப காரியத்தைத் தேர்ந்தெடுக்கவும்',
      'targetStartDate': 'தேடல் தொடக்கத் திகதி',
      'findMuhurthaBtn': 'நல்ல நேரம் கணிக்கவும்',
      'bestMuhurthaTimes': 'உங்கள் நட்சத்திரத்திற்கு ஏற்ற சுப முகூர்த்தங்கள்',
      'auspiciousDirection': 'சுப திசை',
      'avoidRahu': 'ராகு காலம் தவிர்க்கப்பட்டது',
      'secAstrology': 'ஜோதிடம்',
      'secOther': 'மற்ற சேவைகள்',
      'navKendara': 'ஜாதகம் கணித்தல்',
      'navThathkala': 'தத்கால ஜாதகம்',
      'navPanchanga': 'பஞ்சாங்கம்',
      'navGochara': 'கோசாரம்',
      'navDaily': 'தினசரி ராசி பலன்',
      'navPorondam': 'திருமணப் பொருத்தம்',
      'navMuhurtha': 'சுப முகூர்த்தம்',
      'navYearly': 'ஆண்டுப் பலன்கள்',
      'navLuck': 'இன்றைய அதிர்ஷ்டம்',
      'navPalmistry': 'கைரேகை சாஸ்திரம்',
      'navNumerology': 'எண் கணிதம்',
      'navLottery': 'அதிர்ஷ்ட லாட்டரி எண்கள்',
      'navGemstone': 'அதிர்ஷ்ட ரத்தினம்',
      'navTarot': 'Tarot கார்டு பலன்',
      'navChat': '💬 ஜோதிட Chat',

  static String planetName(AppLang lang, String key) {
    final map = {
      'Lagna': {'si': 'ලග්නය', 'en': 'Lagna', 'ta': 'லக்னம்'},
      'Sun': {'si': 'රවි (සූර්යයා)', 'en': 'Sun (Surya)', 'ta': 'சூரியன்'},
      'Moon': {'si': 'චන්ද්‍රයා (සඳු)', 'en': 'Moon (Chandra)', 'ta': 'சந்திரன்'},
      'Mars': {'si': 'කුජ (අඟහරු)', 'en': 'Mars (Kuja)', 'ta': 'செவ்வாய்'},
      'Mercury': {'si': 'බුධ', 'en': 'Mercury (Budha)', 'ta': 'புதன்'},
      'Jupiter': {'si': 'ගුරු (බ්‍රහස්පති)', 'en': 'Jupiter (Guru)', 'ta': 'வியாழன் (குரு)'},
      'Venus': {'si': 'ශුක්‍ර (සිකුරු)', 'en': 'Venus (Shukra)', 'ta': 'சுக்கிரன்'},
      'Saturn': {'si': 'ශනි (සෙනසුරු)', 'en': 'Saturn (Shani)', 'ta': 'சனி'},
      'Rahu': {'si': 'රාහු', 'en': 'Rahu', 'ta': 'ராகு'},
      'Ketu': {'si': 'කේතු', 'en': 'Ketu', 'ta': 'கேது'},
      'Uranus': {'si': 'යුරේනස්', 'en': 'Uranus', 'ta': 'யுரேனஸ்'},
      'Neptune': {'si': 'නෙප්චූන්', 'en': 'Neptune', 'ta': 'நெப்டியூன்'},
      'Pluto': {'si': 'ප්ලූටෝ', 'en': 'Pluto', 'ta': 'புளூட்டோ'},
    };
    return map[key]?[lang.name] ?? key;
  }

  static String planetAbbr(AppLang lang, String key) {
    final map = {
      'Lagna': {'si': 'ලග්', 'en': 'Asc', 'ta': 'லக்'},
      'Sun': {'si': 'ර', 'en': 'Su', 'ta': 'சூ'},
      'Moon': {'si': 'ච', 'en': 'Mo', 'ta': 'சந்'},
      'Mars': {'si': 'කු', 'en': 'Ma', 'ta': 'செ'},
      'Mercury': {'si': 'බු', 'en': 'Me', 'ta': 'பு'},
      'Jupiter': {'si': 'ගු', 'en': 'Ju', 'ta': 'கு'},
      'Venus': {'si': 'ශු', 'en': 'Ve', 'ta': 'சு'},
      'Saturn': {'si': 'ශ', 'en': 'Sa', 'ta': 'சனி'},
      'Rahu': {'si': 'රා', 'en': 'Ra', 'ta': 'ரா'},
      'Ketu': {'si': 'කේ', 'en': 'Ke', 'ta': 'கே'},
    };
    return map[key]?[lang.name] ?? key;
  }

  static const List<Map<String, String>> rashis = [
    {'si': 'මේෂ', 'en': 'Aries (Mesha)', 'ta': 'மேஷம்', 'lord': 'Mars', 'gemSi': 'රතු කොරල්', 'gemEn': 'Red Coral', 'gemTa': 'பவளம்', 'colSi': 'රතු, තැඹිලි', 'colEn': 'Red, Orange', 'colTa': 'சிவப்பு, ஆரஞ்சு', 'nums': '1, 9'},
    {'si': 'වෘෂභ', 'en': 'Taurus (Vrishabha)', 'ta': 'ரிஷபம்', 'lord': 'Venus', 'gemSi': 'දියමන්ති / සුදු නිල්', 'gemEn': 'Diamond / White Sapphire', 'gemTa': 'வைரம்', 'colSi': 'සුදු, රෝස', 'colEn': 'White, Pink', 'colTa': 'வெள்ளை, இளஞ்சிவப்பு', 'nums': '2, 6'},
    {'si': 'මිථුන', 'en': 'Gemini (Mithuna)', 'ta': 'மிதுனம்', 'lord': 'Mercury', 'gemSi': 'පච්ච මැණික', 'gemEn': 'Emerald', 'gemTa': 'மரகதம்', 'colSi': 'කොළ, කහ', 'colEn': 'Green, Yellow', 'colTa': 'பச்சை, மஞ்சள்', 'nums': '3, 5'},
    {'si': 'කටක', 'en': 'Cancer (Kataka)', 'ta': 'கடகம்', 'lord': 'Moon', 'gemSi': 'මුතු', 'gemEn': 'Pearl', 'gemTa': 'முத்து', 'colSi': 'සුදු, රිදී', 'colEn': 'White, Silver', 'colTa': 'வெள்ளை, வெள்ளி', 'nums': '2, 7'},
    {'si': 'සිංහ', 'en': 'Leo (Simha)', 'ta': 'சிம்மம்', 'lord': 'Sun', 'gemSi': 'පද්මරාග (රතු කැට)', 'gemEn': 'Ruby', 'gemTa': 'மாணிக்கம்', 'colSi': 'රන්වන්, රතු', 'colEn': 'Gold, Crimson', 'colTa': 'தங்கம், சிவப்பு', 'nums': '1, 4'},
    {'si': 'කන්‍යා', 'en': 'Virgo (Kanya)', 'ta': 'கன்னி', 'lord': 'Mercury', 'gemSi': 'පච්ච මැණික', 'gemEn': 'Emerald', 'gemTa': 'மரகதம்', 'colSi': 'කොළ, සුදු', 'colEn': 'Green, White', 'colTa': 'பச்சை, வெள்ளை', 'nums': '5, 6'},
    {'si': 'තුලා', 'en': 'Libra (Tula)', 'ta': 'துலாம்', 'lord': 'Venus', 'gemSi': 'දියමන්ති / සුදු නිල්', 'gemEn': 'Diamond / White Sapphire', 'gemTa': 'வைரம்', 'colSi': 'සුදු, ලා නිල්', 'colEn': 'White, Light Blue', 'colTa': 'வெள்ளை, இளநீலம்', 'nums': '6, 8'},
    {'si': 'වෘශ්චික', 'en': 'Scorpio (Vrishchika)', 'ta': 'விருச்சிகம்', 'lord': 'Mars', 'gemSi': 'රතු කොරල්', 'gemEn': 'Red Coral', 'gemTa': 'பவளம்', 'colSi': 'තද රතු, මෙරූන්', 'colEn': 'Deep Red, Maroon', 'colTa': 'அடர் சிவப்பு', 'nums': '8, 9'},
    {'si': 'ධනු', 'en': 'Sagittarius (Dhanu)', 'ta': 'தனுசு', 'lord': 'Jupiter', 'gemSi': 'පුෂ්පරාග', 'gemEn': 'Yellow Sapphire', 'gemTa': 'புஷ்பராகம்', 'colSi': 'කහ, රන්වන්', 'colEn': 'Yellow, Gold', 'colTa': 'மஞ்சள், தங்கம்', 'nums': '3, 9'},
    {'si': 'මකර', 'en': 'Capricorn (Makara)', 'ta': 'மகரம்', 'lord': 'Saturn', 'gemSi': 'කාක නිල්', 'gemEn': 'Blue Sapphire', 'gemTa': 'நீலக்கல்', 'colSi': 'තද නිල්, කළු', 'colEn': 'Navy Blue, Charcoal', 'colTa': 'கருநீலம், கருப்பு', 'nums': '4, 8'},
    {'si': 'කුම්භ', 'en': 'Aquarius (Kumbha)', 'ta': 'கும்பம்', 'lord': 'Saturn', 'gemSi': 'කාක නිල්', 'gemEn': 'Blue Sapphire', 'gemTa': 'நீலக்கல்', 'colSi': 'නිල්, දම්', 'colEn': 'Blue, Violet', 'colTa': 'நீலம், ஊதா', 'nums': '4, 8'},
    {'si': 'මීන', 'en': 'Pisces (Meena)', 'ta': 'மீனம்', 'lord': 'Jupiter', 'gemSi': 'පුෂ්පරාග', 'gemEn': 'Yellow Sapphire', 'gemTa': 'புஷ்பராகம்', 'colSi': 'කහ, ක්‍රීම්', 'colEn': 'Yellow, Cream', 'colTa': 'மஞ்சள், சந்தனம்', 'nums': '3, 7'},
  ];

  static const List<Map<String, String>> nakshatras = [
    {'si': 'අස්විද', 'en': 'Ashwini', 'ta': 'அசுவினி', 'lord': 'Ketu', 'gana': 'Deva', 'yoni': 'Ashwa (Horse)', 'nadi': 'Adi'},
    {'si': 'බෙරණ', 'en': 'Bharani', 'ta': 'பரணி', 'lord': 'Venus', 'gana': 'Manushya', 'yoni': 'Gaja (Elephant)', 'nadi': 'Madhya'},
    {'si': 'කැති', 'en': 'Krittika', 'ta': 'கார்த்திகை', 'lord': 'Sun', 'gana': 'Rakshasa', 'yoni': 'Mesha (Sheep)', 'nadi': 'Antya'},
    {'si': 'රෙහෙණ', 'en': 'Rohini', 'ta': 'ரோகிணி', 'lord': 'Moon', 'gana': 'Manushya', 'yoni': 'Sarpa (Serpent)', 'nadi': 'Antya'},
    {'si': 'මුවසිරස', 'en': 'Mrigashira', 'ta': 'மிருகசீரிடம்', 'lord': 'Mars', 'gana': 'Deva', 'yoni': 'Sarpa (Serpent)', 'nadi': 'Madhya'},
    {'si': 'අද', 'en': 'Ardra', 'ta': 'திருவாதிரை', 'lord': 'Rahu', 'gana': 'Manushya', 'yoni': 'Shwana (Dog)', 'nadi': 'Adi'},
    {'si': 'පුනාවස', 'en': 'Punarvasu', 'ta': 'புனர்பூசம்', 'lord': 'Jupiter', 'gana': 'Deva', 'yoni': 'Marjara (Cat)', 'nadi': 'Adi'},
    {'si': 'පුෂ', 'en': 'Pushya', 'ta': 'பூசம்', 'lord': 'Saturn', 'gana': 'Deva', 'yoni': 'Mesha (Sheep)', 'nadi': 'Madhya'},
    {'si': 'අස්ලිස', 'en': 'Ashlesha', 'ta': 'ஆயில்யம்', 'lord': 'Mercury', 'gana': 'Rakshasa', 'yoni': 'Marjara (Cat)', 'nadi': 'Antya'},
    {'si': 'මා', 'en': 'Magha', 'ta': 'மகம்', 'lord': 'Ketu', 'gana': 'Rakshasa', 'yoni': 'Mushaka (Rat)', 'nadi': 'Antya'},
    {'si': 'පුවපල්', 'en': 'Purva Phalguni', 'ta': 'பூரம்', 'lord': 'Venus', 'gana': 'Manushya', 'yoni': 'Mushaka (Rat)', 'nadi': 'Madhya'},
    {'si': 'උත්‍රපල්', 'en': 'Uttara Phalguni', 'ta': 'உத்திரம்', 'lord': 'Sun', 'gana': 'Manushya', 'yoni': 'Gau (Cow)', 'nadi': 'Adi'},
    {'si': 'හත', 'en': 'Hasta', 'ta': 'அஸ்தம்', 'lord': 'Moon', 'gana': 'Deva', 'yoni': 'Mahisha (Buffalo)', 'nadi': 'Adi'},
    {'si': 'සිත', 'en': 'Chitra', 'ta': 'சித்திரை', 'lord': 'Mars', 'gana': 'Rakshasa', 'yoni': 'Vyaghra (Tiger)', 'nadi': 'Madhya'},
    {'si': 'සා', 'en': 'Swati', 'ta': 'சுவாதி', 'lord': 'Rahu', 'gana': 'Deva', 'yoni': 'Mahisha (Buffalo)', 'nadi': 'Antya'},
    {'si': 'විසා', 'en': 'Vishakha', 'ta': 'விசாகம்', 'lord': 'Jupiter', 'gana': 'Rakshasa', 'yoni': 'Vyaghra (Tiger)', 'nadi': 'Antya'},
    {'si': 'අනුර', 'en': 'Anuradha', 'ta': 'அனுஷம்', 'lord': 'Saturn', 'gana': 'Deva', 'yoni': 'Mriga (Deer)', 'nadi': 'Madhya'},
    {'si': 'දෙට', 'en': 'Jyeshtha', 'ta': 'கேட்டை', 'lord': 'Mercury', 'gana': 'Rakshasa', 'yoni': 'Mriga (Deer)', 'nadi': 'Adi'},
    {'si': 'මුල', 'en': 'Mula', 'ta': 'மூலம்', 'lord': 'Ketu', 'gana': 'Rakshasa', 'yoni': 'Shwana (Dog)', 'nadi': 'Adi'},
    {'si': 'පුවසල', 'en': 'Purva Ashadha', 'ta': 'பூராடம்', 'lord': 'Venus', 'gana': 'Manushya', 'yoni': 'Vanara (Monkey)', 'nadi': 'Madhya'},
    {'si': 'උත්‍රසල', 'en': 'Uttara Ashadha', 'ta': 'உத்திராடம்', 'lord': 'Sun', 'gana': 'Manushya', 'yoni': 'Nakula (Mongoose)', 'nadi': 'Antya'},
    {'si': 'සුවණ', 'en': 'Shravana', 'ta': 'திருவோணம்', 'lord': 'Moon', 'gana': 'Deva', 'yoni': 'Vanara (Monkey)', 'nadi': 'Antya'},
    {'si': 'දෙනට', 'en': 'Dhanishta', 'ta': 'அவிட்டம்', 'lord': 'Mars', 'gana': 'Rakshasa', 'yoni': 'Simha (Lion)', 'nadi': 'Madhya'},
    {'si': 'සියාවස', 'en': 'Shatabhisha', 'ta': 'சதயம்', 'lord': 'Rahu', 'gana': 'Rakshasa', 'yoni': 'Ashwa (Horse)', 'nadi': 'Adi'},
    {'si': 'පුවපුටුප', 'en': 'Purva Bhadrapada', 'ta': 'பூரட்டாதி', 'lord': 'Jupiter', 'gana': 'Manushya', 'yoni': 'Simha (Lion)', 'nadi': 'Adi'},
    {'si': 'උත්‍රපුටුප', 'en': 'Uttara Bhadrapada', 'ta': 'உத்திரட்டாதி', 'lord': 'Saturn', 'gana': 'Manushya', 'yoni': 'Gau (Cow)', 'nadi': 'Madhya'},
    {'si': 'රේවතී', 'en': 'Revati', 'ta': 'ரேவதி', 'lord': 'Mercury', 'gana': 'Deva', 'yoni': 'Gaja (Elephant)', 'nadi': 'Antya'},
  ];

  static const List<Map<String, String>> varas = [
    {'si': 'ඉරිදා (රවි දින)', 'en': 'Sunday (Ravivara)', 'ta': 'ஞாயிறு'},
    {'si': 'සඳුදා (සෝම දින)', 'en': 'Monday (Somavara)', 'ta': 'திங்கள்'},
    {'si': 'අඟහරුවාදා (කුජ දින)', 'en': 'Tuesday (Mangalavara)', 'ta': 'செவ்வாய்'},
    {'si': 'බදාදා (බුධ දින)', 'en': 'Wednesday (Budhavara)', 'ta': 'புதன்'},
    {'si': 'බ්‍රහස්පතින්දා (ගුරු දින)', 'en': 'Thursday (Guruvara)', 'ta': 'வியாழன்'},
    {'si': 'සිකුරාදා (ශුක්‍ර දින)', 'en': 'Friday (Shukravara)', 'ta': 'வெள்ளி'},
    {'si': 'සනිදා (ශනි දින)', 'en': 'Saturday (Shanivara)', 'ta': 'சனி'},
  ];

  static String gana(AppLang lang, String key) {
    final map = {
      'Deva': {'si': 'දේව ගණය', 'en': 'Deva Gana (Divine)', 'ta': 'தேவ கணம்'},
      'Manushya': {'si': 'මනුෂ්‍ය ගණය', 'en': 'Manushya Gana (Human)', 'ta': 'மனுஷ்ய கணம்'},
      'Rakshasa': {'si': 'රාක්ෂස ගණය', 'en': 'Rakshasa Gana (Fierce)', 'ta': 'ராட்சச கணம்'},
    };
    return map[key]?[lang.name] ?? key;
  }

  static String nadi(AppLang lang, String key) {
    final map = {
      'Adi': {'si': 'ආදි නාඩිය', 'en': 'Adi Nadi', 'ta': 'ஆதி நாடி'},
      'Madhya': {'si': 'මධ්‍ය නාඩිය', 'en': 'Madhya Nadi', 'ta': 'மத்திய நாடி'},
      'Antya': {'si': 'අන්ත්‍ය නාඩිය', 'en': 'Antya Nadi', 'ta': 'அந்த்ய நாடி'},
    };
    return map[key]?[lang.name] ?? key;
  }
}
