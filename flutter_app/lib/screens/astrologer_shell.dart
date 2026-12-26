import 'dart:io';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../data/mock_data.dart';
import '../l10n/app_strings.dart';
import '../models/models.dart';
import '../state/app_state.dart';
import 'astrologer_pending_screen.dart';
import 'astrologer_tools_screens.dart';
import 'call_session_screen.dart';
import 'chat_screen.dart';
import 'live_room_screen.dart';
import 'partner_account_screens.dart';
import 'partner_engagement_screens.dart';
import 'partner_history_screens.dart';
import 'performance_dashboard_screen.dart';

const Color _kPartnerRose = Color(0xFF0F172A);

class AstrologerShell extends StatefulWidget {
  const AstrologerShell({super.key});

  @override
  State<AstrologerShell> createState() => _AstrologerShellState();
}

class _AstrologerShellState extends State<AstrologerShell>
    with SingleTickerProviderStateMixin {
  int _tabIdx = 0;
  late TabController _ordersTabCtrl;
  int _ordersSubIdx = 0;
  bool _mallSearchVisible = false;
  String _walletPeriod = 'Today';

  @override
  void initState() {
    super.initState();
    _ordersTabCtrl = TabController(length: 4, vsync: this);
    _ordersTabCtrl.addListener(() {
      if (!_ordersTabCtrl.indexIsChanging && _ordersSubIdx != _ordersTabCtrl.index) {
        setState(() => _ordersSubIdx = _ordersTabCtrl.index);
      }
    });
  }

  @override
  void dispose() {
    _ordersTabCtrl.dispose();
    super.dispose();
  }

  void _switchTab(int idx, {int? ordersSubTab}) {
    setState(() {
      _tabIdx = idx;
      if (ordersSubTab != null) {
        _ordersSubIdx = ordersSubTab;
        _ordersTabCtrl.index = ordersSubTab;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final appState = AppStateScope.of(context);
    final astro = appState.currentAstrologerProfile;

    if (astro == null || !astro.isVerified) {
      return AstrologerPendingScreen(application: appState.currentAstrologerKyc);
    }

    if (astro.isSuspended) {
      return Scaffold(
        appBar: AppBar(title: const Text('Partner Account Suspended')),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.block, size: 56, color: Colors.red),
                const SizedBox(height: 12),
                const Text(
                  'Your Astrologer account is currently suspended by Admin.',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 16),
                FilledButton(onPressed: appState.logout, child: const Text('Logout')),
              ],
            ),
          ),
        ),
      );
    }

    final pages = [
      _buildHomeTab(context, appState, astro),
      _buildOrdersTab(context, appState, astro),
      _buildWalletTab(context, appState, astro),
      _buildNoticeTab(context, appState),
      _buildProfileMenuTab(context, appState, astro),
    ];

    final isDark = appState.isDarkMode;

    return Scaffold(
      backgroundColor: isDark ? const Color(0xFF0B1120) : const Color(0xFFF6F6F8),
      appBar: _buildContextualAppBar(context, appState, astro),
      body: IndexedStack(index: _tabIdx, children: pages),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tabIdx,
        indicatorColor: isDark ? const Color(0xFF1E293B) : const Color(0xFFFFF8E1),
        onDestinationSelected: _switchTab,
        destinations: [
          NavigationDestination(
            icon: const Icon(Icons.home_outlined),
            selectedIcon: const Icon(Icons.home, color: Color(0xFFE5B23E)),
            label: AppStrings.t(context, 'home'),
          ),
          NavigationDestination(
            icon: Badge(
              isLabelVisible: appState.incomingChats.isNotEmpty,
              label: Text('${appState.incomingChats.length}'),
              child: const Icon(Icons.shopping_bag_outlined),
            ),
            selectedIcon: const Icon(Icons.shopping_bag, color: Color(0xFFE5B23E)),
            label: AppStrings.t(context, 'orders'),
          ),
          NavigationDestination(
            icon: const Icon(Icons.account_balance_wallet_outlined),
            selectedIcon:
                const Icon(Icons.account_balance_wallet, color: Color(0xFFE5B23E)),
            label: AppStrings.t(context, 'wallet'),
          ),
          NavigationDestination(
            icon: Badge(
              isLabelVisible: appState.unreadNoticeCount > 0,
              label: Text('${appState.unreadNoticeCount}'),
              child: const Icon(Icons.notifications_none),
            ),
            selectedIcon: const Icon(Icons.notifications, color: Color(0xFFE5B23E)),
            label: AppStrings.t(context, 'notice'),
          ),
          NavigationDestination(
            icon: const Icon(Icons.person_outline),
            selectedIcon: const Icon(Icons.person, color: Color(0xFFE5B23E)),
            label: AppStrings.t(context, 'profile'),
          ),
        ],
      ),
    );
  }

  PreferredSizeWidget _buildContextualAppBar(
    BuildContext context,
    AppState appState,
    Astrologer astro,
  ) {
    final isDark = appState.isDarkMode;

    // TAB 1: ORDERS (Pink Rose AppBar + Contextual Refresh / Search+Filter)
    if (_tabIdx == 1) {
      return AppBar(
        backgroundColor: _kPartnerRose,
        foregroundColor: Colors.white,
        elevation: 0,
        title: Text(
          AppStrings.t(context, 'orders'),
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 19),
        ),
        actions: [
          if (_ordersSubIdx == 0)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 9, horizontal: 12),
              child: ElevatedButton.icon(
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      duration: Duration(seconds: 1),
                      content: Text('Waitlist refreshed.'),
                    ),
                  );
                },
                icon: const Icon(Icons.refresh, size: 16),
                label: Text(AppStrings.t(context, 'refresh'),
                    style: const TextStyle(fontWeight: FontWeight.w600)),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.white,
                  foregroundColor: const Color(0xFF1E293B),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20)),
                ),
              ),
            ),
          if (_ordersSubIdx == 3) ...[
            IconButton(
              icon: const Icon(Icons.search, color: Colors.white),
              onPressed: () =>
                  setState(() => _mallSearchVisible = !_mallSearchVisible),
            ),
            IconButton(
              icon: const Icon(Icons.filter_alt_outlined, color: Colors.white),
              onPressed: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                      content: Text('Showing all CLOSED & ACTIVE AstroMall orders.')),
                );
              },
            ),
          ],
        ],
      );
    }

    // TAB 2: WALLET
    if (_tabIdx == 2) {
      return AppBar(
        backgroundColor: _kPartnerRose,
        foregroundColor: Colors.white,
        elevation: 0,
        title: Text(AppStrings.t(context, 'wallet'),
            style: const TextStyle(fontWeight: FontWeight.w500)),
        actions: [
          IconButton(
            icon: const Icon(Icons.translate_outlined),
            onPressed: () => AppStrings.showLanguagePicker(context),
          ),
        ],
      );
    }

    // TAB 3: NOTICE
    if (_tabIdx == 3) {
      return AppBar(
        backgroundColor: _kPartnerRose,
        foregroundColor: Colors.white,
        elevation: 0,
        title: Text(AppStrings.t(context, 'notice'),
            style: const TextStyle(fontWeight: FontWeight.w500)),
        actions: [
          TextButton(
            onPressed: appState.markAllNoticesRead,
            child: const Text('Mark Read', style: TextStyle(color: Colors.white)),
          ),
        ],
      );
    }

    // TAB 4: ASTROLOGER PROFILE
    if (_tabIdx == 4) {
      return AppBar(
        backgroundColor: _kPartnerRose,
        foregroundColor: Colors.white,
        elevation: 0,
        title: Text(AppStrings.t(context, 'astro_profile'),
            style: const TextStyle(fontWeight: FontWeight.w500)),
        actions: [
          IconButton(
            icon: const Icon(Icons.translate_outlined),
            onPressed: () => AppStrings.showLanguagePicker(context),
          ),
        ],
      );
    }

    // TAB 0: HOME (Unified Cosmic Navy Brand Header)
    final isOnline = astro.isAnyChannelOnline;
    return AppBar(
      backgroundColor: const Color(0xFF0F172A),
      foregroundColor: Colors.white,
      elevation: 0.5,
      titleSpacing: 12,
      title: Row(
        children: [
          InkWell(
            onTap: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  duration: Duration(seconds: 1),
                  content: Text('Synced live partner status with Astro With You.'),
                ),
              );
            },
            borderRadius: BorderRadius.circular(10),
            child: Container(
              padding: const EdgeInsets.all(7),
              decoration: BoxDecoration(
                color: Colors.white12,
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(Icons.sync, size: 18, color: Color(0xFFF4C44E)),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        astro.name,
                        style: const TextStyle(
                            fontSize: 16, fontWeight: FontWeight.bold),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Container(
                      width: 10,
                      height: 10,
                      decoration: BoxDecoration(
                        color: isOnline
                            ? const Color(0xFF16A34A)
                            : const Color(0xFFDC2626),
                        shape: BoxShape.circle,
                      ),
                    ),
                  ],
                ),
                Text(
                  'ID: ${astro.partnerCode}',
                  style: TextStyle(fontSize: 11.5, color: Colors.grey.shade500),
                ),
              ],
            ),
          ),
        ],
      ),
      actions: [
        IconButton(
          tooltip: AppStrings.t(context, 'select_language'),
          icon: const Icon(Icons.translate_outlined, size: 21),
          onPressed: () => AppStrings.showLanguagePicker(context),
        ),
        IconButton(
          tooltip: AppStrings.t(context, 'notice'),
          icon: const Icon(Icons.notifications_none, size: 22),
          onPressed: () => _switchTab(3),
        ),
        IconButton(
          tooltip: AppStrings.t(context, 'settings'),
          icon: const Icon(Icons.settings_outlined, size: 21),
          onPressed: () => Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => PartnerSettingsScreen(astrologer: astro),
            ),
          ),
        ),
        IconButton(
          tooltip: AppStrings.t(context, 'support_chat'),
          icon: const Icon(Icons.support_agent_outlined, size: 22),
          onPressed: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const SupportChatScreen()),
          ),
        ),
      ],
    );
  }

  // ============================================================================
  // TAB 1: ASTROLOGER PARTNER HOME DASHBOARD
  // ============================================================================
  Widget _buildHomeTab(BuildContext context, AppState appState, Astrologer astro) {
    final targetMins = 480;
    final completedMins = astro.performance.availMinsToday;
    final remainingHours = ((targetMins - completedMins).clamp(0, targetMins) / 60);
    final progressRatio = (completedMins / targetMins).clamp(0.0, 1.0);

    return ListView(
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 24),
      children: [
        // 0. TOP LIVE CONSULTATION REQUESTS & 1-TAP DEMO CHAT (Test Suggest Item & Anti-Bypass)
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFF0F172A), Color(0xFF1E2952)],
            ),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: const Color(0xFFE5B23E), width: 1.2),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(Icons.mark_chat_unread_outlined,
                      color: Color(0xFFF4C44E), size: 22),
                  const SizedBox(width: 8),
                  const Expanded(
                    child: Text(
                      'Live Consultation Desk (Demo Chat)',
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 15,
                      ),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: const Color(0xFF16A34A),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Text(
                      'LIVE',
                      style: TextStyle(
                          color: Colors.white,
                          fontSize: 10,
                          fontWeight: FontWeight.bold),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              const Text(
                'Open a live consultation chat to test In-Chat AstroMall Item Suggestions & Anti-Bypass Contact Masking.',
                style: TextStyle(color: Colors.white70, fontSize: 12),
              ),
              if (appState.incomingChats.isNotEmpty) ...[
                const SizedBox(height: 10),
                ...appState.incomingChats.take(1).map(
                  (req) => Container(
                    padding: const EdgeInsets.all(10),
                    margin: const EdgeInsets.only(bottom: 10),
                    decoration: BoxDecoration(
                      color: Colors.white10,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Row(
                      children: [
                        const CircleAvatar(
                          radius: 18,
                          backgroundColor: Color(0xFFE5B23E),
                          child: Icon(Icons.person,
                              color: Color(0xFF0F172A), size: 19),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                req.customerName,
                                style: const TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 13.5),
                              ),
                              Text(
                                req.questionPreview,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                    color: Colors.white70, fontSize: 11.5),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ] else
                const SizedBox(height: 10),
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: () {
                    final seekerName = appState.incomingChats.isNotEmpty
                        ? appState.incomingChats.first.customerName
                        : 'Rohan Malhotra';
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => ChatScreen(
                          astrologer: astro,
                          isFreeTrial: false,
                          customerNameOverride: seekerName,
                        ),
                      ),
                    );
                  },
                  icon: const Icon(Icons.chat, size: 18),
                  label: const Text(
                    'Open Live Demo Chat (Test Suggest & Anti-Bypass)',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                  ),
                  style: FilledButton.styleFrom(
                    backgroundColor: const Color(0xFFE5B23E),
                    foregroundColor: const Color(0xFF0F172A),
                    padding: const EdgeInsets.symmetric(vertical: 11),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),

        // 1. CONSULTATION CHANNELS CARD (Chat / Call / Video Call)
        _surfaceCard(
          borderColor: const Color(0xFF86EFAC),
          child: Column(
            children: [
              _channelToggleRow(
                label: AppStrings.t(context, 'chat'),
                rate: astro.ratePerMin / 2,
                value: astro.chatEnabled,
                stamp: astro.chatLastChanged,
                onChanged: (v) =>
                    appState.toggleAstrologerChannel(astro.id, SessionChannel.chat, v),
              ),
              const Divider(height: 12),
              _channelToggleRow(
                label: AppStrings.t(context, 'call'),
                rate: astro.callRatePerMin / 2,
                value: astro.callEnabled,
                stamp: astro.callLastChanged,
                onChanged: (v) =>
                    appState.toggleAstrologerChannel(astro.id, SessionChannel.call, v),
              ),
              const Divider(height: 12),
              _channelToggleRow(
                label: AppStrings.t(context, 'video_call'),
                rate: astro.videoRatePerMin / 2,
                value: astro.videoCallEnabled,
                stamp: astro.videoLastChanged,
                onChanged: (v) => appState.toggleAstrologerChannel(
                    astro.id, SessionChannel.videoCall, v),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),

        // 2. PO@5 SPECIAL OFFER CARD
        Container(
          decoration: BoxDecoration(
            color: appState.isDarkMode
                ? const Color(0xFF1F1D14)
                : const Color(0xFFFFFDF0),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: const Color(0xFFEAB308), width: 1.1),
          ),
          clipBehavior: Clip.antiAlias,
          child: Column(
            children: [
              Container(
                width: double.infinity,
                color: const Color(0xFFFEF08A),
                padding: const EdgeInsets.symmetric(vertical: 7),
                child: const Text(
                  'Special offer to attract new users!',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 13,
                    color: Color(0xFF1E293B),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(14),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'PO@5 - Paid Users',
                            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Users get 5 sessions at ₹5/min. Astrologer gets up to ₹2.5/min. You may receive PO@5 calls or chats even if your button is disabled.',
                            style: TextStyle(
                                fontSize: 11.5, color: Colors.grey.shade600, height: 1.35),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 10),
                    InkWell(
                      onTap: () =>
                          appState.togglePo5Offer(astro.id, !astro.po5OfferEnabled),
                      borderRadius: BorderRadius.circular(20),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                        decoration: BoxDecoration(
                          color: Theme.of(context).cardColor,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: Colors.grey.shade400),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              astro.po5OfferEnabled ? 'On' : 'Off',
                              style: const TextStyle(
                                  fontWeight: FontWeight.bold, fontSize: 12),
                            ),
                            const SizedBox(width: 6),
                            Container(
                              width: 14,
                              height: 14,
                              decoration: BoxDecoration(
                                color: astro.po5OfferEnabled
                                    ? const Color(0xFFFACC15)
                                    : Colors.grey.shade400,
                                shape: BoxShape.circle,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),

        // 3. QUICK DND CARD
        _surfaceCard(
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: const Color(0xFFF1F5F9),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(Icons.notifications_off_outlined,
                    color: Color(0xFF475569)),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Text('Quick DND',
                            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                        const SizedBox(width: 6),
                        GestureDetector(
                          onTap: () => ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text(
                                'Quick DND pauses emergency sessions and marks your status as Busy.',
                              ),
                            ),
                          ),
                          child: const Icon(Icons.info, size: 17, color: Color(0xFF0284C7)),
                        ),
                      ],
                    ),
                    Text('Pause emergency sessions.',
                        style: TextStyle(fontSize: 12.5, color: Colors.grey.shade600)),
                  ],
                ),
              ),
              Switch(
                value: astro.quickDndEnabled,
                activeThumbColor: const Color(0xFFDC2626),
                onChanged: (v) => appState.toggleQuickDnd(astro.id, v),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),

        // 4. MY REST TIME CARD
        InkWell(
          onTap: () => _openRestTimeEditor(context, appState, astro),
          borderRadius: BorderRadius.circular(14),
          child: _surfaceCard(
            borderColor: const Color(0xFFE5B23E),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFF8E1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(Icons.nightlight_round, color: Color(0xFFF472B6)),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('My Rest Time',
                          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                      const SizedBox(height: 2),
                      Text(
                        'Rest Time: ${astro.restStartTime} - ${astro.restEndTime}',
                        style: TextStyle(fontSize: 12.5, color: Colors.grey.shade600),
                      ),
                    ],
                  ),
                ),
                const Icon(Icons.chevron_right),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),

        // 5. MONTHLY EARNING ACKNOWLEDGMENT + VIEW INVOICE CARD
        Container(
          decoration: BoxDecoration(
            color: Theme.of(context).cardColor,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: const Color(0xFFE5B23E)),
          ),
          clipBehavior: Clip.antiAlias,
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(14),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${astro.monthlyEarningLabel} - ₹${astro.monthlyEarningAmount.toStringAsFixed(1)}',
                            style: const TextStyle(
                                fontWeight: FontWeight.bold, fontSize: 15),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            astro.monthlyEarningAcknowledged
                                ? 'Acknowledged • Queued with Admin for payout'
                                : 'Acknowledge for payout process',
                            style: TextStyle(
                              fontSize: 12,
                              color: astro.monthlyEarningAcknowledged
                                  ? Colors.green
                                  : Colors.grey.shade600,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    OutlinedButton(
                      onPressed: astro.monthlyEarningAcknowledged
                          ? null
                          : () {
                              appState.acknowledgeMonthlyEarning(astro.id);
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text(
                                      'Monthly earning acknowledged & sent to Admin Finance!'),
                                  backgroundColor: Colors.green,
                                ),
                              );
                            },
                      style: OutlinedButton.styleFrom(
                        side: BorderSide(
                          color: astro.monthlyEarningAcknowledged
                              ? Colors.green
                              : const Color(0xFFE5B23E),
                        ),
                      ),
                      child: Text(astro.monthlyEarningAcknowledged ? 'Done' : 'Acknowledge'),
                    ),
                  ],
                ),
              ),
              InkWell(
                onTap: () => _openInvoiceSheet(context, astro),
                child: Container(
                  width: double.infinity,
                  color: appState.isDarkMode
                      ? Colors.white10
                      : const Color(0xFFF1F5F9),
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                  child: const Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'View Invoice',
                        style: TextStyle(
                          color: Color(0xFF0F172A),
                          fontWeight: FontWeight.w600,
                          fontSize: 12.5,
                        ),
                      ),
                      Icon(Icons.chevron_right, size: 18, color: Color(0xFF0F172A)),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),

        // 6. VIDEO INTRODUCTION CARD
        _surfaceCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(AppStrings.t(context, 'introduction'),
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                    decoration: BoxDecoration(
                      color: const Color(0xFF3B82F6),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Text('New',
                        style: TextStyle(
                            color: Colors.white,
                            fontSize: 11,
                            fontWeight: FontWeight.bold)),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: const Color(0xFFFCE7F3),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(Icons.play_arrow_rounded,
                        color: Color(0xFFBE185D), size: 28),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Video introduction',
                            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                        Text(
                          astro.videoIntroName != null
                              ? 'Uploaded: ${astro.videoIntroName}'
                              : 'Shows at the top of your profile.',
                          style: TextStyle(
                            fontSize: 12,
                            color: astro.videoIntroName != null
                                ? Colors.green
                                : Colors.grey.shade600,
                          ),
                        ),
                      ],
                    ),
                  ),
                  FilledButton(
                    onPressed: () => _pickVideoIntroduction(context, appState, astro),
                    style: FilledButton.styleFrom(
                      backgroundColor: const Color(0xFF0F172A),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
                    ),
                    child: Text(astro.videoIntroName != null ? 'Update' : 'Add'),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),

        // 7. TODAY'S PROGRESS + CHECK PERFORMANCE
        _surfaceCard(
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text("Today's Progress",
                        style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                    const SizedBox(height: 6),
                    Text(
                      'Only ${remainingHours.toStringAsFixed(1)} hours left to complete your 8 hours online target.',
                      style: TextStyle(
                          fontSize: 12.5, color: Colors.grey.shade600, height: 1.35),
                    ),
                    const SizedBox(height: 12),
                    OutlinedButton(
                      onPressed: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) =>
                              PerformanceDashboardScreen(astrologer: astro),
                        ),
                      ),
                      style: OutlinedButton.styleFrom(
                        side: const BorderSide(color: Color(0xFFE5B23E)),
                      ),
                      child: const Text('Check Performance'),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 14),
              SizedBox(
                width: 96,
                height: 96,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    CircularProgressIndicator(
                      value: progressRatio,
                      strokeWidth: 7,
                      backgroundColor: Colors.grey.shade300,
                      color: const Color(0xFF16A34A),
                    ),
                    Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            '${completedMins}m',
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 15,
                              color: Color(0xFF0F172A),
                            ),
                          ),
                          Text(
                            completedMins == 0 ? "Let's Start" : 'Online',
                            style: TextStyle(fontSize: 10.5, color: Colors.grey.shade600),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),

        // 8. START PAID SESSION WITH USERS
        _surfaceCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Start Paid Session with Users',
                      style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                  TextButton(
                    onPressed: () => _switchTab(1, ordersSubTab: 1),
                    child: const Text('View All'),
                  ),
                ],
              ),
              SizedBox(
                height: 146,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: appState.paidLeads.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 10),
                  itemBuilder: (_, idx) {
                    final lead = appState.paidLeads[idx];
                    return Container(
                      width: 264,
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Theme.of(context).cardColor,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: Colors.grey.shade300),
                      ),
                      child: Column(
                        children: [
                          Row(
                            children: [
                              CircleAvatar(
                                radius: 22,
                                backgroundColor: Color(lead.avatarColor),
                                child: Text(lead.initials,
                                    style: const TextStyle(
                                        color: Colors.white,
                                        fontWeight: FontWeight.bold)),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(lead.userName,
                                        style: const TextStyle(
                                            fontWeight: FontWeight.bold, fontSize: 14.5)),
                                    Text(lead.spentBadge,
                                        style: TextStyle(
                                            fontSize: 12, color: Colors.grey.shade600)),
                                  ],
                                ),
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 8, vertical: 4),
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(color: Colors.grey.shade400),
                                ),
                                child: Row(
                                  children: [
                                    const Icon(Icons.access_time, size: 12),
                                    const SizedBox(width: 3),
                                    Text('${lead.availableMinutes} min',
                                        style: const TextStyle(fontSize: 11)),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          const Spacer(),
                          Row(
                            children: [
                              Expanded(
                                child: OutlinedButton.icon(
                                  onPressed: () {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (_) => CallSessionScreen(
                                          astrologer: astro,
                                          peerName: lead.userName,
                                          channel: SessionChannel.call,
                                          effectiveRatePerMin: astro.callRatePerMin,
                                        ),
                                      ),
                                    );
                                  },
                                  icon: const Icon(Icons.call, size: 15),
                                  label: const Text('Call Now',
                                      style: TextStyle(fontSize: 12)),
                                  style: OutlinedButton.styleFrom(
                                    foregroundColor: const Color(0xFF15803D),
                                    side: const BorderSide(color: Color(0xFF86EFAC)),
                                    padding: const EdgeInsets.symmetric(vertical: 8),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: OutlinedButton.icon(
                                  onPressed: () {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (_) => ChatScreen(
                                          astrologer: astro,
                                          isFreeTrial: false,
                                        ),
                                      ),
                                    );
                                  },
                                  icon: const Icon(Icons.chat_bubble_outline, size: 15),
                                  label: const Text('Chat Now',
                                      style: TextStyle(fontSize: 12)),
                                  style: OutlinedButton.styleFrom(
                                    foregroundColor: const Color(0xFF15803D),
                                    side: const BorderSide(color: Color(0xFF86EFAC)),
                                    padding: const EdgeInsets.symmetric(vertical: 8),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),

        // 9. BRING YOUR LOYAL USERS BACK
        InkWell(
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const LoyalUsersScreen()),
          ),
          borderRadius: BorderRadius.circular(14),
          child: _surfaceCard(
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Row(
                        children: [
                          Icon(Icons.forum_outlined, size: 19),
                          SizedBox(width: 8),
                          Text('Bring your Loyal Users Back',
                              style: TextStyle(
                                  fontWeight: FontWeight.bold, fontSize: 15)),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        "List of your loyal users who haven't spoken to you in a while",
                        style: TextStyle(fontSize: 12.5, color: Colors.grey.shade600),
                      ),
                    ],
                  ),
                ),
                const Icon(Icons.chevron_right),
              ],
            ),
          ),
        ),
        const SizedBox(height: 14),

        // 10. 14-ITEM FEATURE SHORTCUT GRID
        GridView.count(
          crossAxisCount: 3,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisSpacing: 10,
          mainAxisSpacing: 10,
          childAspectRatio: 0.94,
          children: [
            _gridTile(
              label: AppStrings.t(context, 'call'),
              icon: Icons.call_outlined,
              circleBg: const Color(0xFFD9F3EA),
              onTap: () => _switchTab(1, ordersSubTab: 2),
            ),
            _gridTile(
              label: AppStrings.t(context, 'chat'),
              icon: Icons.chat_bubble_outline,
              circleBg: const Color(0xFFF3DDD9),
              onTap: () => _switchTab(1, ordersSubTab: 1),
            ),
            _gridTile(
              label: AppStrings.t(context, 'astromall'),
              icon: Icons.shopping_bag_outlined,
              circleBg: const Color(0xFFE4E2FA),
              onTap: () => _switchTab(1, ordersSubTab: 3),
            ),
            _gridTile(
              label: AppStrings.t(context, 'waitlist'),
              icon: Icons.receipt_long_outlined,
              circleBg: const Color(0xFFE7ECF2),
              onTap: () => _switchTab(1, ordersSubTab: 0),
            ),
            _gridTile(
              label: 'Go Live',
              icon: Icons.live_tv_outlined,
              circleBg: const Color(0xFFFCE2DC),
              onTap: () => _launchLiveBroadcast(context, astro),
            ),
            _gridTile(
              label: 'Assistant\nChat',
              icon: Icons.support_agent,
              circleBg: const Color(0xFFD9F2E2),
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const AssistantChatScreen()),
              ),
            ),
            _gridTile(
              label: 'Suggested\nRemedies',
              icon: Icons.volunteer_activism_outlined,
              circleBg: const Color(0xFFFAF3C8),
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => SuggestedRemediesScreen(astrologer: astro),
                ),
              ),
            ),
            _gridTile(
              label: 'My\nCommunity',
              icon: Icons.groups_outlined,
              circleBg: const Color(0xFFDDF3E4),
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => MyCommunityScreen(astrologer: astro),
                ),
              ),
            ),
            _gridTile(
              label: 'Offers',
              icon: Icons.card_giftcard_outlined,
              circleBg: const Color(0xFFFCE4DC),
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const PartnerOffersScreen()),
              ),
            ),
            _gridTile(
              label: AppStrings.t(context, 'my_reviews'),
              icon: Icons.star_border_rounded,
              circleBg: const Color(0xFFE3F5DF),
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => MyReviewsScreen(astrologer: astro)),
              ),
            ),
            _gridTile(
              label: AppStrings.t(context, 'wallet'),
              icon: Icons.account_balance_wallet_outlined,
              circleBg: const Color(0xFFDDF5E4),
              onTap: () => _switchTab(2),
            ),
            _gridTile(
              label: AppStrings.t(context, 'settings'),
              icon: Icons.settings_outlined,
              circleBg: const Color(0xFFFCE6E2),
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => PartnerSettingsScreen(astrologer: astro),
                ),
              ),
            ),
            _gridTile(
              label: 'Support',
              icon: Icons.headset_mic_outlined,
              circleBg: const Color(0xFFDFEEFD),
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const SupportChatScreen()),
              ),
            ),
            _gridTile(
              label: AppStrings.t(context, 'profile'),
              icon: Icons.account_circle_outlined,
              circleBg: const Color(0xFFFADCEB),
              onTap: () => _switchTab(4),
            ),
          ],
        ),
        const SizedBox(height: 14),

        // 11. AUTO BOOST YOUR PROFILE
        _surfaceCard(
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Auto Boost your profile',
                      style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15.5)),
                  Row(
                    children: [
                      const Icon(Icons.history, size: 20),
                      const SizedBox(width: 8),
                      GestureDetector(
                        onTap: () => ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text(
                              'Auto Boost ranks your profile at the top of the Customer Consult Marketplace.',
                            ),
                          ),
                        ),
                        child: const Icon(Icons.info_outline, size: 20),
                      ),
                    ],
                  ),
                ],
              ),
              const Divider(height: 20),
              Row(
                children: [
                  const CircleAvatar(
                    radius: 18,
                    backgroundColor: Color(0xFFF1F5F9),
                    child: Icon(Icons.chat_bubble_outline,
                        size: 18, color: Color(0xFF334155)),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(AppStrings.t(context, 'chat'),
                        style: const TextStyle(
                            fontWeight: FontWeight.w600, fontSize: 14.5)),
                  ),
                  Switch(
                    value: astro.autoBoostChat,
                    activeThumbColor: const Color(0xFF16A34A),
                    onChanged: (v) => appState.toggleAutoBoost(astro.id, chat: v),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Row(
                children: [
                  const CircleAvatar(
                    radius: 18,
                    backgroundColor: Color(0xFFF1F5F9),
                    child: Icon(Icons.call_outlined, size: 18, color: Color(0xFF334155)),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(AppStrings.t(context, 'call'),
                        style: const TextStyle(
                            fontWeight: FontWeight.w600, fontSize: 14.5)),
                  ),
                  Switch(
                    value: astro.autoBoostCall,
                    activeThumbColor: const Color(0xFF16A34A),
                    onChanged: (v) => appState.toggleAutoBoost(astro.id, call: v),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),

        // 12. FEEDBACK TO THE CEO OFFICE!
        InkWell(
          onTap: () => _openCeoFeedbackDialog(context, appState, astro),
          borderRadius: BorderRadius.circular(14),
          child: _surfaceCard(
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Row(
                        children: [
                          Icon(Icons.forum_outlined, size: 19),
                          SizedBox(width: 8),
                          Text('Feedback to the CEO Office!',
                              style: TextStyle(
                                  fontWeight: FontWeight.bold, fontSize: 15)),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Please share your honest feedback to help us improve',
                        style: TextStyle(fontSize: 12.5, color: Colors.grey.shade600),
                      ),
                    ],
                  ),
                ),
                const Icon(Icons.chevron_right),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),

        // 13. TRAINING VIDEOS CAROUSEL
        _surfaceCard(
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Row(
                    children: [
                      Icon(Icons.play_circle_outline,
                          color: Color(0xFF0F172A), size: 22),
                      SizedBox(width: 8),
                      Text('Training Videos',
                          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15.5)),
                    ],
                  ),
                  TextButton(
                    onPressed: () => Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const TrainingVideosScreen()),
                    ),
                    child: const Text('View All',
                        style: TextStyle(color: Color(0xFF0F172A))),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              SizedBox(
                height: 132,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: MockData.trainingModules.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 10),
                  itemBuilder: (_, idx) {
                    final m = MockData.trainingModules[idx];
                    return InkWell(
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (_) => TrainingVideosScreen(initialModule: m)),
                      ),
                      borderRadius: BorderRadius.circular(12),
                      child: SizedBox(
                        width: 130,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              height: 76,
                              width: 130,
                              decoration: BoxDecoration(
                                color: Color(m.tintColor),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: const Icon(Icons.ondemand_video_rounded,
                                  size: 30, color: Color(0xFF0F172A)),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              m.title,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                  fontWeight: FontWeight.bold, fontSize: 12),
                            ),
                            Text('${m.videoCount} videos',
                                style: TextStyle(
                                    fontSize: 11, color: Colors.grey.shade600)),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // ============================================================================
  // TAB 2: ORDERS (Exact 4-Tab Bar: Waitlist | Chat | Call | AstroMall)
  // ============================================================================
  Widget _buildOrdersTab(BuildContext context, AppState appState, Astrologer astro) {
    final waitlist = appState.waitlist;
    return Column(
      children: [
        Material(
          color: Theme.of(context).cardColor,
          elevation: 0.5,
          child: TabBar(
            controller: _ordersTabCtrl,
            labelColor: appState.isDarkMode ? const Color(0xFFF4C44E) : const Color(0xFF0F172A),
            unselectedLabelColor: Colors.grey.shade600,
            indicatorColor: const Color(0xFFE5B23E),
            indicatorWeight: 2.5,
            labelStyle: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13.5),
            tabs: [
              Tab(text: AppStrings.t(context, 'waitlist')),
              Tab(text: AppStrings.t(context, 'chat')),
              Tab(text: AppStrings.t(context, 'call')),
              Tab(text: AppStrings.t(context, 'astromall')),
            ],
          ),
        ),
        Expanded(
          child: TabBarView(
            controller: _ordersTabCtrl,
            children: [
              // 1. Waitlist sub-tab
              waitlist.isEmpty
                  ? Center(
                      child: Padding(
                        padding: const EdgeInsets.all(24),
                        child: Text(
                          AppStrings.t(context, 'no_waitlist'),
                          textAlign: TextAlign.center,
                          style: TextStyle(fontSize: 15, color: Colors.grey.shade600),
                        ),
                      ),
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.all(14),
                      itemCount: waitlist.length,
                      itemBuilder: (_, idx) {
                        final w = waitlist[idx];
                        return Card(
                          margin: const EdgeInsets.only(bottom: 10),
                          child: ListTile(
                            title: Text(w.customerName,
                                style: const TextStyle(fontWeight: FontWeight.bold)),
                            subtitle: Text(w.birthSummary),
                            trailing: FilledButton(
                              onPressed: () {
                                appState.removeWaitlistEntry(w.id);
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => ChatScreen(
                                      astrologer: astro,
                                      isFreeTrial: false,
                                      customerNameOverride: w.customerName,
                                    ),
                                  ),
                                );
                              },
                              style:
                                  FilledButton.styleFrom(backgroundColor: Colors.green),
                              child: const Text('Accept'),
                            ),
                          ),
                        );
                      },
                    ),

              // 2. Chat History sub-tab (Embedded with "+ Create default message")
              CallChatHistoryScreen(
                astrologer: astro,
                isChatHistory: true,
                embedded: true,
              ),

              // 3. Call History sub-tab (Embedded)
              CallChatHistoryScreen(
                astrologer: astro,
                isChatHistory: false,
                embedded: true,
              ),

              // 4. AstroMall Orders & Listings sub-tab (Embedded)
              AstromallOrdersScreen(
                astrologer: astro,
                embedded: true,
                showSearchExternal: _mallSearchVisible,
              ),
            ],
          ),
        ),
      ],
    );
  }

  // ============================================================================
  // TAB 3: WALLET
  // ============================================================================
  Widget _buildWalletTab(BuildContext context, AppState appState, Astrologer astro) {
    final myPayouts = appState.payoutRequests
        .where((p) => p.astrologerEmail.toLowerCase() == astro.email.toLowerCase())
        .toList();
    final showTodayEmpty =
        _walletPeriod == 'Today' && astro.todayAstromallEarnings == 0;
    final availBal = _walletPeriod == 'Today' ? 0.0 : astro.walletEarnings;
    final payableAmt = _walletPeriod == 'Today' ? 0.0 : (astro.walletEarnings * 0.9);
    final mallEarn = _walletPeriod == 'Today'
        ? astro.todayAstromallEarnings
        : (236.50 + astro.todayAstromallEarnings);

    return ListView(
      padding: const EdgeInsets.all(14),
      children: [
        Row(
          children: [
            Expanded(
              child: _surfaceCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Last 3 Months Earnings',
                        style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600)),
                    const SizedBox(height: 6),
                    Text(
                      '₹${NumberFormat('#,##0').format(astro.walletLast3Months)}',
                      style: const TextStyle(
                        color: Color(0xFF16A34A),
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _surfaceCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Monthly Earnings',
                        style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600)),
                    const SizedBox(height: 6),
                    Text(
                      '₹${NumberFormat('#,##0').format(astro.walletMonthly)}',
                      style: const TextStyle(
                        color: Color(0xFF16A34A),
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        InkWell(
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(
                builder: (_) => PerformanceDashboardScreen(astrologer: astro)),
          ),
          borderRadius: BorderRadius.circular(14),
          child: _surfaceCard(
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Weekly Earnings',
                          style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600)),
                      const SizedBox(height: 6),
                      Text(
                        '₹${NumberFormat('#,##0').format(astro.walletWeekly)}',
                        style: const TextStyle(
                          color: Color(0xFF16A34A),
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    const Text('Rank',
                        style: TextStyle(
                            color: Color(0xFFE5B23E),
                            fontWeight: FontWeight.bold,
                            fontSize: 13)),
                    const SizedBox(height: 4),
                    Text(
                      '${astro.partnerRank}',
                      style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
                const SizedBox(width: 10),
                const Icon(Icons.chevron_right),
              ],
            ),
          ),
        ),
        const SizedBox(height: 10),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14),
          decoration: BoxDecoration(
            color: Theme.of(context).cardColor,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.grey.shade400),
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              value: _walletPeriod,
              isExpanded: true,
              style: TextStyle(
                color: appState.isDarkMode ? Colors.white : const Color(0xFF312E81),
                fontWeight: FontWeight.w600,
                fontSize: 15,
              ),
              items: const ['Today', 'Last 7 Days', 'This Month', 'All Time']
                  .map(
                    (p) => DropdownMenuItem(
                      value: p,
                      child: Center(child: Text(p)),
                    ),
                  )
                  .toList(),
              onChanged: (v) {
                if (v != null) setState(() => _walletPeriod = v);
              },
            ),
          ),
        ),
        const SizedBox(height: 10),
        InkWell(
          onTap: () {
            if (astro.walletEarnings < 500) return;
            final amt = astro.walletEarnings >= 1000 ? 1000.0 : astro.walletEarnings;
            appState.requestAstrologerPayout(
              astrologer: astro,
              amount: amt,
              upiOrBank: '${astro.email.split('@').first}@okicici',
            );
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content:
                    Text('Payout request of ₹${amt.toStringAsFixed(0)} submitted to Admin!'),
                backgroundColor: Colors.green,
              ),
            );
          },
          borderRadius: BorderRadius.circular(14),
          child: _surfaceCard(
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Available Balance',
                          style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w500)),
                      const SizedBox(height: 6),
                      Text(
                        '₹${availBal.toStringAsFixed(0)}',
                        style: const TextStyle(
                          color: Color(0xFF16A34A),
                          fontSize: 19,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Payable Amount',
                          style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w500)),
                      const SizedBox(height: 6),
                      Text(
                        '₹${payableAmt.toStringAsFixed(0)}',
                        style: const TextStyle(
                          color: Color(0xFF16A34A),
                          fontSize: 19,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
                const Icon(Icons.chevron_right),
              ],
            ),
          ),
        ),
        const SizedBox(height: 10),
        InkWell(
          onTap: () => _switchTab(1, ordersSubTab: 3),
          borderRadius: BorderRadius.circular(14),
          child: _surfaceCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "$_walletPeriod's Astromall",
                  style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('Earnings', style: TextStyle(fontSize: 13)),
                          const SizedBox(height: 4),
                          Text(
                            '₹${mallEarn.toStringAsFixed(0)}',
                            style: const TextStyle(
                              color: Color(0xFF16A34A),
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('Pending Earnings', style: TextStyle(fontSize: 13)),
                          const SizedBox(height: 4),
                          Text(
                            '₹${astro.todayAstromallPending.toStringAsFixed(0)}',
                            style: const TextStyle(
                              color: Color(0xFF16A34A),
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Icon(Icons.chevron_right),
                  ],
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 18),
        if (showTodayEmpty)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 42),
            child: Center(
              child: Text(
                'No Transactions Available',
                style: TextStyle(fontSize: 14.5, color: Color(0xFF64748B)),
              ),
            ),
          )
        else ...[
          const Text('Payout & Session Ledger',
              style: TextStyle(fontSize: 15.5, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          ...myPayouts.map(
            (p) => Card(
              margin: const EdgeInsets.only(bottom: 8),
              child: ListTile(
                leading: CircleAvatar(
                  backgroundColor:
                      p.status == 'Paid' ? Colors.green.shade50 : Colors.orange.shade50,
                  child: Icon(
                    p.status == 'Paid' ? Icons.check : Icons.schedule,
                    color: p.status == 'Paid' ? Colors.green : Colors.orange,
                  ),
                ),
                title: Text('₹${p.amountInr.toStringAsFixed(0)} • ${p.upiOrBank}'),
                subtitle: Text(DateFormat('dd MMM, hh:mm a').format(p.requestedAt)),
                trailing: Chip(label: Text(p.status, style: const TextStyle(fontSize: 11))),
              ),
            ),
          ),
        ],
      ],
    );
  }

  // ============================================================================
  // TAB 4: NOTICE
  // ============================================================================
  Widget _buildNoticeTab(BuildContext context, AppState appState) {
    return ListView(
      padding: const EdgeInsets.all(14),
      children: [
        ...appState.notices.map(
          (n) => Card(
            margin: const EdgeInsets.only(bottom: 10),
            child: ListTile(
              leading: CircleAvatar(
                backgroundColor: const Color(0xFF0F172A),
                child: Text(
                  n.tag.substring(0, 1),
                  style: const TextStyle(color: Color(0xFFF4C44E)),
                ),
              ),
              title: Text(n.title,
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
              subtitle: Text(
                '${n.body}\n${DateFormat('dd MMM, hh:mm a').format(n.createdAt)}',
                style: const TextStyle(fontSize: 12),
              ),
              isThreeLine: true,
            ),
          ),
        ),
      ],
    );
  }

  // ============================================================================
  // TAB 5: ASTROLOGER PROFILE MENU (Exact Match to Profile Screenshots)
  // ============================================================================
  Widget _buildProfileMenuTab(
    BuildContext context,
    AppState appState,
    Astrologer astro,
  ) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 24),
      children: [
        // Top Profile Summary Card
        _surfaceCard(
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(2.5),
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: LinearGradient(
                    colors: [Color(0xFFFDE047), Color(0xFFE5B23E)],
                  ),
                ),
                child: CircleAvatar(
                  radius: 30,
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
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${astro.name} (${astro.partnerCode})',
                      style: const TextStyle(
                          fontWeight: FontWeight.bold, fontSize: 16.5),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      astro.email,
                      style: TextStyle(fontSize: 13, color: Colors.grey.shade600),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      astro.registeredPhone,
                      style: TextStyle(fontSize: 12.5, color: Colors.grey.shade600),
                    ),
                  ],
                ),
              ),
              IconButton(
                icon: const Icon(Icons.edit_note_outlined, size: 24),
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => AstrologerProfileEditScreen(astrologer: astro),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),

        // Grouped Profile Actions Card
        _surfaceCard(
          padding: EdgeInsets.zero,
          child: Column(
            children: [
              _profileMenuRow(
                icon: Icons.account_circle,
                iconColor: const Color(0xFF0F172A),
                title: AppStrings.t(context, 'complete_profile'),
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => AstrologerProfileEditScreen(astrologer: astro),
                  ),
                ),
              ),
              _profileMenuRow(
                icon: Icons.account_balance_wallet,
                iconColor: const Color(0xFF26A69A),
                title: AppStrings.t(context, 'wallet'),
                onTap: () => _switchTab(2),
              ),
              _profileMenuRow(
                icon: Icons.headset_mic_outlined,
                iconColor: const Color(0xFF4285F4),
                title: AppStrings.t(context, 'support_chat'),
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const SupportChatScreen()),
                ),
              ),
              _profileMenuRow(
                icon: Icons.live_tv,
                iconColor: const Color(0xFFEF4444),
                title: AppStrings.t(context, 'go_live_now'),
                onTap: () => _launchLiveBroadcast(context, astro),
              ),
              _profileMenuRow(
                icon: Icons.reviews_outlined,
                iconColor: const Color(0xFFF59E0B),
                title: AppStrings.t(context, 'my_reviews'),
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => MyReviewsScreen(astrologer: astro)),
                ),
              ),
              _profileMenuRow(
                icon: Icons.support_agent,
                iconColor: const Color(0xFF3B82F6),
                title: AppStrings.t(context, 'assistant_chat'),
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const AssistantChatScreen()),
                ),
              ),
              _profileMenuRow(
                icon: Icons.groups,
                iconColor: const Color(0xFF2563EB),
                title: AppStrings.t(context, 'my_community'),
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (_) => MyCommunityScreen(astrologer: astro)),
                ),
              ),
              _profileMenuRow(
                icon: Icons.campaign,
                iconColor: const Color(0xFFC084FC),
                title: AppStrings.t(context, 'introduction'),
                badge: 'New',
                onTap: () => _pickVideoIntroduction(context, appState, astro),
              ),
              _profileMenuRow(
                icon: Icons.settings,
                iconColor: const Color(0xFF3B82F6),
                title: AppStrings.t(context, 'settings'),
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (_) => PartnerSettingsScreen(astrologer: astro)),
                ),
              ),
              _profileToggleRow(
                icon: Icons.nightlight_outlined,
                iconColor: const Color(0xFF0F172A),
                title: AppStrings.t(context, 'dark_mode'),
                value: appState.isDarkMode,
                onChanged: (v) => appState.toggleDarkMode(v),
              ),
              _profileToggleRow(
                icon: Icons.person_add_alt_1_outlined,
                iconColor: const Color(0xFF0F172A),
                title: AppStrings.t(context, 'get_new_user_calls'),
                showInfo: true,
                value: astro.getNewUserCalls,
                onChanged: (v) => appState.togglePartnerPreferences(
                  astro.id,
                  getNewUserCalls: v,
                ),
              ),
              _profileToggleRow(
                icon: Icons.help_outline,
                iconColor: const Color(0xFF0F172A),
                title: AppStrings.t(context, 'user_questions'),
                value: astro.userQuestionsEnabled,
                isLast: true,
                onChanged: (v) => appState.togglePartnerPreferences(
                  astro.id,
                  userQuestionsEnabled: v,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        Center(
          child: Text(
            'version 8.1.0',
            style: TextStyle(fontSize: 13.5, color: Colors.grey.shade600),
          ),
        ),
        const SizedBox(height: 10),
        TextButton.icon(
          onPressed: appState.logout,
          icon: const Icon(Icons.logout, size: 18, color: Colors.red),
          label: const Text('Switch Role / Logout',
              style: TextStyle(color: Colors.red)),
        ),
      ],
    );
  }

  Widget _profileMenuRow({
    required IconData icon,
    required Color iconColor,
    required String title,
    String? badge,
    required VoidCallback onTap,
  }) {
    return Column(
      children: [
        ListTile(
          onTap: onTap,
          leading: Icon(icon, color: iconColor, size: 23),
          title: Row(
            children: [
              Flexible(
                child: Text(title,
                    style: const TextStyle(
                        fontSize: 15, fontWeight: FontWeight.w500)),
              ),
              if (badge != null) ...[
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
                  decoration: BoxDecoration(
                    color: const Color(0xFF2563EB),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    badge,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ],
          ),
          trailing: const Icon(Icons.chevron_right, color: Colors.grey),
        ),
        Divider(height: 1, indent: 16, endIndent: 16, color: Colors.grey.shade200),
      ],
    );
  }

  Widget _profileToggleRow({
    required IconData icon,
    required Color iconColor,
    required String title,
    required bool value,
    required ValueChanged<bool> onChanged,
    bool showInfo = false,
    bool isLast = false,
  }) {
    return Column(
      children: [
        ListTile(
          leading: Icon(icon, color: iconColor, size: 23),
          title: Row(
            children: [
              Flexible(
                child: Text(title,
                    style: const TextStyle(
                        fontSize: 15, fontWeight: FontWeight.w500)),
              ),
              if (showInfo) ...[
                const SizedBox(width: 6),
                Icon(Icons.info_outline, size: 16, color: Colors.grey.shade600),
              ],
            ],
          ),
          trailing: Switch(
            value: value,
            activeThumbColor: const Color(0xFF16A34A),
            onChanged: onChanged,
          ),
        ),
        if (!isLast)
          Divider(height: 1, indent: 16, endIndent: 16, color: Colors.grey.shade200),
      ],
    );
  }

  // ============================================================================
  // HELPER WIDGETS & DIALOGS
  // ============================================================================
  void _launchLiveBroadcast(BuildContext context, Astrologer astro) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => LiveRoomScreen(
          session: LiveSessionItem(
            id: 'live_host_${astro.id}',
            title: 'Live Q&A with ${astro.name}',
            host: astro,
            initialViewers: 42,
            topicTag: astro.specialties.isNotEmpty ? astro.specialties.first : 'Vedic',
            streamProvider: 'agora',
          ),
          onOpenWallet: () => _switchTab(2),
          isBroadcaster: true,
        ),
      ),
    );
  }

  Widget _surfaceCard({
    required Widget child,
    Color? borderColor,
    EdgeInsetsGeometry padding = const EdgeInsets.all(14),
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: borderColor ?? (isDark ? Colors.white12 : Colors.grey.shade200),
        ),
      ),
      child: child,
    );
  }

  Widget _channelToggleRow({
    required String label,
    required double rate,
    required bool value,
    required String stamp,
    required ValueChanged<bool> onChanged,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Row(
      children: [
        Expanded(
          flex: 4,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label,
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
              Text(
                '₹${rate.toStringAsFixed(1)}/min',
                style: TextStyle(fontSize: 12.5, color: Colors.grey.shade600),
              ),
            ],
          ),
        ),
        Switch(
          value: value,
          activeThumbColor: const Color(0xFF16A34A),
          onChanged: onChanged,
        ),
        const SizedBox(width: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          decoration: BoxDecoration(
            color: isDark ? Colors.white10 : const Color(0xFFF3F4F6),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text(stamp, style: const TextStyle(fontSize: 11)),
        ),
      ],
    );
  }

  Widget _gridTile({
    required String label,
    required IconData icon,
    required Color circleBg,
    required VoidCallback onTap,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 10),
        decoration: BoxDecoration(
          color: Theme.of(context).cardColor,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: isDark ? Colors.white12 : Colors.grey.shade200),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircleAvatar(
              radius: 23,
              backgroundColor: circleBg,
              child: Icon(icon, color: const Color(0xFF1E293B), size: 22),
            ),
            const SizedBox(height: 8),
            Text(
              label,
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w500,
                height: 1.15,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _pickVideoIntroduction(
    BuildContext context,
    AppState appState,
    Astrologer astro,
  ) async {
    try {
      final PlatformFile? file = await FilePicker.pickFile(type: FileType.video);
      if (file == null) return;
      appState.setVideoIntroduction(astro.id, file.name);
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Video introduction added: ${file.name}')),
      );
    } catch (_) {
      appState.setVideoIntroduction(astro.id, 'astro_intro_30sec.mp4');
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Demo Video Introduction attached to your profile!')),
      );
    }
  }

  void _openRestTimeEditor(
    BuildContext context,
    AppState appState,
    Astrologer astro,
  ) {
    final startCtrl = TextEditingController(text: astro.restStartTime);
    final endCtrl = TextEditingController(text: astro.restEndTime);
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Schedule My Rest Time'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'Calls and chats are paused automatically during your daily rest window.',
              style: TextStyle(fontSize: 12.5),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: startCtrl,
              decoration: const InputDecoration(
                labelText: 'Start Time (e.g. 12:15 AM)',
                border: OutlineInputBorder(),
                isDense: true,
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: endCtrl,
              decoration: const InputDecoration(
                labelText: 'End Time (e.g. 07:00 AM)',
                border: OutlineInputBorder(),
                isDense: true,
              ),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          FilledButton(
            onPressed: () {
              appState.updateRestTime(
                  astro.id, startCtrl.text.trim(), endCtrl.text.trim());
              Navigator.pop(ctx);
            },
            child: const Text('Save Rest Time'),
          ),
        ],
      ),
    );
  }

  void _openInvoiceSheet(BuildContext context, Astrologer astro) {
    final gross = astro.monthlyEarningAmount / (1 - astro.commissionPercent / 100);
    final platformCut = gross - astro.monthlyEarningAmount;
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '${astro.monthlyEarningLabel} — Partner Invoice',
              style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
            ),
            Text(
                'Partner: ${astro.realName} (Display: ${astro.name}, ID: ${astro.partnerCode})',
                style: TextStyle(fontSize: 12, color: Colors.grey.shade600)),
            const Divider(height: 22),
            _invRow('Gross Consultations Value', '₹${gross.toStringAsFixed(2)}'),
            _invRow('Platform Service Fee (${astro.commissionPercent.toStringAsFixed(0)}%)',
                '-₹${platformCut.toStringAsFixed(2)}'),
            const Divider(height: 18),
            _invRow('Net Payable to Partner',
                '₹${astro.monthlyEarningAmount.toStringAsFixed(2)}',
                bold: true),
            const SizedBox(height: 12),
            Text(
              'Status: ${astro.monthlyEarningAcknowledged ? "Acknowledged — Sent to Admin Payout Queue" : "Awaiting Partner Acknowledgment"}',
              style: const TextStyle(fontSize: 12.5, color: Colors.indigo),
            ),
            const SizedBox(height: 10),
          ],
        ),
      ),
    );
  }

  Widget _invRow(String k, String v, {bool bold = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(k,
              style: TextStyle(
                  fontSize: 13.5,
                  fontWeight: bold ? FontWeight.bold : FontWeight.normal)),
          Text(v,
              style: TextStyle(
                  fontSize: 13.5,
                  fontWeight: bold ? FontWeight.bold : FontWeight.w600)),
        ],
      ),
    );
  }

  void _openCeoFeedbackDialog(
    BuildContext context,
    AppState appState,
    Astrologer astro,
  ) {
    final ctrl = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Feedback to the CEO Office'),
        content: TextField(
          controller: ctrl,
          maxLines: 4,
          decoration: const InputDecoration(
            hintText: 'Share suggestions, payout feedback, or feature requests...',
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          FilledButton(
            onPressed: () {
              if (ctrl.text.trim().isEmpty) return;
              appState.submitCeoFeedback(astro, ctrl.text);
              Navigator.pop(ctx);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Feedback sent directly to Astro With You Admin / CEO Office!'),
                  backgroundColor: Colors.green,
                ),
              );
            },
            child: const Text('Send Feedback'),
          ),
        ],
      ),
    );
  }
}
