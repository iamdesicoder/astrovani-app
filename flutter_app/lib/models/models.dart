enum UserRole { customer, astrologer, admin }

enum AstrologerStatus { online, busy, offline }

enum KycStatus { pending, approved, rejected }

enum SessionChannel { chat, call, videoCall }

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

  final String govtIdNumber;
  final String panNumber;
  final String bankHolderName;
  final String bankAccountNumber;
  final String ifscCode;
  final String upiId;

  final UploadedDocument? profilePhoto;
  final UploadedDocument? livePhoto;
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
    required this.govtIdNumber,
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

  String get maskedGovtId {
    final cleaned = govtIdNumber.trim();
    if (cleaned.length <= 4) return 'ID-ON-FILE';
    return '****-${cleaned.substring(cleaned.length - 4)}';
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
      govtIdNumber: govtIdNumber,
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

class PerformanceMetrics {
  final int todayTotalSessions;
  final int todayMissedSessions;
  final double todayRevenueLoss;
  final int todayMissedCalls;
  final int todayMissedChats;
  final int todayUserCount;
  final int todayRepeatLoyalUsers;
  final int todayLoyalConverted;
  final int totalLoyalUsers;

  final int availMinsToday;
  final int availMins7d;
  final int availMins30d;
  final int busyMinsToday;
  final int busyMins7d;
  final int busyMins30d;

  final double loyalConversionPct;
  final int premiumTotalUsers;
  final int premiumLoyalUsers;
  final int premiumLoyalLevel;

  final double avgChatRating;
  final double avgCallRating;
  final double busyCallPercentage;
  final double last30DaysEarnings;
  final int avgUserDurationPct;
  final String currentTier;

  const PerformanceMetrics({
    this.todayTotalSessions = 1,
    this.todayMissedSessions = 0,
    this.todayRevenueLoss = 0,
    this.todayMissedCalls = 0,
    this.todayMissedChats = 0,
    this.todayUserCount = 1,
    this.todayRepeatLoyalUsers = 0,
    this.todayLoyalConverted = 1,
    this.totalLoyalUsers = 1,
    this.availMinsToday = 0,
    this.availMins7d = 268,
    this.availMins30d = 353,
    this.busyMinsToday = 58,
    this.busyMins7d = 36,
    this.busyMins30d = 51,
    this.loyalConversionPct = 22.0,
    this.premiumTotalUsers = 500,
    this.premiumLoyalUsers = 110,
    this.premiumLoyalLevel = 2,
    this.avgChatRating = 4.50,
    this.avgCallRating = 4.79,
    this.busyCallPercentage = 52.71,
    this.last30DaysEarnings = 8952.20,
    this.avgUserDurationPct = 55,
    this.currentTier = 'Rising Star',
  });

  PerformanceMetrics copyWith({
    int? todayTotalSessions,
    int? todayMissedSessions,
    double? todayRevenueLoss,
    int? todayMissedCalls,
    int? todayMissedChats,
    int? todayUserCount,
    int? availMinsToday,
    int? busyMinsToday,
    double? last30DaysEarnings,
  }) {
    return PerformanceMetrics(
      todayTotalSessions: todayTotalSessions ?? this.todayTotalSessions,
      todayMissedSessions: todayMissedSessions ?? this.todayMissedSessions,
      todayRevenueLoss: todayRevenueLoss ?? this.todayRevenueLoss,
      todayMissedCalls: todayMissedCalls ?? this.todayMissedCalls,
      todayMissedChats: todayMissedChats ?? this.todayMissedChats,
      todayUserCount: todayUserCount ?? this.todayUserCount,
      todayRepeatLoyalUsers: todayRepeatLoyalUsers,
      todayLoyalConverted: todayLoyalConverted,
      totalLoyalUsers: totalLoyalUsers,
      availMinsToday: availMinsToday ?? this.availMinsToday,
      availMins7d: availMins7d,
      availMins30d: availMins30d,
      busyMinsToday: busyMinsToday ?? this.busyMinsToday,
      busyMins7d: busyMins7d,
      busyMins30d: busyMins30d,
      loyalConversionPct: loyalConversionPct,
      premiumTotalUsers: premiumTotalUsers,
      premiumLoyalUsers: premiumLoyalUsers,
      premiumLoyalLevel: premiumLoyalLevel,
      avgChatRating: avgChatRating,
      avgCallRating: avgCallRating,
      busyCallPercentage: busyCallPercentage,
      last30DaysEarnings: last30DaysEarnings ?? this.last30DaysEarnings,
      avgUserDurationPct: avgUserDurationPct,
      currentTier: currentTier,
    );
  }
}

class Astrologer {
  final String id;
  final String partnerCode;
  final String name;
  final String email;
  final String bio;
  final List<String> specialties;
  final List<String> languages;
  final int experienceYears;
  final double rating;
  final int totalOrders;
  final double ratePerMin;
  final double callRatePerMin;
  final double videoRatePerMin;
  final double commissionPercent;
  final AstrologerStatus status;
  final bool isVerified;
  final bool isSuspended;
  final String avatarInitials;
  final String? profileImagePath;
  final int accentColorValue;
  final double walletEarnings;

  final bool chatEnabled;
  final bool callEnabled;
  final bool videoCallEnabled;
  final String chatLastChanged;
  final String callLastChanged;
  final String videoLastChanged;
  final bool po5OfferEnabled;
  final bool quickDndEnabled;
  final String restStartTime;
  final String restEndTime;
  final bool autoBoostChat;
  final bool autoBoostCall;
  final String? videoIntroName;
  final bool monthlyEarningAcknowledged;
  final double monthlyEarningAmount;
  final String monthlyEarningLabel;
  final String preferredUiLanguage;
  final PerformanceMetrics performance;

  const Astrologer({
    required this.id,
    this.partnerCode = '14731',
    required this.name,
    required this.email,
    required this.bio,
    required this.specialties,
    required this.languages,
    required this.experienceYears,
    required this.rating,
    required this.totalOrders,
    required this.ratePerMin,
    double? callRatePerMin,
    double? videoRatePerMin,
    this.commissionPercent = 40.0,
    required this.status,
    this.isVerified = true,
    this.isSuspended = false,
    required this.avatarInitials,
    this.profileImagePath,
    required this.accentColorValue,
    this.walletEarnings = 0.0,
    this.chatEnabled = true,
    this.callEnabled = true,
    this.videoCallEnabled = true,
    this.chatLastChanged = '25 Dec, 07:17 PM',
    this.callLastChanged = '24 Dec, 11:01 PM',
    this.videoLastChanged = '24 Dec, 11:01 PM',
    this.po5OfferEnabled = true,
    this.quickDndEnabled = false,
    this.restStartTime = '12:15 AM',
    this.restEndTime = '07:00 AM',
    this.autoBoostChat = true,
    this.autoBoostCall = true,
    this.videoIntroName,
    this.monthlyEarningAcknowledged = false,
    this.monthlyEarningAmount = 9132.2,
    this.monthlyEarningLabel = 'NOVEMBER Earning',
    this.preferredUiLanguage = 'English',
    this.performance = const PerformanceMetrics(),
  })  : callRatePerMin = callRatePerMin ?? ratePerMin,
        videoRatePerMin = videoRatePerMin ?? ratePerMin;

  bool get isAnyChannelOnline =>
      !quickDndEnabled && (chatEnabled || callEnabled || videoCallEnabled);

  bool get isBoosted => autoBoostChat || autoBoostCall;

  AstrologerStatus get effectiveStatus {
    if (quickDndEnabled) return AstrologerStatus.busy;
    if (!chatEnabled && !callEnabled && !videoCallEnabled) {
      return AstrologerStatus.offline;
    }
    return status == AstrologerStatus.busy
        ? AstrologerStatus.busy
        : AstrologerStatus.online;
  }

  Astrologer copyWith({
    double? ratePerMin,
    double? callRatePerMin,
    double? videoRatePerMin,
    double? commissionPercent,
    AstrologerStatus? status,
    bool? isSuspended,
    double? walletEarnings,
    int? totalOrders,
    String? profileImagePath,
    bool? chatEnabled,
    bool? callEnabled,
    bool? videoCallEnabled,
    String? chatLastChanged,
    String? callLastChanged,
    String? videoLastChanged,
    bool? po5OfferEnabled,
    bool? quickDndEnabled,
    String? restStartTime,
    String? restEndTime,
    bool? autoBoostChat,
    bool? autoBoostCall,
    String? videoIntroName,
    bool? monthlyEarningAcknowledged,
    String? preferredUiLanguage,
    PerformanceMetrics? performance,
  }) {
    return Astrologer(
      id: id,
      partnerCode: partnerCode,
      name: name,
      email: email,
      bio: bio,
      specialties: specialties,
      languages: languages,
      experienceYears: experienceYears,
      rating: rating,
      totalOrders: totalOrders ?? this.totalOrders,
      ratePerMin: ratePerMin ?? this.ratePerMin,
      callRatePerMin: callRatePerMin ?? this.callRatePerMin,
      videoRatePerMin: videoRatePerMin ?? this.videoRatePerMin,
      commissionPercent: commissionPercent ?? this.commissionPercent,
      status: status ?? this.status,
      isVerified: isVerified,
      isSuspended: isSuspended ?? this.isSuspended,
      avatarInitials: avatarInitials,
      profileImagePath: profileImagePath ?? this.profileImagePath,
      accentColorValue: accentColorValue,
      walletEarnings: walletEarnings ?? this.walletEarnings,
      chatEnabled: chatEnabled ?? this.chatEnabled,
      callEnabled: callEnabled ?? this.callEnabled,
      videoCallEnabled: videoCallEnabled ?? this.videoCallEnabled,
      chatLastChanged: chatLastChanged ?? this.chatLastChanged,
      callLastChanged: callLastChanged ?? this.callLastChanged,
      videoLastChanged: videoLastChanged ?? this.videoLastChanged,
      po5OfferEnabled: po5OfferEnabled ?? this.po5OfferEnabled,
      quickDndEnabled: quickDndEnabled ?? this.quickDndEnabled,
      restStartTime: restStartTime ?? this.restStartTime,
      restEndTime: restEndTime ?? this.restEndTime,
      autoBoostChat: autoBoostChat ?? this.autoBoostChat,
      autoBoostCall: autoBoostCall ?? this.autoBoostCall,
      videoIntroName: videoIntroName ?? this.videoIntroName,
      monthlyEarningAcknowledged:
          monthlyEarningAcknowledged ?? this.monthlyEarningAcknowledged,
      monthlyEarningAmount: monthlyEarningAmount,
      monthlyEarningLabel: monthlyEarningLabel,
      preferredUiLanguage: preferredUiLanguage ?? this.preferredUiLanguage,
      performance: performance ?? this.performance,
    );
  }
}

class PaidSessionLead {
  final String id;
  final String userName;
  final String initials;
  final String spentBadge;
  final int availableMinutes;
  final String topic;
  final int avatarColor;

  const PaidSessionLead({
    required this.id,
    required this.userName,
    required this.initials,
    required this.spentBadge,
    required this.availableMinutes,
    required this.topic,
    required this.avatarColor,
  });
}

class LoyalUserItem {
  final String id;
  final String name;
  final String initials;
  final int totalSessions;
  final String totalSpent;
  final String lastSpokenAgo;
  final bool invitedBack;

  const LoyalUserItem({
    required this.id,
    required this.name,
    required this.initials,
    required this.totalSessions,
    required this.totalSpent,
    required this.lastSpokenAgo,
    this.invitedBack = false,
  });

  LoyalUserItem copyWith({bool? invitedBack}) => LoyalUserItem(
        id: id,
        name: name,
        initials: initials,
        totalSessions: totalSessions,
        totalSpent: totalSpent,
        lastSpokenAgo: lastSpokenAgo,
        invitedBack: invitedBack ?? this.invitedBack,
      );
}

class WaitlistEntry {
  final String id;
  final String customerName;
  final SessionChannel channel;
  final int estimatedWaitMins;
  final String birthSummary;
  final bool isPo5;

  const WaitlistEntry({
    required this.id,
    required this.customerName,
    required this.channel,
    required this.estimatedWaitMins,
    required this.birthSummary,
    this.isPo5 = false,
  });
}

class SuggestedRemedy {
  final String id;
  final String customerName;
  final String astrologerName;
  final String remedyTitle;
  final String category;
  final String details;
  final double? priceInr;
  final DateTime createdAt;

  const SuggestedRemedy({
    required this.id,
    required this.customerName,
    required this.astrologerName,
    required this.remedyTitle,
    required this.category,
    required this.details,
    this.priceInr,
    required this.createdAt,
  });
}

class AstroReview {
  final String id;
  final String astrologerId;
  final String customerName;
  final double rating;
  final String channel;
  final String comment;
  final String? partnerReply;
  final DateTime createdAt;

  const AstroReview({
    required this.id,
    required this.astrologerId,
    required this.customerName,
    required this.rating,
    required this.channel,
    required this.comment,
    this.partnerReply,
    required this.createdAt,
  });

  AstroReview copyWith({String? partnerReply}) => AstroReview(
        id: id,
        astrologerId: astrologerId,
        customerName: customerName,
        rating: rating,
        channel: channel,
        comment: comment,
        partnerReply: partnerReply ?? this.partnerReply,
        createdAt: createdAt,
      );
}

class PartnerNotice {
  final String id;
  final String title;
  final String body;
  final String tag;
  final DateTime createdAt;
  final bool isRead;

  const PartnerNotice({
    required this.id,
    required this.title,
    required this.body,
    required this.tag,
    required this.createdAt,
    this.isRead = false,
  });

  PartnerNotice copyWith({bool? isRead}) => PartnerNotice(
        id: id,
        title: title,
        body: body,
        tag: tag,
        createdAt: createdAt,
        isRead: isRead ?? this.isRead,
      );
}

class CeoFeedback {
  final String id;
  final String astrologerName;
  final String partnerCode;
  final String message;
  final DateTime submittedAt;

  const CeoFeedback({
    required this.id,
    required this.astrologerName,
    required this.partnerCode,
    required this.message,
    required this.submittedAt,
  });
}

class TrainingModule {
  final String id;
  final String title;
  final int videoCount;
  final String durationSummary;
  final int tintColor;
  final List<String> lessons;

  const TrainingModule({
    required this.id,
    required this.title,
    required this.videoCount,
    required this.durationSummary,
    required this.tintColor,
    required this.lessons,
  });
}

class AstromallProduct {
  final String id;
  final String name;
  final String category;
  final double priceInr;
  final String benefit;

  const AstromallProduct({
    required this.id,
    required this.name,
    required this.category,
    required this.priceInr,
    required this.benefit,
  });
}

class CommunityPost {
  final String id;
  final String authorName;
  final String text;
  final int likes;
  final DateTime postedAt;

  const CommunityPost({
    required this.id,
    required this.authorName,
    required this.text,
    required this.likes,
    required this.postedAt,
  });
}

class IncomingChatRequest {
  final String id;
  final String customerName;
  final String birthSummary;
  final String questionPreview;
  final double ratePerMin;
  final bool isFreeTrial;
  final bool isPo5;
  final SessionChannel channel;
  final DateTime requestedAt;

  const IncomingChatRequest({
    required this.id,
    required this.customerName,
    required this.birthSummary,
    required this.questionPreview,
    required this.ratePerMin,
    required this.isFreeTrial,
    this.isPo5 = false,
    this.channel = SessionChannel.chat,
    required this.requestedAt,
  });
}

class OrderRecord {
  final String id;
  final String customerName;
  final String astrologerName;
  final SessionChannel channel;
  final int durationMins;
  final double totalAmount;
  final double partnerEarning;
  final String status;
  final DateTime completedAt;

  const OrderRecord({
    required this.id,
    required this.customerName,
    required this.astrologerName,
    required this.channel,
    required this.durationMins,
    required this.totalAmount,
    required this.partnerEarning,
    required this.status,
    required this.completedAt,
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
  final String filterCategory;

  const AstroServiceItem({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.symbol,
    required this.filterCategory,
  });
}
