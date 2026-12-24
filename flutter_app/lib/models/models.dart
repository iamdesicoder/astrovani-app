enum UserRole { customer, astrologer, admin }

enum AstrologerStatus { online, busy, offline }

enum KycStatus { pending, approved, rejected }

class UploadedDocument {
  final String docType;
  final String fileName;
  final int sizeBytes;
  final String? localPath;
  final DateTime uploadedAt;
  final bool isLiveCaptured;

  const UploadedDocument({
    required this.docType,
    required this.fileName,
    required this.sizeBytes,
    this.localPath,
    required this.uploadedAt,
    this.isLiveCaptured = false,
  });

  String get readableSize {
    if (sizeBytes < 1024) return '$sizeBytes B';
    if (sizeBytes < 1024 * 1024) {
      return '${(sizeBytes / 1024).toStringAsFixed(1)} KB';
    }
    return '${(sizeBytes / (1024 * 1024)).toStringAsFixed(2)} MB';
  }
}

class AstrologerKycApplication {
  final String id;
  final String fullName;
  final String email;
  final String phone;
  final String bio;
  final List<String> specialties;
  final List<String> languages;
  final int experienceYears;
  final double requestedRatePerMin;

  // KYC & Payout Details
  final String aadhaarNumber;
  final String panNumber;
  final String bankHolderName;
  final String bankAccountNumber;
  final String ifscCode;
  final String upiId;

  // Separated Photos: Uploaded Profile Picture vs Live Captured Photo
  final UploadedDocument? profilePhoto;
  final UploadedDocument? livePhoto;

  // Identity & Qualification Documents
  final List<UploadedDocument> documents;

  final KycStatus status;
  final String adminRemarks;
  final double approvedRatePerMin;
  final double commissionPercent;
  final DateTime submittedAt;
  final DateTime? reviewedAt;

  const AstrologerKycApplication({
    required this.id,
    required this.fullName,
    required this.email,
    required this.phone,
    required this.bio,
    required this.specialties,
    required this.languages,
    required this.experienceYears,
    required this.requestedRatePerMin,
    required this.aadhaarNumber,
    required this.panNumber,
    required this.bankHolderName,
    required this.bankAccountNumber,
    required this.ifscCode,
    required this.upiId,
    this.profilePhoto,
    this.livePhoto,
    required this.documents,
    required this.status,
    this.adminRemarks = '',
    double? approvedRatePerMin,
    this.commissionPercent = 40.0,
    required this.submittedAt,
    this.reviewedAt,
  }) : approvedRatePerMin = approvedRatePerMin ?? requestedRatePerMin;

  String get maskedAadhaar {
    final digits = aadhaarNumber.replaceAll(RegExp(r'\D'), '');
    if (digits.length < 4) return 'XXXX-XXXX-XXXX';
    return 'XXXX-XXXX-${digits.substring(digits.length - 4)}';
  }

  AstrologerKycApplication copyWith({
    KycStatus? status,
    String? adminRemarks,
    double? approvedRatePerMin,
    double? commissionPercent,
    DateTime? reviewedAt,
    UploadedDocument? profilePhoto,
    UploadedDocument? livePhoto,
    List<UploadedDocument>? documents,
  }) {
    return AstrologerKycApplication(
      id: id,
      fullName: fullName,
      email: email,
      phone: phone,
      bio: bio,
      specialties: specialties,
      languages: languages,
      experienceYears: experienceYears,
      requestedRatePerMin: requestedRatePerMin,
      aadhaarNumber: aadhaarNumber,
      panNumber: panNumber,
      bankHolderName: bankHolderName,
      bankAccountNumber: bankAccountNumber,
      ifscCode: ifscCode,
      upiId: upiId,
      profilePhoto: profilePhoto ?? this.profilePhoto,
      livePhoto: livePhoto ?? this.livePhoto,
      documents: documents ?? this.documents,
      status: status ?? this.status,
      adminRemarks: adminRemarks ?? this.adminRemarks,
      approvedRatePerMin: approvedRatePerMin ?? this.approvedRatePerMin,
      commissionPercent: commissionPercent ?? this.commissionPercent,
      submittedAt: submittedAt,
      reviewedAt: reviewedAt ?? this.reviewedAt,
    );
  }
}

