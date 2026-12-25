import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../config/app_config.dart';
import '../data/mock_data.dart';
import '../models/models.dart';
import '../state/app_state.dart';
import 'call_session_screen.dart';
import 'chat_screen.dart';

// --- 1. LOYAL USERS RE-ENGAGEMENT SCREEN ---
class LoyalUsersScreen extends StatelessWidget {
  const LoyalUsersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final appState = AppStateScope.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Bring Loyal Users Back')),
      body: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: appState.loyalUsers.length,
        itemBuilder: (_, idx) {
          final u = appState.loyalUsers[idx];
          return Card(
            margin: const EdgeInsets.only(bottom: 12),
            child: ListTile(
              leading: CircleAvatar(
                backgroundColor: const Color(0xFF0F172A),
                child: Text(u.initials,
                    style: const TextStyle(color: Color(0xFFF4C44E), fontSize: 13)),
              ),
              title: Text(u.name, style: const TextStyle(fontWeight: FontWeight.bold)),
              subtitle: Text(
                '${u.totalSessions} sessions • ${u.totalSpent} spent\nLast spoken: ${u.lastSpokenAgo}',
                style: const TextStyle(fontSize: 12),
              ),
              isThreeLine: true,
              trailing: u.invitedBack
                  ? const Chip(
                      label: Text('Sent', style: TextStyle(color: Colors.green, fontSize: 11)),
                    )
                  : FilledButton(
                      onPressed: () {
                        appState.inviteLoyalUserBack(u.id);
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text('Re-engagement message sent to ${u.name}!')),
                        );
                      },
                      style: FilledButton.styleFrom(
                        backgroundColor: const Color(0xFFE5B23E),
                        foregroundColor: const Color(0xFF0F172A),
                      ),
                      child: const Text('Invite'),
                    ),
            ),
          );
        },
      ),
    );
  }
}

// --- 2. WAITLIST QUEUE SCREEN ---
class WaitlistScreen extends StatelessWidget {
  final Astrologer astrologer;
  const WaitlistScreen({super.key, required this.astrologer});

  @override
  Widget build(BuildContext context) {
    final appState = AppStateScope.of(context);
    final list = appState.waitlist;
    return Scaffold(
      appBar: AppBar(title: Text('Live Waitlist (${list.length})')),
      body: list.isEmpty
          ? const Center(child: Text('No users currently waiting in queue.'))
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: list.length,
              itemBuilder: (_, idx) {
                final w = list[idx];
                final chanLabel = switch (w.channel) {
                  SessionChannel.chat => 'Chat',
                  SessionChannel.call => 'Audio Call',
                  SessionChannel.videoCall => 'Video Call',
                };
                return Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(w.customerName,
                                style: const TextStyle(
                                    fontWeight: FontWeight.bold, fontSize: 15)),
                            Chip(
                              label: Text(
                                w.isPo5 ? 'PO@5 • $chanLabel' : chanLabel,
                                style: const TextStyle(fontSize: 11),
                              ),
                              backgroundColor: const Color(0xFFFFF8E1),
                            ),
                          ],
                        ),
                        Text('Kundli: ${w.birthSummary}',
                            style: const TextStyle(fontSize: 12, color: Colors.indigo)),
                        const SizedBox(height: 4),
                        Text('Waiting ~${w.estimatedWaitMins} mins',
                            style: TextStyle(fontSize: 12, color: Colors.grey.shade600)),
                        const SizedBox(height: 10),
                        Row(
                          children: [
                            Expanded(
                              child: OutlinedButton(
                                onPressed: () => appState.removeWaitlistEntry(w.id),
                                child: const Text('Remove'),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: FilledButton(
                                onPressed: () {
                                  appState.removeWaitlistEntry(w.id);
                                  if (w.channel == SessionChannel.chat) {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (_) => ChatScreen(
                                          astrologer: astrologer,
                                          isFreeTrial: false,
                                        ),
                                      ),
                                    );
                                  } else {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (_) => CallSessionScreen(
                                          astrologer: astrologer,
                                          peerName: w.customerName,
                                          channel: w.channel,
                                          effectiveRatePerMin:
                                              w.isPo5 ? 5.0 : astrologer.callRatePerMin,
                                          isPo5: w.isPo5,
                                        ),
                                      ),
                                    );
                                  }
                                },
                                style: FilledButton.styleFrom(backgroundColor: Colors.green),
                                child: const Text('Connect Now'),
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
    );
  }
}

