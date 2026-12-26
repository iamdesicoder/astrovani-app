enum UserRole { customer, astrologer, admin }

enum AstrologerStatus { online, busy, offline }

enum KycStatus { pending, approved, rejected }

enum ListingApprovalStatus { pending, approved, rejected }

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


class VideoKycRecord {
  final String? videoPath;
  final String? frameSnapshotPath;
  final String spokenOtpCode;
  final int durationSeconds;
  final int livenessScore;
  final List<String> completedChecks;
  final DateTime recordedAt;

  const VideoKycRecord({
    this.videoPath,
    this.frameSnapshotPath,
    required this.spokenOtpCode,
    required this.durationSeconds,
    this.livenessScore = 98,
    required this.completedChecks,
    required this.recordedAt,
  });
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
  final VideoKycRecord? videoKyc;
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
    this.videoKyc,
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
    VideoKycRecord? videoKyc,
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
      videoKyc: videoKyc ?? this.videoKyc,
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
  final String name; // Display Name (e.g. Naitik / Acharya Raghav Sharma)
  final String realName; // Real legal name (e.g. Pramod Bhardwaj)
  final String email;
  final String registeredPhone;
  final String primaryPhone;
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

  // Extended Profile Details (Basic, Qualification, Social Media, Bank & Billing)
  final String dob;
  final String tob;
  final String pob;
  final String faith;
  final String currentAddress;
  final String city;
  final String pincode;
  final String highestQualification;
  final String degreeDiploma;
  final String collegeUniversity;
  final String astrologyInstitute;
  final String instagramLink;
  final String facebookLink;
  final String linkedinLink;
  final String youtubeLink;
  final String websiteLink;
  final String bankAccountNumber;
  final String ifscCode;
  final String billingAddress;
  final String defaultChatMessage;

  // Wallet Dashboard KPIs
  final double walletLast3Months;
  final double walletMonthly;
  final double walletWeekly;
  final int partnerRank;
  final double todayAstromallEarnings;
  final double todayAstromallPending;
  final int flaggedReviewsUsed;

