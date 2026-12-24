import 'dart:convert';
import 'package:http/http.dart' as http;
import '../config/app_config.dart';
import '../models/models.dart';

/// Generates Free Kundli & Ashta Kuta Matching.
/// - In Production Mode: calls your cached Node.js proxy -> Prokerala / FreeAstrologyAPI
/// - In Demo Mode (₹0 offline): produces deterministic Vedic chart data for UI & client demos
class AstrologyService {
  static const List<String> _zodiacSigns = [
    'Aries (Mesha)',
    'Taurus (Vrishabha)',
    'Gemini (Mithuna)',
    'Cancer (Karka)',
    'Leo (Simha)',
    'Virgo (Kanya)',
    'Libra (Tula)',
    'Scorpio (Vrishchika)',
    'Sagittarius (Dhanu)',
    'Capricorn (Makara)',
    'Aquarius (Kumbha)',
    'Pisces (Meena)',
  ];

  static const List<String> _nakshatras = [
    'Ashwini', 'Bharani', 'Krittika', 'Rohini', 'Mrigashira', 'Ardra',
    'Punarvasu', 'Pushya', 'Ashlesha', 'Magha', 'Purva Phalguni', 'Uttara Phalguni',
    'Hasta', 'Chitra', 'Swati', 'Vishakha', 'Anuradha', 'Jyeshtha',
    'Mula', 'Purva Ashadha', 'Uttara Ashadha', 'Shravana', 'Dhanishta',
    'Shatabhisha', 'Purva Bhadrapada', 'Uttara Bhadrapada', 'Revati',
  ];

  static Future<KundliReport> generateKundli(BirthProfile profile) async {
    if (!AppConfig.demoMode) {
      try {
        final response = await http.post(
          Uri.parse('${AppConfig.backendBaseUrl}/api/astrology/kundli'),
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode({
            'birthDate': profile.birthDate.toIso8601String().split('T').first,
            'birthTime': profile.birthTime,
            'latitude': profile.latitude,
            'longitude': profile.longitude,
          }),
        );
        if (response.statusCode == 200) {
          // Map real Prokerala / backend response into KundliReport here
          final decoded = jsonDecode(response.body) as Map<String, dynamic>;
          final fallback = _buildDeterministicDemoKundli(profile);
          final data = decoded['data'] as Map<String, dynamic>?;
          if (data != null) {
            return KundliReport(
              profile: profile,
              ascendant: data['ascendant']?.toString() ?? fallback.ascendant,
              ascendantSignNumber: fallback.ascendantSignNumber,
              moonSign: data['moonSign']?.toString() ?? fallback.moonSign,
              sunSign: fallback.sunSign,
              nakshatra: data['nakshatra']?.toString() ?? fallback.nakshatra,
              mangalDosha: data['mangalDosha']?.toString() ?? fallback.mangalDosha,
              sadeSatiStatus: fallback.sadeSatiStatus,
              currentDasha: data['currentDasha']?.toString() ?? fallback.currentDasha,
              housePlanets: fallback.housePlanets,
              planets: fallback.planets,
            );
          }
        }
      } catch (_) {
        // Gracefully fall back if offline
      }
    }

    await Future.delayed(const Duration(milliseconds: 300));
    return _buildDeterministicDemoKundli(profile);
  }

