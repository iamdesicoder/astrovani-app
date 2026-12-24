import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import '../models/models.dart';
import '../state/app_state.dart';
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

  void _startConsultation(Astrologer astro) {
    final appState = AppStateScope.of(context);
    if (astro.status != AstrologerStatus.online) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            astro.status == AstrologerStatus.busy
                ? '${astro.name} is currently in another session.'
                : '${astro.name} is currently Offline.',
          ),
        ),
      );
      return;
    }

    final useFreeTrial = appState.freeChatAvailable;
    if (!useFreeTrial && appState.walletBalance < astro.ratePerMin) {
      showDialog(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Text('Low Wallet Balance'),
          content: Text(
            'Minimum ₹${astro.ratePerMin.toStringAsFixed(0)} required to start a chat with ${astro.name}.',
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

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ChatScreen(astrologer: astro, isFreeTrial: useFreeTrial),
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
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF1A1A2E), Color(0xFF2D2D5A)],
              ),
              borderRadius: BorderRadius.circular(14),
            ),
            child: const Row(
              children: [
                Icon(Icons.card_giftcard, color: Color(0xFFF4B400), size: 32),
                SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'First Chat FREE (3 Mins)!',
                        style: TextStyle(
                          color: Color(0xFFF4B400),
                          fontWeight: FontWeight.bold,
                          fontSize: 15,
                        ),
                      ),
                      SizedBox(height: 2),
                      Text(
                        'Tap any Online KYC-verified astrologer below to begin.',
                        style: TextStyle(color: Colors.white70, fontSize: 12),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 6),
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
          height: 44,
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
                selectedColor: const Color(0xFFF4B400),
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
              final isOnline = astro.status == AstrologerStatus.online;
              final statusColor = isOnline
                  ? Colors.green
                  : astro.status == AstrologerStatus.busy
                      ? Colors.orange
                      : Colors.grey;
              final statusLabel = isOnline
                  ? 'Online'
                  : astro.status == AstrologerStatus.busy
                      ? 'Busy'
                      : 'Offline';

              return Card(
                margin: const EdgeInsets.only(bottom: 12),
                elevation: 1.5,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Row(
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
                              style: TextStyle(fontSize: 10, color: Colors.grey.shade600)),
                        ],
                      ),
                      const SizedBox(width: 14),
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
                            const SizedBox(height: 3),
                            Text(astro.specialties.join(', '),
                                style:
                                    TextStyle(fontSize: 12, color: Colors.grey.shade700)),
                            Text(
                              '${astro.languages.join(', ')} • Exp: ${astro.experienceYears} yrs',
                              style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
                            ),
                            const SizedBox(height: 8),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                appState.freeChatAvailable
                                    ? Row(
                                        children: [
                                          Text(
                                            '₹${astro.ratePerMin.toStringAsFixed(0)}/min',
                                            style: const TextStyle(
                                              decoration: TextDecoration.lineThrough,
                                              color: Colors.grey,
                                              fontSize: 12,
                                            ),
                                          ),
                                          const SizedBox(width: 6),
                                          const Text(
                                            'FREE',
                                            style: TextStyle(
                                              color: Colors.green,
                                              fontWeight: FontWeight.bold,
                                              fontSize: 14,
                                            ),
                                          ),
                                        ],
                                      )
                                    : Text(
                                        '₹${astro.ratePerMin.toStringAsFixed(0)} / min',
                                        style: const TextStyle(
                                            fontWeight: FontWeight.bold, fontSize: 14),
                                      ),
                                OutlinedButton(
                                  onPressed: () => _startConsultation(astro),
                                  style: OutlinedButton.styleFrom(
                                    foregroundColor:
                                        isOnline ? Colors.green.shade700 : Colors.grey,
                                    side: BorderSide(color: statusColor),
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 18, vertical: 6),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(20),
                                    ),
                                  ),
                                  child: Text(isOnline ? 'Chat' : statusLabel),
                                ),
                              ],
                            ),
                          ],
                        ),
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
}