  // Partner Home Controls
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
  final bool getNewUserCalls;
  final bool userQuestionsEnabled;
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
    String? realName,
    required this.email,
    this.registeredPhone = '+917011509225',
    this.primaryPhone = '+917011509225',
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
    this.dob = '7-May-1983',
    this.tob = '',
    this.pob = 'Delhi',
    this.faith = 'Hindu',
    this.currentAddress = 'New Delhi',
    this.city = 'Delhi, India',
    this.pincode = '110093',
    this.highestQualification = 'Post Graduated',
    this.degreeDiploma = 'B.com',
    this.collegeUniversity = 'Delhi University',
    this.astrologyInstitute = 'Bhartiya Vidhya Bhawan',
    this.instagramLink = 'Jparamarsh',
    this.facebookLink = 'Jyotish paramarsh',
    this.linkedinLink = 'No',
    this.youtubeLink = 'Jyotish premi astro with you',
    this.websiteLink = 'www.astrowithyou.com',
    this.bankAccountNumber = 'HDFC ****4921',
    this.ifscCode = 'HDFC0000240',
    this.billingAddress = 'Delhi, India - 110093',
    this.defaultChatMessage =
        'Namaste! Welcome to Astro With You. Please share your question and I will analyze your birth chart right away.',
    this.walletLast3Months = 26455,
    this.walletMonthly = 5936,
    this.walletWeekly = 1657,
    this.partnerRank = 6201,
    this.todayAstromallEarnings = 0,
    this.todayAstromallPending = 0,
    this.flaggedReviewsUsed = 0,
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
    this.getNewUserCalls = true,
    this.userQuestionsEnabled = true,
    this.videoIntroName,
    this.monthlyEarningAcknowledged = false,
    this.monthlyEarningAmount = 9132.2,
    this.monthlyEarningLabel = 'NOVEMBER Earning',
    this.preferredUiLanguage = 'English',
    this.performance = const PerformanceMetrics(),
  })  : realName = realName ?? name,
        callRatePerMin = callRatePerMin ?? ratePerMin,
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
    String? name,
    String? realName,
    String? registeredPhone,
    String? primaryPhone,
    double? ratePerMin,
    double? callRatePerMin,
    double? videoRatePerMin,
    double? commissionPercent,
    AstrologerStatus? status,
    bool? isSuspended,
    double? walletEarnings,
    int? totalOrders,
    String? profileImagePath,
    String? dob,
    String? tob,
    String? pob,
    String? faith,
    String? currentAddress,
    String? city,
    String? pincode,
    String? highestQualification,
    String? degreeDiploma,
    String? collegeUniversity,
    String? astrologyInstitute,
    String? instagramLink,
    String? facebookLink,
    String? linkedinLink,
    String? youtubeLink,
    String? websiteLink,
    String? bankAccountNumber,
    String? ifscCode,
    String? billingAddress,
    String? defaultChatMessage,
    int? flaggedReviewsUsed,
    double? todayAstromallEarnings,
    double? todayAstromallPending,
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
    bool? getNewUserCalls,
    bool? userQuestionsEnabled,
    String? videoIntroName,
    bool? monthlyEarningAcknowledged,
    String? preferredUiLanguage,
    PerformanceMetrics? performance,
  }) {
    return Astrologer(
      id: id,
      partnerCode: partnerCode,
      name: name ?? this.name,
      realName: realName ?? this.realName,
      email: email,
      registeredPhone: registeredPhone ?? this.registeredPhone,
      primaryPhone: primaryPhone ?? this.primaryPhone,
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
      dob: dob ?? this.dob,
      tob: tob ?? this.tob,
      pob: pob ?? this.pob,
      faith: faith ?? this.faith,
      currentAddress: currentAddress ?? this.currentAddress,
      city: city ?? this.city,
      pincode: pincode ?? this.pincode,
      highestQualification: highestQualification ?? this.highestQualification,
      degreeDiploma: degreeDiploma ?? this.degreeDiploma,
      collegeUniversity: collegeUniversity ?? this.collegeUniversity,
      astrologyInstitute: astrologyInstitute ?? this.astrologyInstitute,
      instagramLink: instagramLink ?? this.instagramLink,
      facebookLink: facebookLink ?? this.facebookLink,
      linkedinLink: linkedinLink ?? this.linkedinLink,
      youtubeLink: youtubeLink ?? this.youtubeLink,
      websiteLink: websiteLink ?? this.websiteLink,
      bankAccountNumber: bankAccountNumber ?? this.bankAccountNumber,
      ifscCode: ifscCode ?? this.ifscCode,
      billingAddress: billingAddress ?? this.billingAddress,
      defaultChatMessage: defaultChatMessage ?? this.defaultChatMessage,
      walletLast3Months: walletLast3Months,
      walletMonthly: walletMonthly,
      walletWeekly: walletWeekly,
      partnerRank: partnerRank,
      todayAstromallEarnings: todayAstromallEarnings ?? this.todayAstromallEarnings,
      todayAstromallPending: todayAstromallPending ?? this.todayAstromallPending,
      flaggedReviewsUsed: flaggedReviewsUsed ?? this.flaggedReviewsUsed,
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
      getNewUserCalls: getNewUserCalls ?? this.getNewUserCalls,
      userQuestionsEnabled: userQuestionsEnabled ?? this.userQuestionsEnabled,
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

class OrderRecord {
  final String id;
  final String orderCode;
  final String customerName;
  final String userCode;
  final String customerGender;
  final String customerDob;
  final String customerPob;
  final String timeRange;
  final String astrologerName;
  final SessionChannel channel;
  final int durationMins;
  final double ratePerMin;
  final String offerLabel;
  final double totalAmount;
  final double partnerEarning;
  final String status; // 'Completed', 'Missed'
  final bool isLoyal;
  final bool isRepeat;
  final bool isIndian;
  final bool isFavorite;
  final bool refundRequested;
  final String partnerNote;
  final DateTime completedAt;

  const OrderRecord({
    required this.id,
    this.orderCode = '1798119962829964',
    required this.customerName,
    this.userCode = 'AWY-YD324WVL',
    this.customerGender = 'Female',
    this.customerDob = '22-September-1979, 10:45 AM',
    this.customerPob = 'New Delhi, India',
    this.timeRange = '07:16–07:21 PM',
    required this.astrologerName,
    required this.channel,
    required this.durationMins,
    this.ratePerMin = 10.0,
    this.offerLabel = 'Loyal User Offer (25.0%)',
    required this.totalAmount,
    required this.partnerEarning,
    required this.status,
    this.isLoyal = true,
    this.isRepeat = true,
    this.isIndian = true,
    this.isFavorite = false,
    this.refundRequested = false,
    this.partnerNote = '',
    required this.completedAt,
  });

  OrderRecord copyWith({
    bool? isFavorite,
    bool? refundRequested,
    String? partnerNote,
  }) =>
      OrderRecord(
        id: id,
        orderCode: orderCode,
        customerName: customerName,
        userCode: userCode,
        customerGender: customerGender,
        customerDob: customerDob,
        customerPob: customerPob,
        timeRange: timeRange,
        astrologerName: astrologerName,
        channel: channel,
        durationMins: durationMins,
        ratePerMin: ratePerMin,
        offerLabel: offerLabel,
        totalAmount: totalAmount,
        partnerEarning: partnerEarning,
        status: status,
        isLoyal: isLoyal,
        isRepeat: isRepeat,
        isIndian: isIndian,
        isFavorite: isFavorite ?? this.isFavorite,
        refundRequested: refundRequested ?? this.refundRequested,
        partnerNote: partnerNote ?? this.partnerNote,
        completedAt: completedAt,
      );
}

class AstromallOrder {
  final String id;
  final String orderId;
  final String customerName;
  final String userCode;
  final String productName;
  final int quantity;
  final double partnerEarning;
  final String status; // 'CLOSED', 'PENDING'
  final bool isIndian;
  final bool isFavorite;
  final String orderedAtLabel;

  const AstromallOrder({
    required this.id,
    required this.orderId,
    required this.customerName,
    required this.userCode,
    required this.productName,
    required this.quantity,
    required this.partnerEarning,
    this.status = 'CLOSED',
    this.isIndian = true,
    this.isFavorite = false,
    required this.orderedAtLabel,
  });

  AstromallOrder copyWith({bool? isFavorite}) => AstromallOrder(
        id: id,
        orderId: orderId,
        customerName: customerName,
        userCode: userCode,
        productName: productName,
        quantity: quantity,
        partnerEarning: partnerEarning,
        status: status,
        isIndian: isIndian,
        isFavorite: isFavorite ?? this.isFavorite,
        orderedAtLabel: orderedAtLabel,
      );
}

class AssistantThread {
  final String id;
  final String customerName;
  final String userCode;
  final String lastMessage;
  final String timestampLabel;
  final bool isLoyal;
  final bool isFavorite;
  final bool isActiveUser; // true = Active Users tab, false = Connect Again tab
  final List<String> messages;

  const AssistantThread({
    required this.id,
    required this.customerName,
    required this.userCode,
    required this.lastMessage,
    required this.timestampLabel,
    this.isLoyal = false,
    this.isFavorite = false,
    this.isActiveUser = true,
    this.messages = const [],
  });

  AssistantThread copyWith({
    String? lastMessage,
    String? timestampLabel,
    bool? isFavorite,
    List<String>? messages,
  }) =>
      AssistantThread(
        id: id,
        customerName: customerName,
        userCode: userCode,
        lastMessage: lastMessage ?? this.lastMessage,
        timestampLabel: timestampLabel ?? this.timestampLabel,
        isLoyal: isLoyal,
        isFavorite: isFavorite ?? this.isFavorite,
        isActiveUser: isActiveUser,
        messages: messages ?? this.messages,
      );
}

class CommunityFollower {
  final String id;
  final String name;
  final String userCode;
  final String followedDate;
  final bool isFavourite;
  final bool isAlwaysOnline;
  final int avatarColor;

  const CommunityFollower({
    required this.id,
    required this.name,
    required this.userCode,
    required this.followedDate,
    this.isFavourite = false,
    this.isAlwaysOnline = false,
    required this.avatarColor,
  });

  CommunityFollower copyWith({bool? isFavourite, bool? isAlwaysOnline}) =>
      CommunityFollower(
        id: id,
        name: name,
        userCode: userCode,
        followedDate: followedDate,
        isFavourite: isFavourite ?? this.isFavourite,
        isAlwaysOnline: isAlwaysOnline ?? this.isAlwaysOnline,
        avatarColor: avatarColor,
      );
}

class PartnerOffer {
  final String id;
  final String title; // e.g. '75% off', '20% off', '50% off (Happy Hours)'
  final int discountPercent;
  final bool isActive;
  final String? startTimeLabel;
  final double baseRate;
  final double newUserRate;
  final double newUserYourShare;
  final double newUserPlatformShare;
  final double loyalUserRate;
  final double loyalUserYourShare;
  final double loyalUserPlatformShare;

  const PartnerOffer({
    required this.id,
    required this.title,
    required this.discountPercent,
    required this.isActive,
    this.startTimeLabel,
    required this.baseRate,
    required this.newUserRate,
    required this.newUserYourShare,
    required this.newUserPlatformShare,
    required this.loyalUserRate,
    required this.loyalUserYourShare,
    required this.loyalUserPlatformShare,
  });

  PartnerOffer copyWith({bool? isActive, String? startTimeLabel}) => PartnerOffer(
        id: id,
        title: title,
        discountPercent: discountPercent,
        isActive: isActive ?? this.isActive,
        startTimeLabel: startTimeLabel ?? this.startTimeLabel,
        baseRate: baseRate,
        newUserRate: newUserRate,
        newUserYourShare: newUserYourShare,
        newUserPlatformShare: newUserPlatformShare,
        loyalUserRate: loyalUserRate,
        loyalUserYourShare: loyalUserYourShare,
        loyalUserPlatformShare: loyalUserPlatformShare,
      );
}

class OfferHistoryRecord {
  final String id;
  final String offerTitle; // '50% off', '20% off', '75% off'
  final String startTime;
  final String endTime;
  final bool isInProgress;

  const OfferHistoryRecord({
    required this.id,
    required this.offerTitle,
    required this.startTime,
    required this.endTime,
    this.isInProgress = false,
  });

  OfferHistoryRecord copyWith({String? endTime, bool? isInProgress}) =>
      OfferHistoryRecord(
        id: id,
        offerTitle: offerTitle,
        startTime: startTime,
        endTime: endTime ?? this.endTime,
        isInProgress: isInProgress ?? this.isInProgress,
      );
}

class SupportTicket {
  final String id;
  final String subject;
  final String status; // 'Open', 'Resolved'
  final DateTime createdAt;
  final List<String> messages;

  const SupportTicket({
    required this.id,
    required this.subject,
    this.status = 'Open',
    required this.createdAt,
    required this.messages,
  });

  SupportTicket copyWith({List<String>? messages, String? status}) => SupportTicket(
        id: id,
        subject: subject,
        status: status ?? this.status,
        createdAt: createdAt,
        messages: messages ?? this.messages,
      );
}

class PriceChangeRequest {
  final String id;
  final String astrologerName;
  final String partnerCode;
  final double requestedChatRate;
  final double requestedCallRate;
  final double requestedVideoRate;
  final String reason;
  final String status; // 'Pending', 'Approved'
  final DateTime createdAt;

  const PriceChangeRequest({
    required this.id,
    required this.astrologerName,
    required this.partnerCode,
    required this.requestedChatRate,
    required this.requestedCallRate,
    required this.requestedVideoRate,
    required this.reason,
    this.status = 'Pending',
    required this.createdAt,
  });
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
  final String userCode;
  final String astrologerName;
  final String remedyTitle;
  final String category;
  final String details;
  final double? priceInr;
  final bool isPaidRemedy;
  final bool isBooked;
  final String? performBy;
  final String? poojaScheduled;
  final bool isStarred;
  final DateTime createdAt;

  const SuggestedRemedy({
    required this.id,
    required this.customerName,
    this.userCode = 'AWY-GN2X47M',
    required this.astrologerName,
    required this.remedyTitle,
    required this.category,
    required this.details,
    this.priceInr,
    this.isPaidRemedy = true,
    this.isBooked = true,
    this.performBy,
    this.poojaScheduled,
    this.isStarred = true,
    required this.createdAt,
  });

  SuggestedRemedy copyWith({bool? isStarred, bool? isBooked}) => SuggestedRemedy(
        id: id,
        customerName: customerName,
        userCode: userCode,
        astrologerName: astrologerName,
        remedyTitle: remedyTitle,
        category: category,
        details: details,
        priceInr: priceInr,
        isPaidRemedy: isPaidRemedy,
        isBooked: isBooked ?? this.isBooked,
        performBy: performBy,
        poojaScheduled: poojaScheduled,
        isStarred: isStarred ?? this.isStarred,
        createdAt: createdAt,
      );
}

class AstroReview {
  final String id;
  final String astrologerId;
  final String customerName;
  final double rating;
  final String channel; // 'Call', 'Chat', 'Astromall'
  final String comment;
  final String? partnerReply;
  final bool isPinned;
  final bool isFlagged;
  final DateTime createdAt;

  const AstroReview({
    required this.id,
    required this.astrologerId,
    required this.customerName,
    required this.rating,
    required this.channel,
    required this.comment,
    this.partnerReply,
    this.isPinned = false,
    this.isFlagged = false,
    required this.createdAt,
  });

  AstroReview copyWith({
    String? partnerReply,
    bool? isPinned,
    bool? isFlagged,
  }) =>
      AstroReview(
        id: id,
        astrologerId: astrologerId,
        customerName: customerName,
        rating: rating,
        channel: channel,
        comment: comment,
        partnerReply: partnerReply ?? this.partnerReply,
        isPinned: isPinned ?? this.isPinned,
        isFlagged: isFlagged ?? this.isFlagged,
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
  final String listedByRole; // 'Admin' or 'Astrologer'
  final String listedByName;
  final String? listedByAstroId;
  final bool isActive;
  final String badgeTag;
  final ListingApprovalStatus approvalStatus;
  final String adminRemarks;
  final DateTime? requestedAt;
  final List<String> imagePaths;
  final double adminCommissionPercent;
  final int stockQuantity;

  const AstromallProduct({
    required this.id,
    required this.name,
    required this.category,
    required this.priceInr,
    required this.benefit,
    this.listedByRole = 'Admin',
    this.listedByName = 'Astro With You Official',
    this.listedByAstroId,
    this.isActive = true,
    this.badgeTag = 'Verified',
    this.approvalStatus = ListingApprovalStatus.approved,
    this.adminRemarks = '',
    this.requestedAt,
    this.imagePaths = const [],
    this.adminCommissionPercent = 25.0,
    this.stockQuantity = 20,
  });

  AstromallProduct copyWith({
    String? name,
    String? category,
    double? priceInr,
    String? benefit,
    bool? isActive,
    ListingApprovalStatus? approvalStatus,
    String? adminRemarks,
    List<String>? imagePaths,
    double? adminCommissionPercent,
    int? stockQuantity,
  }) =>
      AstromallProduct(
        id: id,
        name: name ?? this.name,
        category: category ?? this.category,
        priceInr: priceInr ?? this.priceInr,
        benefit: benefit ?? this.benefit,
        listedByRole: listedByRole,
        listedByName: listedByName,
        listedByAstroId: listedByAstroId,
        isActive: isActive ?? this.isActive,
        badgeTag: badgeTag,
        approvalStatus: approvalStatus ?? this.approvalStatus,
        adminRemarks: adminRemarks ?? this.adminRemarks,
        requestedAt: requestedAt,
        imagePaths: imagePaths ?? this.imagePaths,
        adminCommissionPercent:
            adminCommissionPercent ?? this.adminCommissionPercent,
        stockQuantity: stockQuantity ?? this.stockQuantity,
      );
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
  final AstromallProduct? recommendedProduct;
  final bool wasContactMasked;

  const ChatMessage({
    required this.id,
    required this.senderRole,
    required this.senderName,
    required this.text,
    required this.timestamp,
    this.recommendedProduct,
    this.wasContactMasked = false,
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
