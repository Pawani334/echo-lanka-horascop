import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'i18n.dart';

class PlaceSearchField extends StatefulWidget {
  final AppLang lang;
  final String label;
  final TextEditingController placeCtrl;
  final TextEditingController latCtrl;
  final TextEditingController lonCtrl;
  final TextEditingController? tzCtrl;

  const PlaceSearchField({
    super.key,
    required this.lang,
    required this.label,
    required this.placeCtrl,
    required this.latCtrl,
    required this.lonCtrl,
    this.tzCtrl,
  });

  @override
  State<PlaceSearchField> createState() => _PlaceSearchFieldState();
}

class _PlaceSearchFieldState extends State<PlaceSearchField> {
  List<PlacePreset> _suggestions = [];
  bool _searching = false;
  Timer? _debounce;

  @override
  void dispose() {
    _debounce?.cancel();
    super.dispose();
  }

  void _onChanged(String query) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 320), () => _search(query));
  }

  Future<void> _search(String query) async {
    final q = query.trim();
    final qLower = q.toLowerCase();

    final local = sriLankaPlaces
        .where((p) =>
            qLower.isEmpty ||
            p.name.toLowerCase().contains(qLower) ||
            p.nameSi.toLowerCase().contains(qLower) ||
            p.nameTa.toLowerCase().contains(qLower))
        .take(6)
        .toList();

    if (mounted) setState(() => _suggestions = local);
    if (q.length < 2) return;

    if (mounted) setState(() => _searching = true);
    final remote = <PlacePreset>[];

    try {
      final langCode = widget.lang == AppLang.si
          ? 'si,en,ta'
          : widget.lang == AppLang.ta
              ? 'ta,en,si'
              : 'en,si,ta';

      final uri = Uri.https('nominatim.openstreetmap.org', '/search', {
        'q': q,
        'format': 'json',
        'limit': '12',
        'addressdetails': '1',
        'namedetails': '1',
        'accept-language': langCode,
      });

      final resp = await http.get(uri, headers: {
        'User-Agent': 'EchoLankaHorascop/1.0',
        'Accept-Language': langCode,
      }).timeout(const Duration(seconds: 5));

      if (resp.statusCode == 200) {
        final items = jsonDecode(resp.body) as List<dynamic>;
        for (final item in items) {
          final lat = double.tryParse('${item['lat']}') ?? 0.0;
          final lon = double.tryParse('${item['lon']}') ?? 0.0;
          final isSlOrIn = (lat >= 5.5 && lat <= 35.5 && lon >= 68.0 && lon <= 97.5);
          final tz = isSlOrIn ? 5.5 : (lon / 15.0 * 2).round() / 2.0;

          final nd = item['namedetails'] as Map<String, dynamic>?;
          final disp = (item['display_name'] as String?) ?? q;
          final nameEn = (nd?['name:en'] as String?) ?? disp;
          final nameSi = (nd?['name:si'] as String?) != null ? '${nd!['name:si']} ($disp)' : disp;
          final nameTa = (nd?['name:ta'] as String?) != null ? '${nd!['name:ta']} ($disp)' : disp;

          remote.add(PlacePreset(
            name: nameEn == disp ? disp : '$nameEn ($disp)',
            nameSi: nameSi,
            nameTa: nameTa,
            lat: lat,
            lon: lon,
            tz: tz,
          ));
        }
      }
      // Targeted search for hospitals in the entered city/town (e.g., Mahiyangana)
      final hospitalQueries = [
        '$q hospital',
        if (q.contains('මහියංගන') || q.toLowerCase().contains('mahiyang')) 'Mahiyangana hospital Sri Lanka',
      ];
      for (final hq in hospitalQueries) {
        try {
          final hUri = Uri.https('nominatim.openstreetmap.org', '/search', {
            'q': hq,
            'format': 'json',
            'limit': '8',
            'addressdetails': '1',
            'namedetails': '1',
            'accept-language': langCode,
          });
          final hResp = await http.get(hUri, headers: {
            'User-Agent': 'EchoLankaHorascop/1.0',
            'Accept-Language': langCode,
          }).timeout(const Duration(seconds: 4));
          if (hResp.statusCode == 200) {
            final items = jsonDecode(hResp.body) as List<dynamic>;
            for (final item in items) {
              final lat = double.tryParse('${item['lat']}') ?? 0.0;
              final lon = double.tryParse('${item['lon']}') ?? 0.0;
              final isSlOrIn = (lat >= 5.5 && lat <= 35.5 && lon >= 68.0 && lon <= 97.5);
              final tz = isSlOrIn ? 5.5 : (lon / 15.0 * 2).round() / 2.0;
              final disp = (item['display_name'] as String?) ?? hq;
              if (remote.any((r) => r.name == disp)) continue;
              remote.add(PlacePreset(
                name: disp,
                nameSi: disp,
                nameTa: disp,
                lat: lat,
                lon: lon,
                tz: tz,
              ));
            }
          }
        } catch (_) {}
      }
    } catch (_) {}

    // Fallback/supplement with Photon worldwide geocoder if Nominatim returned few results
    if (remote.length < 3) {
      try {
        final pUri = Uri.https('photon.komoot.io', '/api/', {
          'q': q,
          'limit': '8',
        });
        final pResp = await http.get(pUri).timeout(const Duration(seconds: 4));
        if (pResp.statusCode == 200) {
          final data = jsonDecode(pResp.body) as Map<String, dynamic>;
          final feats = (data['features'] as List<dynamic>?) ?? [];
          for (final f in feats) {
            final coords = (f['geometry']?['coordinates'] as List<dynamic>?) ?? [];
            if (coords.length < 2) continue;
            final lon = (coords[0] as num).toDouble();
            final lat = (coords[1] as num).toDouble();
            final props = (f['properties'] as Map<String, dynamic>?) ?? {};
            final parts = [
              props['name'],
              props['city'] ?? props['town'] ?? props['village'],
              props['state'],
              props['country'],
            ].where((e) => e != null && '$e'.trim().isNotEmpty).join(', ');
            if (parts.isEmpty) continue;
            final isSlOrIn = (lat >= 5.5 && lat <= 35.5 && lon >= 68.0 && lon <= 97.5);
            final tz = isSlOrIn ? 5.5 : (lon / 15.0 * 2).round() / 2.0;
            remote.add(PlacePreset(
              name: parts,
              nameSi: parts,
              nameTa: parts,
              lat: lat,
              lon: lon,
              tz: tz,
            ));
          }
        }
      } catch (_) {}
    }

    if (mounted) {
      final combined = [...local, ...remote].take(14).toList();
      if (combined.isNotEmpty) {
        final top = combined.first;
        widget.latCtrl.text = top.lat.toStringAsFixed(4);
        widget.lonCtrl.text = top.lon.toStringAsFixed(4);
        widget.tzCtrl?.text = top.tz.toString();
      }
      setState(() {
        _suggestions = combined;
        _searching = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = widget.lang;
    final hint = l == AppLang.si
        ? 'ලෝකයේ ඕනෑම රෝහලක්, නගරයක්, ගමක්, පන්සලක්, පල්ලියක්, කෝවිලක් සොයන්න...'
        : l == AppLang.ta
            ? 'உலகின் எந்த வைத்தியசாலை, நகரம், கிராமம், கோவில், தேவாலயம் தேடுங்கள்...'
            : 'Search any hospital, city, village, temple, church, kovil worldwide...';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(widget.label, style: const TextStyle(fontSize: 12, color: Color(0xFF94A3B8))),
        const SizedBox(height: 5),
        TextField(
          controller: widget.placeCtrl,
          onChanged: _onChanged,
          onTap: () => _search(widget.placeCtrl.text),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: const TextStyle(fontSize: 11.5, color: Color(0xFF64748B)),
            filled: true,
            fillColor: const Color(0xBF070B19),
            isDense: true,
            suffixIcon: _searching
                ? const Padding(
                    padding: EdgeInsets.all(10),
                    child: SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2)),
                  )
                : (_suggestions.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.close, size: 16),
                        onPressed: () => setState(() => _suggestions = []),
                      )
                    : const Icon(Icons.public, size: 18, color: Color(0xFFF5C451))),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
          ),
        ),
        if (_suggestions.isNotEmpty)
          Container(
            margin: const EdgeInsets.only(top: 4),
            constraints: const BoxConstraints(maxHeight: 220),
            decoration: BoxDecoration(
              color: const Color(0xFF131C3D),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: const Color(0x47F5C451)),
            ),
            child: ListView.builder(
              shrinkWrap: true,
              itemCount: _suggestions.length,
              itemBuilder: (_, idx) {
                final p = _suggestions[idx];
                return ListTile(
                  dense: true,
                  leading: const Icon(Icons.location_on, size: 16, color: Color(0xFFF5C451)),
                  title: Text(p.label(l), style: const TextStyle(fontSize: 12.5)),
                  subtitle: Text(
                    'Lat: ${p.lat.toStringAsFixed(4)}, Lon: ${p.lon.toStringAsFixed(4)} · UTC ${p.tz >= 0 ? "+" : ""}${p.tz}',
                    style: const TextStyle(fontSize: 11, color: Color(0xFF94A3B8)),
                  ),
                  onTap: () {
                    widget.placeCtrl.text = p.label(l);
                    widget.latCtrl.text = p.lat.toStringAsFixed(4);
                    widget.lonCtrl.text = p.lon.toStringAsFixed(4);
                    if (widget.tzCtrl != null) {
                      widget.tzCtrl!.text = p.tz.toString();
                    }
                    setState(() => _suggestions = []);
                  },
                );
              },
            ),
          ),
      ],
    );
  }
}