// --- 3. SUGGESTED REMEDIES SCREEN (Prescribe & Sync to User App!) ---
class SuggestedRemediesScreen extends StatelessWidget {
  final Astrologer astrologer;
  const SuggestedRemediesScreen({super.key, required this.astrologer});

  void _openAddRemedySheet(BuildContext context) {
    final custCtrl = TextEditingController(text: 'Demo User');
    final titleCtrl = TextEditingController();
    final detailsCtrl = TextEditingController();
    String category = 'Gemstone';

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheetState) => Padding(
          padding: EdgeInsets.fromLTRB(
            16,
            16,
            16,
            MediaQuery.of(ctx).viewInsets.bottom + 20,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text('Suggest Remedy to User',
                  style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
              const SizedBox(height: 12),
              TextField(
                controller: custCtrl,
                decoration: const InputDecoration(
                  labelText: 'Customer Name',
                  border: OutlineInputBorder(),
                  isDense: true,
                ),
              ),
              const SizedBox(height: 10),
              DropdownButtonFormField<String>(
                initialValue: category,
                decoration: const InputDecoration(
                  labelText: 'Category',
                  border: OutlineInputBorder(),
                  isDense: true,
                ),
                items: const ['Gemstone', 'Mantra', 'Online Pooja', 'Vastu']
                    .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                    .toList(),
                onChanged: (v) {
                  if (v != null) setSheetState(() => category = v);
                },
              ),
              const SizedBox(height: 10),
              TextField(
                controller: titleCtrl,
                decoration: const InputDecoration(
                  labelText: 'Remedy Name (e.g. Emerald / Navagraha Pooja)',
                  border: OutlineInputBorder(),
                  isDense: true,
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: detailsCtrl,
                maxLines: 2,
                decoration: const InputDecoration(
                  labelText: 'Instructions / Timing',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 14),
              FilledButton(
                onPressed: () {
                  if (titleCtrl.text.trim().isEmpty) return;
                  AppStateScope.of(context).addSuggestedRemedy(
                    SuggestedRemedy(
                      id: 'rem_${DateTime.now().millisecondsSinceEpoch}',
                      customerName: custCtrl.text.trim(),
                      astrologerName: astrologer.name,
                      remedyTitle: titleCtrl.text.trim(),
                      category: category,
                      details: detailsCtrl.text.trim().isEmpty
                          ? 'Follow ethical Vedic procedure as discussed.'
                          : detailsCtrl.text.trim(),
                      createdAt: DateTime.now(),
                    ),
                  );
                  Navigator.pop(ctx);
                },
                style: FilledButton.styleFrom(
                  backgroundColor: const Color(0xFF0F172A),
                  foregroundColor: const Color(0xFFF4C44E),
                ),
                child: const Text('Send Remedy to Customer'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final remedies = AppStateScope.of(context).remedies;
    return Scaffold(
      appBar: AppBar(title: const Text('Suggested Remedies')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openAddRemedySheet(context),
        backgroundColor: const Color(0xFFE5B23E),
        foregroundColor: const Color(0xFF0F172A),
        icon: const Icon(Icons.add),
        label: const Text('Suggest Remedy'),
      ),
      body: ListView.builder(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 80),
        itemCount: remedies.length,
        itemBuilder: (_, idx) {
          final r = remedies[idx];
          return Card(
            margin: const EdgeInsets.only(bottom: 12),
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Chip(
                        label: Text(r.category, style: const TextStyle(fontSize: 11)),
                        backgroundColor: const Color(0xFFFFF8E1),
                      ),
                      Text(
                        DateFormat('dd MMM').format(r.createdAt),
                        style: TextStyle(fontSize: 11, color: Colors.grey.shade600),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(r.remedyTitle,
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                  const SizedBox(height: 3),
                  Text('For: ${r.customerName}',
                      style: const TextStyle(fontSize: 12, color: Colors.indigo)),
                  const SizedBox(height: 6),
                  Text(r.details, style: const TextStyle(fontSize: 13)),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

// --- 4. ASTROMALL SCREEN ---
class AstromallPartnerScreen extends StatelessWidget {
  final Astrologer astrologer;
  const AstromallPartnerScreen({super.key, required this.astrologer});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Astromall & Pooja Catalog')),
      body: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: MockData.astromallProducts.length,
        itemBuilder: (_, idx) {
          final p = MockData.astromallProducts[idx];
          return Card(
            margin: const EdgeInsets.only(bottom: 12),
            child: ListTile(
              title: Text(p.name, style: const TextStyle(fontWeight: FontWeight.bold)),
              subtitle: Text('${p.category} • ${p.benefit}\n₹${p.priceInr.toStringAsFixed(0)}'),
              isThreeLine: true,
              trailing: FilledButton(
                onPressed: () {
                  AppStateScope.of(context).addSuggestedRemedy(
                    SuggestedRemedy(
                      id: 'rem_${DateTime.now().millisecondsSinceEpoch}',
                      customerName: 'Demo User',
                      astrologerName: astrologer.name,
                      remedyTitle: p.name,
                      category: p.category,
                      details: p.benefit,
                      priceInr: p.priceInr,
                      createdAt: DateTime.now(),
                    ),
                  );
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('${p.name} recommended to customer!')),
                  );
                },
                style: FilledButton.styleFrom(
                  backgroundColor: const Color(0xFF0F172A),
                  foregroundColor: const Color(0xFFF4C44E),
                ),
                child: const Text('Recommend'),
              ),
            ),
          );
        },
      ),
    );
  }
}

// --- 5. MY REVIEWS SCREEN ---
class MyReviewsScreen extends StatelessWidget {
  const MyReviewsScreen({super.key});

  void _openReplyDialog(BuildContext context, AstroReview review) {
    final ctrl = TextEditingController(text: review.partnerReply ?? '');
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Reply to ${review.customerName}'),
        content: TextField(
          controller: ctrl,
          maxLines: 3,
          decoration: const InputDecoration(
            hintText: 'Write a polite thank-you or guidance note...',
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          FilledButton(
            onPressed: () {
              if (ctrl.text.trim().isNotEmpty) {
                AppStateScope.of(context).replyToReview(review.id, ctrl.text);
              }
              Navigator.pop(ctx);
            },
            child: const Text('Post Reply'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final reviews = AppStateScope.of(context).reviews;
    return Scaffold(
      appBar: AppBar(title: const Text('My Reviews')),
      body: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: reviews.length,
        itemBuilder: (_, idx) {
          final r = reviews[idx];
          return Card(
            margin: const EdgeInsets.only(bottom: 12),
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(r.customerName,
                          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                      Row(
                        children: [
                          const Icon(Icons.star, color: Colors.amber, size: 16),
                          const SizedBox(width: 3),
                          Text('${r.rating} • ${r.channel}',
                              style: const TextStyle(fontWeight: FontWeight.w600)),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(r.comment, style: const TextStyle(fontSize: 13.5)),
                  if (r.partnerReply != null) ...[
                    const SizedBox(height: 8),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFFF8E1),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        'Your Reply: ${r.partnerReply}',
                        style: const TextStyle(fontSize: 12.5),
                      ),
                    ),
                  ],
                  const SizedBox(height: 6),
                  Align(
                    alignment: Alignment.centerRight,
                    child: TextButton(
                      onPressed: () => _openReplyDialog(context, r),
                      child: Text(r.partnerReply == null ? 'Reply' : 'Edit Reply'),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

// --- 6. MY COMMUNITY SCREEN ---
class MyCommunityScreen extends StatefulWidget {
  final Astrologer astrologer;
  const MyCommunityScreen({super.key, required this.astrologer});

  @override
  State<MyCommunityScreen> createState() => _MyCommunityScreenState();
}

class _MyCommunityScreenState extends State<MyCommunityScreen> {
  final _postCtrl = TextEditingController();

  @override
  void dispose() {
    _postCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final appState = AppStateScope.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('My Community')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _postCtrl,
                    decoration: const InputDecoration(
                      hintText: 'Share a daily transit insight with followers...',
                      border: OutlineInputBorder(),
                      isDense: true,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                FilledButton(
                  onPressed: () {
                    if (_postCtrl.text.trim().isEmpty) return;
                    appState.addCommunityPost(widget.astrologer.name, _postCtrl.text);
                    _postCtrl.clear();
                  },
                  child: const Text('Post'),
                ),
              ],
            ),
          ),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 14),
              itemCount: appState.communityPosts.length,
              itemBuilder: (_, idx) {
                final p = appState.communityPosts[idx];
                return Card(
                  margin: const EdgeInsets.only(bottom: 10),
                  child: ListTile(
                    title: Text(p.authorName,
                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                    subtitle: Text(
                      '${p.text}\n${DateFormat('dd MMM, hh:mm a').format(p.postedAt)} • ${p.likes} likes',
                    ),
                    isThreeLine: true,
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

// --- 7. ASSISTANT CHAT & SUPPORT SCREEN ---
class PartnerSupportScreen extends StatelessWidget {
  final String title;
  final bool isAssistantMode;

  const PartnerSupportScreen({
    super.key,
    required this.title,
    this.isAssistantMode = false,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            color: const Color(0xFF0F172A),
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    isAssistantMode
                        ? 'Assistant Auto-Reply Desk'
                        : 'Astro With You Partner Support',
                    style: const TextStyle(
                      color: Color(0xFFF4C44E),
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    isAssistantMode
                        ? 'Your assistant handles follow-up remedy queries while you are in another session or during Rest Time.'
                        : 'Direct partner helpdesk for payouts, technical issues, and KYC updates.',
                    style: const TextStyle(color: Colors.white70, fontSize: 13),
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'Phone / WhatsApp: ${AppConfig.supportPhone}\nEmail: ${AppConfig.supportEmail}',
                    style: TextStyle(color: Colors.white, fontSize: 13),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// --- 8. TRAINING VIDEOS SCREEN ---
class TrainingVideosScreen extends StatelessWidget {
  final TrainingModule? initialModule;
  const TrainingVideosScreen({super.key, this.initialModule});

  @override
  Widget build(BuildContext context) {
    final modules = initialModule != null
        ? [initialModule!]
        : MockData.trainingModules;
    return Scaffold(
      appBar: AppBar(title: Text(initialModule?.title ?? 'Training Videos')),
      body: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: modules.length,
        itemBuilder: (_, idx) {
          final m = modules[idx];
          return Card(
            margin: const EdgeInsets.only(bottom: 14),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(m.title,
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                  Text('${m.videoCount} videos • ${m.durationSummary}',
                      style: TextStyle(fontSize: 12, color: Colors.grey.shade600)),
                  const Divider(height: 18),
                  ...m.lessons.map(
                    (l) => ListTile(
                      dense: true,
                      contentPadding: EdgeInsets.zero,
                      leading: const Icon(Icons.play_circle_fill, color: Color(0xFF0F172A)),
                      title: Text(l, style: const TextStyle(fontSize: 13.5)),
                      onTap: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text('Playing training lesson: $l')),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
