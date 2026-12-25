import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import '../models/models.dart';
import '../state/app_state.dart';
import 'call_session_screen.dart';
import 'chat_screen.dart';

class AstrologersScreen extends StatefulWidget {
  final VoidCallback onOpenWallet;
  const AstrologersScreen({super.key, required this.onOpenWallet});

  @override
  State<AstrologersScreen> createState() => _AstrologersScreenState();
}

class _AstrologersScreenState extends State<AstrologersScreen> {
  String _selectedCategory = 'All';
  String _searchQuery = '';

  static const _categories = ['All', 'Vedic', 'Tarot', 'Numerology', 'Vastu', 'Career', 'Love'];

  void _startChannelSession(Astrologer astro, SessionChannel channel) {
    final appState = AppStateScope.of(context);
    if (astro.quickDndEnabled) {
      _showSnack('${astro.name} is currently in Quick DND / Busy mode.');
      return;
    }

    final channelEnabled = switch (channel) {
      SessionChannel.chat => astro.chatEnabled,
      SessionChannel.call => astro.callEnabled,
      SessionChannel.videoCall => astro.videoCallEnabled,
    };
    if (!channelEnabled) {
      _showSnack('${astro.name} has currently turned off this consultation mode.');
      return;
    }

    final useFreeTrial = channel == SessionChannel.chat && appState.freeChatAvailable;
    final usePo5 = !useFreeTrial && astro.po5OfferEnabled && channel != SessionChannel.videoCall;
    final baseRate = switch (channel) {
      SessionChannel.chat => astro.ratePerMin,
      SessionChannel.call => astro.callRatePerMin,
      SessionChannel.videoCall => astro.videoRatePerMin,
    };
    final activeOffer = appState.activePartnerOffer;
    final discountedRate = (astro.id == 'astro_1' && activeOffer != null)
        ? activeOffer.newUserRate
        : baseRate;
    final effectiveRate = useFreeTrial ? 0.0 : (usePo5 ? 5.0 : discountedRate);

    if (!useFreeTrial && appState.walletBalance < effectiveRate) {
      showDialog(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Text('Low Wallet Balance'),
          content: Text(
            'Minimum ₹${effectiveRate.toStringAsFixed(0)} required to connect with ${astro.name}.',
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
            FilledButton(
              onPressed: () {
                Navigator.pop(ctx);
                widget.onOpenWallet();
              },
              child: const Text('Recharge Now'),
            ),
          ],
        ),
      );
      return;
    }