class IncomingChatRequest {
  final String id;
  final String customerName;
  final String birthSummary;
  final String questionPreview;
  final double ratePerMin;
  final bool isFreeTrial;
  final DateTime requestedAt;

  const IncomingChatRequest({
    required this.id,
    required this.customerName,
    required this.birthSummary,
    required this.questionPreview,
    required this.ratePerMin,
    required this.isFreeTrial,
    required this.requestedAt,
  });
}

class AstrologerPayoutRequest {
  final String id;
  final String astrologerName;
  final String astrologerEmail;
  final String upiOrBank;
  final double amountInr;
  final String status;
  final DateTime requestedAt;

  const AstrologerPayoutRequest({
    required this.id,
    required this.astrologerName,
    required this.astrologerEmail,
    required this.upiOrBank,
    required this.amountInr,
    required this.status,
    required this.requestedAt,
  });

  AstrologerPayoutRequest copyWith({String? status}) {
    return AstrologerPayoutRequest(
      id: id,
      astrologerName: astrologerName,
      astrologerEmail: astrologerEmail,
      upiOrBank: upiOrBank,
      amountInr: amountInr,
      status: status ?? this.status,
      requestedAt: requestedAt,
    );
  }
}

class Astrologer {
  final String id;
  final String name;
  final String email;
  final String bio;
  final List<String> specialties;
  final List<String> languages;
  final int experienceYears;
  final double rating;
  final int totalOrders;
  final double ratePerMin;
  final double commissionPercent;
  final AstrologerStatus status;
  final bool isVerified;
  final bool isSuspended;
  final String avatarInitials;
  final String? profileImagePath;
  final int accentColorValue;
  final double walletEarnings;

  const Astrologer({
    required this.id,
    required this.name,
    required this.email,
    required this.bio,
    required this.specialties,
    required this.languages,
    required this.experienceYears,
    required this.rating,
    required this.totalOrders,
    required this.ratePerMin,
    this.commissionPercent = 40.0,
    required this.status,
    this.isVerified = true,
    this.isSuspended = false,
    required this.avatarInitials,
    this.profileImagePath,
    required this.accentColorValue,
    this.walletEarnings = 0.0,
  });

  Astrologer copyWith({
    double? ratePerMin,
    double? commissionPercent,
    AstrologerStatus? status,
    bool? isSuspended,
    double? walletEarnings,
    int? totalOrders,
    String? profileImagePath,
  }) {
    return Astrologer(
      id: id,
      name: name,
      email: email,
      bio: bio,
      specialties: specialties,
      languages: languages,
      experienceYears: experienceYears,
      rating: rating,
      totalOrders: totalOrders ?? this.totalOrders,
      ratePerMin: ratePerMin ?? this.ratePerMin,
      commissionPercent: commissionPercent ?? this.commissionPercent,
      status: status ?? this.status,
      isVerified: isVerified,
      isSuspended: isSuspended ?? this.isSuspended,
      avatarInitials: avatarInitials,
      profileImagePath: profileImagePath ?? this.profileImagePath,
      accentColorValue: accentColorValue,
      walletEarnings: walletEarnings ?? this.walletEarnings,
    );
  }
}

class BirthProfile {
  final String id;
  final String fullName;
  final String gender;
  final DateTime birthDate;
  final String birthTime;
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
  final String senderRole;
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
  final String type;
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

  bool get isCredit => type == 'recharge' || type == 'bonus' || type == 'refund';
}

class LiveSessionItem {
  final String id;
  final String title;
  final Astrologer host;
  final int initialViewers;
  final String topicTag;
  final String streamProvider;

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
  final int ascendantSignNumber;
  final String moonSign;
  final String sunSign;
  final String nakshatra;
  final String mangalDosha;
  final String sadeSatiStatus;
  final String currentDasha;
  final Map<int, List<String>> housePlanets;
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
  final double score;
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


class AstroServiceItem {
  final String id;
  final String title;
  final String subtitle;
  final String symbol;
  final String filterCategory; // Matches astrologer specialties or 'Kundli' / 'Matching'

  const AstroServiceItem({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.symbol,
    required this.filterCategory,
  });
}
