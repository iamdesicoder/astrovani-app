import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/models.dart';
import '../state/app_state.dart';
import 'astrologer_pending_screen.dart';
import 'chat_screen.dart';
import 'live_room_screen.dart';

class AstrologerShell extends StatefulWidget {
  const AstrologerShell({super.key});

  @override
  State<AstrologerShell> createState() => _AstrologerShellState();
}

class _AstrologerShellState extends State<AstrologerShell> {
  int _tabIdx = 0;

  @override
  Widget build(BuildContext context) {
    final appState = AppStateScope.of(context);
    final astro = appState.currentAstrologerProfile;

    // Gatekeeper: if not yet approved by Admin, show KYC status screen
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

    final tabs = [
      _buildDeskTab(context, appState, astro),
      _buildEarningsTab(context, appState, astro),
      _buildProfileKycTab(context, appState, astro),
    ];

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Astrologer Partner', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            Text(
              '${astro.name} • KYC Verified',
              style: const TextStyle(fontSize: 11, color: Color(0xFFF4B400)),
            ),
          ],
        ),
        actions: [
          IconButton(
            onPressed: appState.logout,
            icon: const Icon(Icons.logout),
            tooltip: 'Switch Role / Logout',
          ),
        ],
      ),
      body: tabs[_tabIdx],
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tabIdx,
        onDestinationSelected: (i) => setState(() => _tabIdx = i),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.headset_mic_outlined),
            selectedIcon: Icon(Icons.headset_mic),
            label: 'Desk',
          ),
          NavigationDestination(
            icon: Icon(Icons.payments_outlined),
            selectedIcon: Icon(Icons.payments),
            label: 'Earnings',
          ),
          NavigationDestination(
            icon: Icon(Icons.verified_user_outlined),
            selectedIcon: Icon(Icons.verified_user),
            label: 'Profile & KYC',
          ),
        ],
      ),
    );
  }

  Widget _buildDeskTab(BuildContext context, AppState appState, Astrologer astro) {
    final requests = appState.incomingChats;
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        // Live Status Switcher Card
        Card(
          color: const Color(0xFF1A1A2E),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Your Availability Status',
                      style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                    ),
                    Text(
                      '₹${astro.ratePerMin.toStringAsFixed(0)}/min',
                      style: const TextStyle(
                        color: Color(0xFFF4B400),
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: AstrologerStatus.values.map((s) {
                    final active = astro.status == s;
                    final color = s == AstrologerStatus.online
                        ? Colors.green
                        : s == AstrologerStatus.busy
                            ? Colors.orange
                            : Colors.grey;
                    return Expanded(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 4),
                        child: FilledButton(
                          onPressed: () => appState.updateAstrologerStatus(astro.id, s),
                          style: FilledButton.styleFrom(
                            backgroundColor: active ? color : Colors.white12,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 10),
                          ),
                          child: Text(
                            s.name[0].toUpperCase() + s.name.substring(1),
                            style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.bold),
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: () {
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
                            onOpenWallet: () {},
                            isBroadcaster: true,
                          ),
                        ),
                      );
                    },
                    icon: const Icon(Icons.live_tv, color: Color(0xFFF4B400)),
                    label: const Text(
                      'Start One-to-Many Live Broadcast',
                      style: TextStyle(color: Colors.white),
                    ),
                    style: OutlinedButton.styleFrom(
                      side: const BorderSide(color: Color(0xFFF4B400)),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 18),

        Text(
          'Incoming Chat Queue (${requests.length})',
          style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 10),
        if (requests.isEmpty)
          Card(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Text(
                'No pending chat requests right now. Stay Online to receive user consultations.',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.grey.shade600),
              ),
            ),
          )
        else
          ...requests.map(
            (req) => Card(
              margin: const EdgeInsets.only(bottom: 12),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          req.customerName,
                          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                        ),
                        Chip(
                          label: Text(
                            req.isFreeTrial ? 'Free Trial' : '₹${astro.ratePerMin.toStringAsFixed(0)}/min',
                            style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold),
                          ),
                          backgroundColor: const Color(0xFFFFF8E1),
                        ),
                      ],
                    ),
                    Text(
                      'Kundli: ${req.birthSummary}',
                      style: TextStyle(fontSize: 12, color: Colors.indigo.shade700),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      '"${req.questionPreview}"',
                      style: TextStyle(fontSize: 13, color: Colors.grey.shade800),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton(
                            onPressed: () => appState.dismissIncomingChat(req.id),
                            child: const Text('Decline'),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: FilledButton(
                            onPressed: () {
                              appState.dismissIncomingChat(req.id);
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => ChatScreen(
                                    astrologer: astro,
                                    isFreeTrial: req.isFreeTrial,
                                  ),
                                ),
                              );
                            },
                            style: FilledButton.styleFrom(backgroundColor: Colors.green),
                            child: const Text('Accept Chat'),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildEarningsTab(BuildContext context, AppState appState, Astrologer astro) {
    final myPayouts = appState.payoutRequests
        .where((p) => p.astrologerEmail.toLowerCase() == astro.email.toLowerCase())
        .toList();

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFF1A1A2E), Color(0xFF2D2D5A)],
            ),
            borderRadius: BorderRadius.circular(18),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Withdrawable Net Earnings',
                  style: TextStyle(color: Colors.white70, fontSize: 13)),
              const SizedBox(height: 6),
              Text(
                '₹${astro.walletEarnings.toStringAsFixed(2)}',
                style: const TextStyle(
                  color: Color(0xFFF4B400),
                  fontSize: 32,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                'Your Rate: ₹${astro.ratePerMin.toStringAsFixed(0)}/min  •  Platform Cut: ${astro.commissionPercent.toStringAsFixed(0)}%  •  You Keep: ${(100 - astro.commissionPercent).toStringAsFixed(0)}%',
                style: const TextStyle(color: Colors.white70, fontSize: 11.5),
              ),
              const SizedBox(height: 14),
              FilledButton.icon(
                onPressed: astro.walletEarnings < 500
                    ? null
                    : () {
                        final amount = astro.walletEarnings >= 1000 ? 1000.0 : astro.walletEarnings;
                        appState.requestAstrologerPayout(
                          astrologer: astro,
                          amount: amount,
                          upiOrBank: '${astro.email.split('@').first}@okicici',
                        );
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              'Payout request of ₹${amount.toStringAsFixed(0)} sent to Admin!',
                            ),
                            backgroundColor: Colors.green,
                          ),
                        );
                      },
                icon: const Icon(Icons.account_balance),
                label: const Text('Request ₹1,000 Bank/UPI Payout'),
                style: FilledButton.styleFrom(
                  backgroundColor: const Color(0xFFF4B400),
                  foregroundColor: const Color(0xFF1A1A2E),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        const Text('Payout History',
            style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        if (myPayouts.isEmpty)
          const Card(
            child: Padding(
              padding: EdgeInsets.all(16),
              child: Text('No payout requests submitted yet.'),
            ),
          )
        else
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
    );
  }

  Widget _buildProfileKycTab(BuildContext context, AppState appState, Astrologer astro) {
    final kyc = appState.currentAstrologerKyc;
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Card(
          child: ListTile(
            leading: const CircleAvatar(
              backgroundColor: Colors.green,
              child: Icon(Icons.verified, color: Colors.white),
            ),
            title: const Text('KYC & Documents Verified',
                style: TextStyle(fontWeight: FontWeight.bold)),
            subtitle: Text('Approved Rate: ₹${astro.ratePerMin.toStringAsFixed(0)}/min'),
          ),
        ),
        const SizedBox(height: 12),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Partner Profile',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                const Divider(),
                Text('Name: ${astro.name}'),
                const SizedBox(height: 4),
                Text('Email: ${astro.email}'),
                const SizedBox(height: 4),
                Text('Specialties: ${astro.specialties.join(', ')}'),
                const SizedBox(height: 4),
                Text('Languages: ${astro.languages.join(', ')}'),
                const SizedBox(height: 4),
                Text('Experience: ${astro.experienceYears} years'),
                if (kyc != null) ...[
                  const Divider(height: 20),
                  Text('Aadhaar: ${kyc.maskedAadhaar}'),
                  Text('PAN: ${kyc.panNumber}'),
                  Text('IFSC: ${kyc.ifscCode}'),
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }
}
