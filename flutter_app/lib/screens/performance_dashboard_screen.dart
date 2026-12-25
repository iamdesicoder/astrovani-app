import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/models.dart';
import '../state/app_state.dart';

class PerformanceDashboardScreen extends StatefulWidget {
  final Astrologer astrologer;

  const PerformanceDashboardScreen({super.key, required this.astrologer});

  @override
  State<PerformanceDashboardScreen> createState() =>
      _PerformanceDashboardScreenState();
}

class _PerformanceDashboardScreenState extends State<PerformanceDashboardScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabCtrl;
  String _selectedTargetTag = 'Rising Star';

  static const Map<String, Map<String, num>> _tagTargets = {
    'Rising Star': {
      'avgBusy': 210,
      'busyCallPct': 5,
      'earnings30d': 50000,
      'avgDuration': 60,
      'loyalLevel': 1,
      'chatRating': 4.70,
      'callRating': 4.70,
    },
    'Top choice': {
      'avgBusy': 320,
      'busyCallPct': 15,
      'earnings30d': 100000,
      'avgDuration': 65,
      'loyalLevel': 2,
      'chatRating': 4.80,
      'callRating': 4.80,
    },
    'Celebrity': {
      'avgBusy': 450,
      'busyCallPct': 25,
      'earnings30d': 200000,
      'avgDuration': 72,
      'loyalLevel': 3,
      'chatRating': 4.85,
      'callRating': 4.85,
    },
  };

  @override
  void initState() {
    super.initState();
    _tabCtrl = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final appState = AppStateScope.of(context);
    final astro = appState.astrologers.firstWhere(
      (a) => a.id == widget.astrologer.id,
      orElse: () => widget.astrologer,
    );
    final perf = astro.performance;

    return Scaffold(
      backgroundColor: const Color(0xFFFDFBF7),
      appBar: AppBar(
        backgroundColor: const Color(0xFFFFF1ED),
        foregroundColor: const Color(0xFF1A1A2E),
        elevation: 0,
        title: const Text(
          'Performance Dashboard',
          style: TextStyle(fontWeight: FontWeight.w600, fontSize: 18),
        ),
        actions: [
          IconButton(
            onPressed: () {
              appState.togglePartnerUiLanguage(astro.id);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    'Display language switched to ${astro.preferredUiLanguage == "English" ? "Hindi" : "English"}',
                  ),
                ),
              );
            },
            icon: const Icon(Icons.translate_outlined),
          ),
        ],
      ),
      body: Column(
        children: [
          // Top Warm Gradient Profile & Tier Progress Header
          Container(
            width: double.infinity,
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 16),
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xFFFFF1ED), Color(0xFFFFF8F2)],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              ),
            ),
            child: Column(
              children: [
                CircleAvatar(
                  radius: 34,
                  backgroundColor: Color(astro.accentColorValue),
                  backgroundImage: (!kIsWeb &&
                          astro.profileImagePath != null &&
                          File(astro.profileImagePath!).existsSync())
                      ? FileImage(File(astro.profileImagePath!))
                      : null,
                  child: (!kIsWeb &&
                          astro.profileImagePath != null &&
                          File(astro.profileImagePath!).existsSync())
                      ? null
                      : Text(
                          astro.avatarInitials,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                ),
                const SizedBox(height: 10),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      astro.name,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF1A1A2E),
                      ),
                    ),
                    const SizedBox(width: 6),
                    const Icon(Icons.verified, color: Color(0xFF10B981), size: 19),
                  ],
                ),
                const SizedBox(height: 16),

                // Rising Star -> Top choice -> Celebrity Progress Track
                Column(
                  children: [
                    Stack(
                      alignment: Alignment.centerLeft,
                      children: [
                        Container(
                          height: 10,
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                        FractionallySizedBox(
                          widthFactor: 0.28,
                          child: Container(
                            height: 10,
                            decoration: BoxDecoration(
                              gradient: const LinearGradient(
                                colors: [Color(0xFFF8D676), Color(0xFFE5B23E)],
                              ),
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                        ),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const SizedBox(width: 1),
                            _tierDot(),
                            _tierDot(),
                            _tierDot(),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    const Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        SizedBox(width: 24),
                        Text('Rising Star',
                            style: TextStyle(fontSize: 12, color: Color(0xFF334155))),
                        Text('Top choice',
                            style: TextStyle(fontSize: 12, color: Color(0xFF334155))),
                        Text('Celebrity',
                            style: TextStyle(fontSize: 12, color: Color(0xFF334155))),
                      ],
                    ),
                  ],
                ),
              ],
            ),
          ),

          // My Performance | Earn Tag Tab Bar
          Container(
            decoration: const BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
            ),
            child: TabBar(
              controller: _tabCtrl,
              labelColor: const Color(0xFF0F172A),
              unselectedLabelColor: Colors.grey.shade600,
              indicatorColor: const Color(0xFF0F172A),
              indicatorWeight: 2.5,
              labelStyle: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
              tabs: const [
                Tab(text: 'My Performance'),
                Tab(text: 'Earn Tag'),
              ],
            ),
          ),

          Expanded(
            child: Container(
              color: Colors.white,
              child: TabBarView(
                controller: _tabCtrl,
                children: [
                  _buildMyPerformanceTab(context, perf),
                  _buildEarnTagTab(perf),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _tierDot() {
    return Container(
      width: 14,
      height: 14,
      decoration: BoxDecoration(
        color: Colors.white,
        shape: BoxShape.circle,
        border: Border.all(color: const Color(0xFFE2E8F0), width: 3),
      ),
    );
  }

  Widget _buildMyPerformanceTab(BuildContext context, PerformanceMetrics perf) {
    final todayStr = DateFormat('dd MMMM yyyy').format(DateTime.now());

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        // 1. Today's Profile Health
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              "Today's Profile Health",
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: Colors.grey.shade400),
              ),
              child: Text(todayStr, style: const TextStyle(fontSize: 11.5)),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: Colors.grey.shade300),
          ),
          child: Column(
            children: [
              _healthRow('Total Sessions', '${perf.todayTotalSessions}'),
              _healthRow('Missed Sessions', '${perf.todayMissedSessions}'),
              _healthRow(
                'Revenue Loss from missed Sessions',
                '₹${perf.todayRevenueLoss.toStringAsFixed(0)}',
                showInfo: true,
              ),
              _healthRow('Missed Calls', '${perf.todayMissedCalls}'),
              _healthRow('Missed Chats', '${perf.todayMissedChats}'),
              _healthRow('User Count', '${perf.todayUserCount}'),
              _healthRow('Repeat Loyal Users', '${perf.todayRepeatLoyalUsers}'),
              _healthRow('Loyal Users Converted', '${perf.todayLoyalConverted}'),
              _healthRow('Total Loyal Users', '${perf.totalLoyalUsers}', isLast: true),
            ],
          ),
        ),
        const SizedBox(height: 22),

        // 2. My Availability Table
        const Text(
          'My Availability',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 10),
        Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: Colors.grey.shade300),
          ),
          clipBehavior: Clip.antiAlias,
          child: Column(
            children: [
              Container(
                color: const Color(0xFFEEF6FD),
                padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 12),
                child: const Row(
                  children: [
                    Expanded(
                      flex: 3,
                      child: Text('Availability',
                          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12.5)),
                    ),
                    Expanded(
                      flex: 2,
                      child: Text('Today',
                          textAlign: TextAlign.center,
                          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12.5)),
                    ),
                    Expanded(
                      flex: 2,
                      child: Text('Last 7 Days',
                          textAlign: TextAlign.center,
                          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12.5)),
                    ),
                    Expanded(
                      flex: 2,
                      child: Text('Last 30 days',
                          textAlign: TextAlign.center,
                          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12.5)),
                    ),
                  ],
                ),
              ),
              _availRow('Available Mins', '${perf.availMinsToday} mins',
                  '${perf.availMins7d} mins', '${perf.availMins30d} mins'),
              const Divider(height: 1),
              _availRow('Busy Mins', '${perf.busyMinsToday} mins',
                  '${perf.busyMins7d} mins', '${perf.busyMins30d} mins'),
              const Divider(height: 1),
              InkWell(
                onTap: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text(
                        '30-Day Availability: 353 available mins, 51 avg busy mins/day.',
                      ),
                    ),
                  );
                },
                child: Container(
                  color: const Color(0xFFF8FAFC),
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                  child: const Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Check Last 30 Days Availability',
                          style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w500)),
                      Icon(Icons.chevron_right, size: 20),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 22),

        // 3. Premium User Loyal Conversion
        const Text(
          'Premium User Loyal Conversion',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 10),
        _metricCardWithBadge(
          badgeText: perf.loyalConversionPct >= 32 ? 'Excellent' : 'Average',
          isExcellent: perf.loyalConversionPct >= 32,
          bigValue: '${perf.loyalConversionPct.toStringAsFixed(1)} %',
          progress: (perf.loyalConversionPct / 100).clamp(0.0, 1.0),
          ticks: const ['0.0', '20.0', '32.0', '100.0'],
          footerWidget: Column(
            children: [
              const Divider(height: 22),
              Row(
                children: [
                  _miniStat('Total users', '${perf.premiumTotalUsers}'),
                  _miniStat('Loyal Users', '${perf.premiumLoyalUsers}'),
                  _miniStat('Level', '${perf.premiumLoyalLevel}'),
                ],
              ),
            ],
          ),
          caption:
              'This conversion means if Astro With You provides you with 500 premium users then how many of them became your loyal customers.',
        ),
        const SizedBox(height: 20),

        // 4. Premium User Average Chat Rating
        const Text(
          'Premium User Average Chat Rating',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 10),
        _metricCardWithBadge(
          badgeText: perf.avgChatRating >= 4.75 ? 'Excellent' : 'Average',
          isExcellent: perf.avgChatRating >= 4.75,
          bigValue: perf.avgChatRating.toStringAsFixed(1),
          ratingStars: perf.avgChatRating,
          progress: ((perf.avgChatRating - 1.0) / 4.0).clamp(0.0, 1.0),
          ticks: const ['1.0', '4.5', '4.75', '5.0'],
          caption:
              'This is the average of ratings given on paid chat orders over the last 200 premium users. Only 1 rating per user is counted.',
        ),
        const SizedBox(height: 20),

        // 5. Premium User Average Call Rating
        const Text(
          'Premium User Average Call Rating',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 10),
        _metricCardWithBadge(
          badgeText: perf.avgCallRating >= 4.75 ? 'Excellent' : 'Average',
          isExcellent: perf.avgCallRating >= 4.75,
          bigValue: perf.avgCallRating.toStringAsFixed(2),
          ratingStars: perf.avgCallRating,
          progress: ((perf.avgCallRating - 1.0) / 4.0).clamp(0.0, 1.0),
          ticks: const ['1.0', '4.5', '4.75', '5.0'],
          caption:
              'This is the average of ratings given on paid call orders over the last 200 premium users. Only 1 rating per user is counted.',
        ),
        const SizedBox(height: 24),
      ],
    );
  }

  Widget _buildEarnTagTab(PerformanceMetrics perf) {
    final target = _tagTargets[_selectedTargetTag]!;
    final rows = [
      (
        '7D or 30D Avg Busy Time',
        '${perf.busyMins30d}',
        '${target['avgBusy']}',
        perf.busyMins30d >= target['avgBusy']!,
      ),
      (
        'Busy Call Percentage',
        perf.busyCallPercentage.toStringAsFixed(2),
        '${target['busyCallPct']}',
        perf.busyCallPercentage >= target['busyCallPct']!,
      ),
      (
        'Last 30 Days Earnings',
        perf.last30DaysEarnings.toStringAsFixed(2),
        '${target['earnings30d']}',
        perf.last30DaysEarnings >= target['earnings30d']!,
      ),
      (
        'Average User Duration',
        '${perf.avgUserDurationPct}%',
        '${target['avgDuration']}%',
        perf.avgUserDurationPct >= target['avgDuration']!,
      ),
      (
        'Premium User Loyal Level',
        '${perf.premiumLoyalLevel}',
        '${target['loyalLevel']}',
        perf.premiumLoyalLevel >= target['loyalLevel']!,
      ),
      (
        'Premium Chat Rating',
        perf.avgChatRating.toStringAsFixed(2),
        (target['chatRating']!).toDouble().toStringAsFixed(2),
        perf.avgChatRating >= target['chatRating']!,
      ),
      (
        'Premium Call Rating',
        perf.avgCallRating.toStringAsFixed(2),
        (target['callRating']!).toDouble().toStringAsFixed(2),
        perf.avgCallRating >= target['callRating']!,
      ),
    ];

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Card(
          elevation: 1,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: BorderSide(color: Colors.grey.shade200),
          ),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Requirements',
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF3E8FF),
                        borderRadius: BorderRadius.circular(18),
                      ),
                      child: DropdownButtonHideUnderline(
                        child: DropdownButton<String>(
                          value: _selectedTargetTag,
                          style: const TextStyle(
                            color: Color(0xFF6B21A8),
                            fontWeight: FontWeight.w600,
                            fontSize: 13,
                          ),
                          items: _tagTargets.keys
                              .map((k) => DropdownMenuItem(value: k, child: Text(k)))
                              .toList(),
                          onChanged: (v) {
                            if (v != null) setState(() => _selectedTargetTag = v);
                          },
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                const Row(
                  children: [
                    Expanded(
                      flex: 5,
                      child: Text('PARAMETER',
                          style: TextStyle(
                              fontSize: 11.5,
                              color: Colors.grey,
                              fontWeight: FontWeight.w600)),
                    ),
                    Expanded(
                      flex: 2,
                      child: Text('NOW',
                          textAlign: TextAlign.right,
                          style: TextStyle(
                              fontSize: 11.5,
                              color: Colors.grey,
                              fontWeight: FontWeight.w600)),
                    ),
                    Expanded(
                      flex: 2,
                      child: Text('NEEDED',
                          textAlign: TextAlign.right,
                          style: TextStyle(
                              fontSize: 11.5,
                              color: Colors.grey,
                              fontWeight: FontWeight.w600)),
                    ),
                  ],
                ),
                const Divider(height: 18),
                ...rows.map(
                  (r) => Padding(
                    padding: const EdgeInsets.symmetric(vertical: 11),
                    child: Row(
                      children: [
                        Expanded(
                          flex: 5,
                          child: Text(
                            r.$1,
                            style: const TextStyle(
                              fontSize: 13.5,
                              fontWeight: FontWeight.w500,
                              color: Color(0xFF1E293B),
                            ),
                          ),
                        ),
                        Expanded(
                          flex: 2,
                          child: Text(
                            r.$2,
                            textAlign: TextAlign.right,
                            style: TextStyle(
                              fontSize: 13.5,
                              fontWeight: FontWeight.bold,
                              color: r.$4 ? const Color(0xFF16A34A) : const Color(0xFFDC2626),
                            ),
                          ),
                        ),
                        Expanded(
                          flex: 2,
                          child: Text(
                            r.$3,
                            textAlign: TextAlign.right,
                            style: const TextStyle(
                              fontSize: 13.5,
                              color: Color(0xFF475569),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _healthRow(String label, String val,
      {bool showInfo = false, bool isLast = false}) {
    return Container(
      decoration: BoxDecoration(
        border: isLast
            ? null
            : Border(bottom: BorderSide(color: Colors.grey.shade200)),
      ),
      child: IntrinsicHeight(
        child: Row(
          children: [
            Expanded(
              flex: 7,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                child: Row(
                  children: [
                    Flexible(
                      child: Text(label, style: const TextStyle(fontSize: 13.5)),
                    ),
                    if (showInfo) ...[
                      const SizedBox(width: 5),
                      Icon(Icons.info_outline, size: 15, color: Colors.grey.shade600),
                    ],
                  ],
                ),
              ),
            ),
            VerticalDivider(width: 1, color: Colors.grey.shade200),
            Expanded(
              flex: 3,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                child: Text(
                  val,
                  style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13.5),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _availRow(String label, String t, String d7, String d30) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 12),
      child: Row(
        children: [
          Expanded(flex: 3, child: Text(label, style: const TextStyle(fontSize: 13))),
          Expanded(
              flex: 2,
              child: Text(t,
                  textAlign: TextAlign.center, style: const TextStyle(fontSize: 12.5))),
          Expanded(
              flex: 2,
              child: Text(d7,
                  textAlign: TextAlign.center, style: const TextStyle(fontSize: 12.5))),
          Expanded(
              flex: 2,
              child: Text(d30,
                  textAlign: TextAlign.center, style: const TextStyle(fontSize: 12.5))),
        ],
      ),
    );
  }

  Widget _metricCardWithBadge({
    required String badgeText,
    required bool isExcellent,
    required String bigValue,
    double? ratingStars,
    required double progress,
    required List<String> ticks,
    Widget? footerWidget,
    required String caption,
  }) {
    final accent = isExcellent ? const Color(0xFF16A34A) : const Color(0xFFC8941E);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Stack(
          clipBehavior: Clip.none,
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.fromLTRB(16, 20, 16, 16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: accent.withValues(alpha: 0.7), width: 1.3),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        bigValue,
                        style: TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.bold,
                          color: accent,
                        ),
                      ),
                      if (ratingStars != null) ...[
                        const SizedBox(width: 10),
                        ...List.generate(5, (i) {
                          final full = ratingStars >= i + 1;
                          final half = !full && ratingStars >= i + 0.4;
                          return Icon(
                            full
                                ? Icons.star
                                : half
                                    ? Icons.star_half
                                    : Icons.star_border,
                            color: const Color(0xFFE5B23E),
                            size: 22,
                          );
                        }),
                      ],
                    ],
                  ),
                  const SizedBox(height: 14),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: LinearProgressIndicator(
                      value: progress,
                      minHeight: 10,
                      backgroundColor: Colors.grey.shade200,
                      color: accent,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: ticks
                        .map((t) => Text(t,
                            style: TextStyle(
                                fontSize: 11.5, color: Colors.grey.shade600)))
                        .toList(),
                  ),
                  if (footerWidget != null) footerWidget,
                ],
              ),
            ),
            Positioned(
              top: -12,
              right: 14,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: accent),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      isExcellent ? Icons.check_circle : Icons.error,
                      size: 15,
                      color: accent,
                    ),
                    const SizedBox(width: 5),
                    Text(
                      badgeText,
                      style: TextStyle(
                        color: accent,
                        fontWeight: FontWeight.w600,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Text(
          caption,
          style: TextStyle(fontSize: 12, color: Colors.grey.shade700, height: 1.35),
        ),
      ],
    );
  }

  Widget _miniStat(String label, String val) {
    return Expanded(
      child: Column(
        children: [
          Text(label, style: TextStyle(fontSize: 12, color: Colors.grey.shade600)),
          const SizedBox(height: 4),
          Text(val, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }
}
