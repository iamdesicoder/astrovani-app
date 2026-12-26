import 'dart:math';

/// Generates unique, privacy-preserving public pseudonyms for Astrologers
/// so Users cannot search their real identity on Google/social media and bypass the app.
class PseudonymGenerator {
  static const List<String> _prefixes = [
    'Acharya',
    'Guru',
    'Jyotish',
    'Sage',
    'Mystic',
    'Pandit',
    'Vedic',
  ];

  static const List<String> _celestialNames = [
    'Vedansh',
    'Aarav',
    'Tara',
    'Rudra',
    'Kavya',
    'Aditya',
    'Nitya',
    'Pranav',
    'Devika',
    'Vihaan',
    'Ishaan',
    'Anvi',
    'Reyansh',
    'Surya',
    'Chandra',
    'Meera',
    'Raghav',
    'Shreya',
    'Keshav',
    'Aadhya',
    'Omkar',
    'Aradhya',
    'Shaurya',
    'Saanvi',
  ];

  static String generateUnique(Iterable<String> existingNames) {
    final existingLower = existingNames.map((e) => e.trim().toLowerCase()).toSet();
    final rng = Random();

    for (int attempt = 0; attempt < 60; attempt++) {
      final p = _prefixes[rng.nextInt(_prefixes.length)];
      final n = _celestialNames[rng.nextInt(_celestialNames.length)];
      final candidate = '$p $n';
      if (!existingLower.contains(candidate.toLowerCase())) {
        return candidate;
      }
    }

    // Fallback with unique celestial number if pool is exhausted
    final p = _prefixes[rng.nextInt(_prefixes.length)];
    final n = _celestialNames[rng.nextInt(_celestialNames.length)];
    final suffix = 100 + rng.nextInt(899);
    return '$p $n $suffix';
  }
}