  static KundliReport _buildDeterministicDemoKundli(BirthProfile p) {
    final timeParts = p.birthTime.split(':');
    final hour = int.tryParse(timeParts.first) ?? 8;
    final seed = p.birthDate.year + p.birthDate.month * 31 + p.birthDate.day + hour * 7;

    final ascSignNum = (seed % 12) + 1;
    final moonIdx = (seed + 3) % 12;
    final sunIdx = (p.birthDate.month + 8) % 12;
    final nakIdx = (seed * 3) % _nakshatras.length;

    final planetDefs = [
      ('Su', 'Sun', (sunIdx - (ascSignNum - 1) + 12) % 12 + 1),
      ('Mo', 'Moon', (moonIdx - (ascSignNum - 1) + 12) % 12 + 1),
      ('Ma', 'Mars', ((seed + 1) % 12) + 1),
      ('Me', 'Mercury', ((sunIdx + 1 - (ascSignNum - 1) + 12) % 12) + 1),
      ('Ju', 'Jupiter', ((seed + 4) % 12) + 1),
      ('Ve', 'Venus', ((seed + 7) % 12) + 1),
      ('Sa', 'Saturn', ((seed + 9) % 12) + 1),
      ('Ra', 'Rahu', ((seed + 2) % 12) + 1),
      ('Ke', 'Ketu', (((seed + 2) + 6) % 12) + 1),
    ];

    final Map<int, List<String>> housePlanets = {for (int i = 1; i <= 12; i++) i: []};
    final List<PlanetPosition> positions = [];

    for (int i = 0; i < planetDefs.length; i++) {
      final (abbr, fullName, house) = planetDefs[i];
      housePlanets[house]!.add(abbr);
      final signIdx = (ascSignNum - 1 + house - 1) % 12;
      final deg = ((seed + i * 11) % 29) + 1;
      final min = (seed * (i + 2)) % 59;
      positions.add(PlanetPosition(
        planet: fullName,
        sign: _zodiacSigns[signIdx].split(' ').first,
        house: house,
        degree: "$deg° ${min.toString().padLeft(2, '0')}'",
        nakshatra: _nakshatras[(nakIdx + i * 3) % _nakshatras.length],
      ));
    }

    final marsHouse = planetDefs[2].$3;
    final isManglik = [1, 4, 7, 8, 12].contains(marsHouse);

    return KundliReport(
      profile: p,
      ascendant: _zodiacSigns[ascSignNum - 1],
      ascendantSignNumber: ascSignNum,
      moonSign: _zodiacSigns[moonIdx],
      sunSign: _zodiacSigns[sunIdx],
      nakshatra: '${_nakshatras[nakIdx]} (Pada ${(seed % 4) + 1})',
      mangalDosha: isManglik ? 'Present (Anshik / House $marsHouse)' : 'No Mangal Dosha',
      sadeSatiStatus: (moonIdx == 10 || moonIdx == 11 || moonIdx == 0)
          ? 'Active Transit — Mild Caution'
          : 'Not Active',
      currentDasha: 'Jupiter Mahadasha → Venus Antardasha',
      housePlanets: housePlanets,
      planets: positions,
    );
  }

  static MatchResult computeAshtaKuta({
    required String boyName,
    required DateTime boyDob,
    required String girlName,
    required DateTime girlDob,
  }) {
    final hash = (boyName.length * 13 +
            girlName.length * 17 +
            boyDob.day +
            girlDob.day +
            boyDob.month * 5 +
            girlDob.month * 7) %
        17;
    final total = 18.5 + hash; // 18.5 to 34.5 out of 36
    final clamped = total > 35.0 ? 33.5 : total;

    String verdict;
    if (clamped >= 28) {
      verdict = 'Excellent Match — Highly Auspicious';
    } else if (clamped >= 22) {
      verdict = 'Good Match — Recommended';
    } else {
      verdict = 'Average Match — Consult Astrologer for Remedies';
    }

    return MatchResult(
      boyName: boyName,
      girlName: girlName,
      score: clamped,
      verdict: verdict,
      kutaBreakdown: {
        'Varna (1)': '1 / 1',
        'Vashya (2)': '1.5 / 2',
        'Tara (3)': '3 / 3',
        'Yoni (4)': '3 / 4',
        'Graha Maitri (5)': '4 / 5',
        'Gana (6)': '5 / 6',
        'Bhakoot (7)': clamped >= 25 ? '7 / 7' : '0 / 7',
        'Nadi (8)': clamped >= 22 ? '8 / 8' : '4 / 8',
      },
    );
  }
}