    if (channel == SessionChannel.chat) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => ChatScreen(astrologer: astro, isFreeTrial: useFreeTrial),
        ),
      );
    } else {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => CallSessionScreen(
            astrologer: astro,
            peerName: astro.name,
            channel: channel,
            effectiveRatePerMin: effectiveRate,
            isPo5: usePo5,
          ),
        ),
      );
    }
  }

  void _showSnack(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  void _showSuggestedRemediesModal(BuildContext context, List<SuggestedRemedy> remedies) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => ListView(
        padding: const EdgeInsets.all(16),
        shrinkWrap: true,
        children: [
          const Text('Your Suggested Remedies',
              style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
          const SizedBox(height: 10),
          ...remedies.map(
            (r) => Card(
              margin: const EdgeInsets.only(bottom: 10),
              child: ListTile(
                leading: const CircleAvatar(
                  backgroundColor: Color(0xFFFFF8E1),
                  child: Icon(Icons.volunteer_activism, color: Color(0xFFB8860B)),
                ),
                title: Text(r.remedyTitle,
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                subtitle: Text('By ${r.astrologerName} • ${r.category}\n${r.details}',
                    style: const TextStyle(fontSize: 12)),
                isThreeLine: true,
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final appState = AppStateScope.of(context);
    final filtered = appState.activeMarketplaceAstrologers.where((a) {
      final matchesCat =
          _selectedCategory == 'All' || a.specialties.contains(_selectedCategory);
      final q = _searchQuery.toLowerCase();
      final matchesSearch = q.isEmpty ||
          a.name.toLowerCase().contains(q) ||
          a.specialties.any((s) => s.toLowerCase().contains(q)) ||
          a.languages.any((l) => l.toLowerCase().contains(q));
      return matchesCat && matchesSearch;
    }).toList();

    return Column(
      children: [
        if (appState.freeChatAvailable)
          Container(
            width: double.infinity,
            margin: const EdgeInsets.fromLTRB(16, 12, 16, 4),
            padding: const EdgeInsets.all(13),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF0F172A), Color(0xFF1E2952)],
              ),
              borderRadius: BorderRadius.circular(14),
            ),
            child: const Row(
              children: [
                Icon(Icons.card_giftcard, color: Color(0xFFF4C44E), size: 30),
                SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'First Chat FREE (3 Mins) + PO@5 Offers!',
                        style: TextStyle(
                          color: Color(0xFFF4C44E),
                          fontWeight: FontWeight.bold,
                          fontSize: 14.5,
                        ),
                      ),
                      SizedBox(height: 2),
                      Text(
                        'Chat, Call, or Video Call KYC-verified astrologers live.',
                        style: TextStyle(color: Colors.white70, fontSize: 11.5),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

        // Quick Remedies Banner synced from Astrologer Suggested Remedies
        if (appState.remedies.isNotEmpty)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 6, 16, 2),
            child: InkWell(
              onTap: () => _showSuggestedRemediesModal(context, appState.remedies),
              borderRadius: BorderRadius.circular(10),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFF8E1),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: const Color(0xFFE5B23E)),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.auto_awesome, size: 17, color: Color(0xFFB8860B)),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        '${appState.remedies.length} Remedies Suggested by Astrologers — Tap to view',
                        style: const TextStyle(
                            fontSize: 12, fontWeight: FontWeight.w600),
                      ),
                    ),
                    const Icon(Icons.chevron_right, size: 18),
                  ],
                ),
              ),
            ),
          ),

        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 6),
          child: TextField(
            onChanged: (v) => setState(() => _searchQuery = v),
            decoration: InputDecoration(
              hintText: 'Search astrologer, skill, or language...',
              prefixIcon: const Icon(Icons.search),
              filled: true,
              fillColor: Colors.grey.shade100,
              contentPadding: const EdgeInsets.symmetric(vertical: 0, horizontal: 16),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide.none,
              ),
            ),
          ),
        ),
        SizedBox(
          height: 42,
          child: ListView.separated(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            scrollDirection: Axis.horizontal,
            itemCount: _categories.length,
            separatorBuilder: (_, __) => const SizedBox(width: 8),
            itemBuilder: (_, idx) {
              final cat = _categories[idx];
              return ChoiceChip(
                label: Text(cat),
                selected: cat == _selectedCategory,
                selectedColor: const Color(0xFFE5B23E),
                onSelected: (_) => setState(() => _selectedCategory = cat),
              );
            },
          ),
        ),
        const SizedBox(height: 6),
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 20),
            itemCount: filtered.length,
            itemBuilder: (_, index) {
              final astro = filtered[index];
              final effStatus = astro.effectiveStatus;
              final isOnline = effStatus == AstrologerStatus.online;
              final statusColor = isOnline
                  ? Colors.green
                  : effStatus == AstrologerStatus.busy
                      ? Colors.orange
                      : Colors.grey;

              return Card(
                margin: const EdgeInsets.only(bottom: 12),
                elevation: 1.5,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                  side: astro.isBoosted
                      ? const BorderSide(color: Color(0xFFE5B23E), width: 1.2)
                      : BorderSide.none,
                ),
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Column(
                            children: [
                              Stack(
                                children: [
                                  CircleAvatar(
                                    radius: 28,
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
                                              fontWeight: FontWeight.bold,
                                              fontSize: 18,
                                            ),
                                          ),
                                  ),
                                  Positioned(
                                    right: 0,
                                    bottom: 0,
                                    child: Container(
                                      width: 14,
                                      height: 14,
                                      decoration: BoxDecoration(
                                        color: statusColor,
                                        shape: BoxShape.circle,
                                        border: Border.all(color: Colors.white, width: 2),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 6),
                              Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(Icons.star, size: 14, color: Colors.amber),
                                  const SizedBox(width: 2),
                                  Text('${astro.rating}',
                                      style: const TextStyle(
                                          fontWeight: FontWeight.bold, fontSize: 12)),
                                ],
                              ),
                              Text('${astro.totalOrders} orders',
                                  style: TextStyle(
                                      fontSize: 10, color: Colors.grey.shade600)),
                            ],
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Expanded(
                                      child: Text(
                                        astro.name,
                                        style: const TextStyle(
                                            fontWeight: FontWeight.bold, fontSize: 15),
                                      ),
                                    ),
                                    Icon(Icons.verified,
                                        size: 16, color: Colors.blue.shade600),
                                  ],
                                ),
                                const SizedBox(height: 4),
                                Wrap(
                                  spacing: 5,
                                  runSpacing: 4,
                                  children: [
                                    if (astro.isBoosted)
                                      _tinyBadge('Top Pick', const Color(0xFF0F172A),
                                          const Color(0xFFF4C44E)),
                                    if (astro.po5OfferEnabled)
                                      _tinyBadge('PO@5 ₹5/min', const Color(0xFFFEF08A),
                                          const Color(0xFF854D0E)),
                                    if (astro.id == 'astro_1' && appState.activePartnerOffer != null)
                                      _tinyBadge(appState.activePartnerOffer!.title, const Color(0xFFDCFCE7),
                                          const Color(0xFF15803D)),
                                    if (astro.videoIntroName != null)
                                      _tinyBadge('▶ Video Intro', const Color(0xFFFCE7F3),
                                          const Color(0xFF9D174D)),
                                    if (astro.quickDndEnabled)
                                      _tinyBadge('DND', Colors.red.shade100,
                                          Colors.red.shade800),
                                  ],
                                ),
                                const SizedBox(height: 4),
                                Text(astro.specialties.join(', '),
                                    style: TextStyle(
                                        fontSize: 12, color: Colors.grey.shade700)),
                                Text(
                                  '${astro.languages.join(', ')} • Exp: ${astro.experienceYears} yrs',
                                  style: TextStyle(
                                      fontSize: 12, color: Colors.grey.shade600),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      // Synced Chat / Call / Video Action Bar
                      Row(
                        children: [
                          Expanded(
                            child: _channelBtn(
                              icon: Icons.chat_bubble_outline,
                              label: appState.freeChatAvailable
                                  ? 'Free Chat'
                                  : astro.po5OfferEnabled
                                      ? 'Chat ₹5/m'
                                      : 'Chat ₹${astro.ratePerMin.toStringAsFixed(0)}',
                              enabled: isOnline && astro.chatEnabled,
                              onTap: () =>
                                  _startChannelSession(astro, SessionChannel.chat),
                            ),
                          ),
                          const SizedBox(width: 6),
                          Expanded(
                            child: _channelBtn(
                              icon: Icons.call_outlined,
                              label: astro.po5OfferEnabled
                                  ? 'Call ₹5/m'
                                  : 'Call ₹${astro.callRatePerMin.toStringAsFixed(0)}',
                              enabled: isOnline && astro.callEnabled,
                              onTap: () =>
                                  _startChannelSession(astro, SessionChannel.call),
                            ),
                          ),
                          const SizedBox(width: 6),
                          Expanded(
                            child: _channelBtn(
                              icon: Icons.videocam_outlined,
                              label: 'Video ₹${astro.videoRatePerMin.toStringAsFixed(0)}',
                              enabled: isOnline && astro.videoCallEnabled,
                              onTap: () =>
                                  _startChannelSession(astro, SessionChannel.videoCall),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _tinyBadge(String text, Color bg, Color fg) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(8)),
      child: Text(text,
          style: TextStyle(color: fg, fontSize: 10, fontWeight: FontWeight.bold)),
    );
  }

  Widget _channelBtn({
    required IconData icon,
    required String label,
    required bool enabled,
    required VoidCallback onTap,
  }) {
    return OutlinedButton.icon(
      onPressed: enabled ? onTap : null,
      icon: Icon(icon, size: 14),
      label: Text(label,
          style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600),
          overflow: TextOverflow.ellipsis),
      style: OutlinedButton.styleFrom(
        foregroundColor: enabled ? Colors.green.shade700 : Colors.grey,
        side: BorderSide(color: enabled ? Colors.green : Colors.grey.shade300),
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      ),
    );
  }
}
