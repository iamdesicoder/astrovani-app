import 'package:flutter/material.dart';
import '../data/mock_data.dart';
import '../models/models.dart';
import '../state/app_state.dart';
import 'call_session_screen.dart';
import 'chat_screen.dart';

const Color _kPartnerRose = Color(0xFFF39C9B);

// --- 1. LOYAL USERS RE-ENGAGEMENT SCREEN ---
class LoyalUsersScreen extends StatelessWidget {
  const LoyalUsersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final appState = AppStateScope.of(context);
    return Scaffold(
      appBar: AppBar(
        backgroundColor: _kPartnerRose,
        foregroundColor: Colors.white,
        title: const Text('Bring Loyal Users Back'),
      ),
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
                      label: Text('Sent',
                          style: TextStyle(color: Colors.green, fontSize: 11)),
                    )
                  : FilledButton(
                      onPressed: () {
                        appState.inviteLoyalUserBack(u.id);
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                              content: Text('Re-engagement message sent to ${u.name}!')),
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

// --- 2. WAITLIST SCREEN (Matches Screenshot: Refresh Pill + Clean Empty State) ---
class WaitlistScreen extends StatelessWidget {
  final Astrologer astrologer;
  const WaitlistScreen({super.key, required this.astrologer});

  @override
  Widget build(BuildContext context) {
    final appState = AppStateScope.of(context);
    final list = appState.waitlist;

    return Scaffold(
      backgroundColor: const Color(0xFFF6F6F8),
      appBar: AppBar(
        backgroundColor: _kPartnerRose,
        foregroundColor: Colors.white,
        elevation: 0,
        title: const Text('Waitlist'),
        actions: [
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 9, horizontal: 12),
            child: ElevatedButton(
              onPressed: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    duration: Duration(seconds: 1),
                    content: Text('Waitlist refreshed.'),
                  ),
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.white,
                foregroundColor: const Color(0xFF1E293B),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              ),
              child: const Text('Refresh', style: TextStyle(fontWeight: FontWeight.w600)),
            ),
          ),
        ],
      ),
      body: list.isEmpty
          ? const Center(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: Text(
                  'There are currently no users available in your waitlist',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 15, color: Color(0xFF475569)),
                ),
              ),
            )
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

// --- 3. TRAINING VIDEOS SCREEN ---
class TrainingVideosScreen extends StatelessWidget {
  final TrainingModule? initialModule;
  const TrainingVideosScreen({super.key, this.initialModule});

  @override
  Widget build(BuildContext context) {
    final modules =
        initialModule != null ? [initialModule!] : MockData.trainingModules;
    return Scaffold(
      appBar: AppBar(
        backgroundColor: _kPartnerRose,
        foregroundColor: Colors.white,
        title: Text(initialModule?.title ?? 'Training Videos'),
      ),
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
