enum AstrologerStatus { online, busy, offline }

class Astrologer {
  final String id;
  final String name;
  final String bio;
  final List<String> specialties;
  final List<String> languages;
  final int experienceYears;
  final double rating;
  final int totalOrders;
  final double ratePerMin;
  final AstrologerStatus status;
  final String avatarInitials;
  final int accentColorValue;

  const Astrologer({
    required this.id,
    required this.name,
    required this.bio,
    required this.specialties,
    required this.languages,
    required this.experienceYears,
    required this.rating,
    required this.totalOrders,
    required this.ratePerMin,
    required this.status,
    required this.avatarInitials,
    required this.accentColorValue,
  });
}

class BirthProfile {
  final String id;
  final String fullName;
  final String gender;
  final DateTime birthDate;
  final String birthTime; // HH:mm
  final String birthPlace;
  final double latitude;
  final double longitude;

  const BirthProfile({
    required this.id,
    required this.fullName,
    required this.gender,
    required this.birthDate,
    required this.birthTime,
    required this.birthPlace,
    required this.latitude,
    required this.longitude,
  });

  String get summaryLine =>
      '$fullName • ${birthDate.day}/${birthDate.month}/${birthDate.year} at $birthTime • $birthPlace';
}

class CityLocation {
  final String city;
  final String state;
  final double lat;
  final double lng;

  const CityLocation(this.city, this.state, this.lat, this.lng);

  String get label => '$city, $state';
}

class ChatMessage {
  final String id;
  final String senderRole; // 'user', 'astrologer', 'system'
  final String senderName;
  final String text;
  final DateTime timestamp;

  const ChatMessage({
    required this.id,
    required this.senderRole,
    required this.senderName,
    required this.text,
    required this.timestamp,
  });
}

class WalletTransaction {
  final String id;
  final String type; // 'recharge', 'chat_debit', 'gift_debit', 'bonus'
  final double amount;
  final double balanceAfter;
  final String description;
  final DateTime createdAt;

  const WalletTransaction({
    required this.id,
    required this.type,
    required this.amount,
    required this.balanceAfter,
    required this.description,
    required this.createdAt,
  });

  bool get isCredit => type == 'recharge' || type == 'bonus';
}

class LiveSessionItem {
  final String id;
  final String title;
  final Astrologer host;
  final int initialViewers;
  final String topicTag;
  final String streamProvider; // 'agora', 'cloudflare', 'youtube'

  const LiveSessionItem({
    required this.id,
    required this.title,
    required this.host,
    required this.initialViewers,
    required this.topicTag,
    required this.streamProvider,
  });
}

class LiveComment {
  final String id;
  final String senderName;
  final String text;
  final bool isSystem;
  final bool isGift;

  const LiveComment({
    required this.id,
    required this.senderName,
    required this.text,
    this.isSystem = false,
    this.isGift = false,
  });
}

class VirtualGift {
  final String id;
  final String name;
  final String emoji;
  final double priceInr;

  const VirtualGift({
    required this.id,
    required this.name,
    required this.emoji,
    required this.priceInr,
  });
}

class PlanetPosition {
  final String planet;
  final String sign;
  final int house;
  final String degree;
  final String nakshatra;

  const PlanetPosition({
    required this.planet,
    required this.sign,
    required this.house,
    required this.degree,
    required this.nakshatra,
  });
}

class KundliReport {
  final BirthProfile profile;
  final String ascendant;
  final int ascendantSignNumber; // 1 = Aries ... 12 = Pisces
  final String moonSign;
  final String sunSign;
  final String nakshatra;
  final String mangalDosha;
  final String sadeSatiStatus;
  final String currentDasha;
  final Map<int, List<String>> housePlanets; // House 1..12 -> planet abbreviations
  final List<PlanetPosition> planets;

  const KundliReport({
    required this.profile,
    required this.ascendant,
    required this.ascendantSignNumber,
    required this.moonSign,
    required this.sunSign,
    required this.nakshatra,
    required this.mangalDosha,
    required this.sadeSatiStatus,
    required this.currentDasha,
    required this.housePlanets,
    required this.planets,
  });
}

class MatchResult {
  final String boyName;
  final String girlName;
  final double score; // Out of 36
  final String verdict;
  final Map<String, String> kutaBreakdown;

  const MatchResult({
    required this.boyName,
    required this.girlName,
    required this.score,
    required this.verdict,
    required this.kutaBreakdown,
  });
}
