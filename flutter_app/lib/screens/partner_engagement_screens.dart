import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/models.dart';
import '../state/app_state.dart';
import 'partner_history_screens.dart';

const Color _kPartnerRose = Color(0xFF0F172A);

// ==============================================================================
// 1. ASSISTANT CHAT (Active Users | Connect Again) + THREAD DETAIL
// ==============================================================================
class AssistantChatScreen extends StatefulWidget {
  const AssistantChatScreen({super.key});

  @override
  State<AssistantChatScreen> createState() => _AssistantChatScreenState();
}

class _AssistantChatScreenState extends State<AssistantChatScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabCtrl;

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
    final activeThreads =
        appState.assistantThreads.where((t) => t.isActiveUser).toList();
    final connectAgain =
        appState.assistantThreads.where((t) => !t.isActiveUser).toList();

    return Scaffold(
      backgroundColor: const Color(0xFFF6F6F8),
      appBar: AppBar(
        backgroundColor: _kPartnerRose,
        foregroundColor: Colors.white,
        elevation: 0,
        title: const Text('Assistant Chat'),
        actions: [
          IconButton(
            icon: const Icon(Icons.push_pin, color: Color(0xFFFDE047)),
            tooltip: 'Pinned Assistant Rules',
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Pinned: Share mantras, remedy steps & discounted session links.'),
                ),
              );
            },
          ),
        ],
      ),
      body: Column(
        children: [
          Container(
            color: Colors.white,
            child: TabBar(
              controller: _tabCtrl,
              labelColor: const Color(0xFF0F172A),
              unselectedLabelColor: Colors.grey.shade600,
              indicatorColor: _kPartnerRose,
              indicatorWeight: 2.5,
              tabs: [
                Tab(
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Text('Active Users'),
                      const SizedBox(width: 6),
                      _countPill('${activeThreads.length}'),
                    ],
                  ),
                ),
                Tab(
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Text('Connect Again'),
                      const SizedBox(width: 6),
                      _countPill('${connectAgain.length}'),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: TabBarView(
              controller: _tabCtrl,
              children: [
                _threadList(context, appState, activeThreads),
                _threadList(context, appState, connectAgain),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _countPill(String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: const BoxDecoration(
        color: _kPartnerRose,
        shape: BoxShape.circle,
      ),
      child: Text(
        text,
        style: const TextStyle(
            color: Colors.white, fontSize: 10.5, fontWeight: FontWeight.bold),
      ),
    );
  }

  Widget _threadList(
    BuildContext context,
    AppState appState,
    List<AssistantThread> list,
  ) {
    if (list.isEmpty) {
      return const Center(child: Text('No assistant chats available.'));
    }
    return ListView.builder(
      padding: const EdgeInsets.all(12),
      itemCount: list.length,
      itemBuilder: (_, idx) {
        final t = list[idx];
        return Card(
          margin: const EdgeInsets.only(bottom: 10),
          color: Colors.white,
          clipBehavior: Clip.antiAlias,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          child: InkWell(
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => AssistantThreadDetailScreen(threadId: t.id),
                ),
              );
            },
            child: Stack(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 14, 14, 14),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '${t.customerName} (${t.userCode})',
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 15.5,
                                color: Color(0xFF1E293B),
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              t.lastMessage,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                  fontSize: 13.5, color: Colors.grey.shade700),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              t.timestampLabel,
                              style: TextStyle(
                                  fontSize: 11.5, color: Colors.grey.shade500),
                            ),
                          ],
                        ),
                      ),
                      InkWell(
                        onTap: () => appState.toggleAssistantFavorite(t.id),
                        child: Icon(
                          t.isFavorite ? Icons.favorite : Icons.favorite_border,
                          color: t.isFavorite ? const Color(0xFFE11D48) : Colors.grey,
                          size: 22,
                        ),
                      ),
                    ],
                  ),
                ),
                if (t.isLoyal) const LoyalCornerRibbon(),
              ],
            ),
          ),
        );
      },
    );
  }
}

class AssistantThreadDetailScreen extends StatefulWidget {
  final String threadId;
  const AssistantThreadDetailScreen({super.key, required this.threadId});

  @override
  State<AssistantThreadDetailScreen> createState() =>
      _AssistantThreadDetailScreenState();
}

class _AssistantThreadDetailScreenState extends State<AssistantThreadDetailScreen> {
  final _msgCtrl = TextEditingController();

  @override
  void dispose() {
    _msgCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final appState = AppStateScope.of(context);
    final thread = appState.assistantThreads.firstWhere(
      (t) => t.id == widget.threadId,
      orElse: () => appState.assistantThreads.first,
    );

    return Scaffold(
      appBar: AppBar(
        backgroundColor: _kPartnerRose,
        foregroundColor: Colors.white,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(thread.customerName, style: const TextStyle(fontSize: 16)),
            Text(thread.userCode,
                style: const TextStyle(fontSize: 11, color: Colors.white70)),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              appState.sendAssistantMessage(
                thread.id,
                'Shared a discounted session (50% Happy Hours)',
              );
            },
            child: const Text('Send Offer', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(14),
              itemCount: thread.messages.length,
              itemBuilder: (_, idx) {
                final m = thread.messages[idx];
                final isMine = m.startsWith('Assistant:');
                return Align(
                  alignment: isMine ? Alignment.centerRight : Alignment.centerLeft,
                  child: Container(
                    margin: const EdgeInsets.symmetric(vertical: 4),
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
                    decoration: BoxDecoration(
                      color: isMine ? const Color(0xFF0F172A) : Colors.grey.shade200,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      m,
                      style: TextStyle(
                        color: isMine ? Colors.white : const Color(0xFF1E293B),
                        fontSize: 13.5,
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(10),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _msgCtrl,
                      decoration: InputDecoration(
                        hintText: 'Reply via Assistant Chat...',
                        filled: true,
                        fillColor: Colors.grey.shade100,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(24),
                          borderSide: BorderSide.none,
                        ),
                        contentPadding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 10),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  CircleAvatar(
                    backgroundColor: _kPartnerRose,
                    child: IconButton(
                      icon: const Icon(Icons.send, color: Colors.white, size: 19),
                      onPressed: () {
                        if (_msgCtrl.text.trim().isEmpty) return;
                        final res = appState.sendAssistantMessage(thread.id, _msgCtrl.text.trim());
                        _msgCtrl.clear();
                        if (res.wasMasked) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              backgroundColor: Colors.red.shade700,
                              content: Text(res.warningReason ?? 'Contact info masked.'),
                            ),
                          );
                        }
                      },
                    ),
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

// ==============================================================================
// 2. SUGGESTED REMEDIES SCREEN (Matches Bracelets / E-Pooja Screenshot Layout)
// ==============================================================================
class SuggestedRemediesScreen extends StatelessWidget {
  final Astrologer astrologer;
  final String? prefillCustomer;
  final String? prefillUserCode;

  const SuggestedRemediesScreen({
    super.key,
    required this.astrologer,
    this.prefillCustomer,
    this.prefillUserCode,
  });

  void _openAddRemedySheet(
    BuildContext context, {
    String? customerName,
    String? userCode,
  }) {
    final custCtrl = TextEditingController(text: customerName ?? prefillCustomer ?? 'Abhay');
    final codeCtrl = TextEditingController(text: userCode ?? prefillUserCode ?? 'AWY-GN2X47M');
    final titleCtrl = TextEditingController();
    final priceCtrl = TextEditingController(text: '699');
    final detailsCtrl = TextEditingController();
    String category = 'Bracelets';

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheetState) => Padding(
          padding: EdgeInsets.fromLTRB(
              16, 16, 16, MediaQuery.of(ctx).viewInsets.bottom + 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text('Suggest Next Remedy',
                  style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: custCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Customer Name',
                        border: OutlineInputBorder(),
                        isDense: true,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: TextField(
                      controller: codeCtrl,
                      decoration: const InputDecoration(
                        labelText: 'User ID',
                        border: OutlineInputBorder(),
                        isDense: true,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: DropdownButtonFormField<String>(
                      initialValue: category,
                      decoration: const InputDecoration(
                        labelText: 'Category',
                        border: OutlineInputBorder(),
                        isDense: true,
                      ),
                      items: const ['Bracelets', 'E-Pooja', 'Gemstone', 'Mantra', 'Vastu']
                          .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                          .toList(),
                      onChanged: (v) {
                        if (v != null) setSheetState(() => category = v);
                      },
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: TextField(
                      controller: priceCtrl,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'Price (Rs)',
                        border: OutlineInputBorder(),
                        isDense: true,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              TextField(
                controller: titleCtrl,
                decoration: const InputDecoration(
                  labelText: 'Product / Remedy Name *',
                  border: OutlineInputBorder(),
                  isDense: true,
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: detailsCtrl,
                maxLines: 2,
                decoration: const InputDecoration(
                  labelText: 'Instructions / Pooja Schedule',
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
                      userCode: codeCtrl.text.trim(),
                      astrologerName: astrologer.name,
                      remedyTitle: titleCtrl.text.trim(),
                      category: category,
                      details: detailsCtrl.text.trim().isEmpty
                          ? 'Recommended based on birth chart analysis.'
                          : detailsCtrl.text.trim(),
                      priceInr: double.tryParse(priceCtrl.text.trim()) ?? 699,
                      isPaidRemedy: true,
                      isBooked: false,
                      performBy: category == 'E-Pooja' ? astrologer.name : null,
                      poojaScheduled:
                          category == 'E-Pooja' ? 'Upcoming Auspicious Muhurat' : null,
                      createdAt: DateTime.now(),
                    ),
                  );
                  Navigator.pop(ctx);
                },
                style: FilledButton.styleFrom(backgroundColor: _kPartnerRose),
                child: const Text('Suggest Remedy'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final appState = AppStateScope.of(context);
    final remedies = appState.remedies;

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: _kPartnerRose,
        foregroundColor: Colors.white,
        elevation: 0,
        title: const Text('Suggested Remedies'),
      ),
      body: ListView.separated(
        padding: const EdgeInsets.all(14),
        itemCount: remedies.length,
        separatorBuilder: (_, __) => const Divider(height: 28),
        itemBuilder: (_, idx) {
          final r = remedies[idx];
          final thumbIcon = switch (r.category) {
            'Bracelets' => Icons.auto_awesome,
            'E-Pooja' => Icons.local_fire_department,
            'Gemstone' => Icons.diamond_outlined,
            _ => Icons.volunteer_activism,
          };

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        RichText(
                          text: TextSpan(
                            style: const TextStyle(
                                color: Color(0xFF1E293B), fontSize: 14),
                            children: [
                              const TextSpan(
                                  text: 'Category name: ',
                                  style: TextStyle(fontWeight: FontWeight.bold)),
                              TextSpan(
                                text: r.category,
                                style: const TextStyle(
                                    color: Color(0xFF4D8B31),
                                    fontWeight: FontWeight.w600),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 5),
                        RichText(
                          text: TextSpan(
                            style: const TextStyle(
                                color: Color(0xFF1E293B), fontSize: 14),
                            children: [
                              const TextSpan(
                                  text: 'Product Name: ',
                                  style: TextStyle(fontWeight: FontWeight.bold)),
                              TextSpan(
                                text: r.remedyTitle,
                                style: const TextStyle(
                                    color: Color(0xFF4D8B31),
                                    fontWeight: FontWeight.w600),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 5),
                        Text(
                          'Name: ${r.customerName} (ID - ${r.userCode})',
                          style: const TextStyle(
                              fontWeight: FontWeight.w600, fontSize: 13.5),
                        ),
                        if (r.performBy != null) ...[
                          const SizedBox(height: 4),
                          Text('Perform by : ${r.performBy}',
                              style: const TextStyle(fontSize: 13)),
                        ],
                        if (r.poojaScheduled != null) ...[
                          const SizedBox(height: 4),
                          Text('Pooja Scheduled: ${r.poojaScheduled}',
                              style: const TextStyle(fontSize: 13)),
                        ] else ...[
                          const SizedBox(height: 4),
                          Text(
                            DateFormat('dd MMM yy, hh:mm a').format(r.createdAt),
                            style: const TextStyle(fontSize: 13),
                          ),
                        ],
                        if (r.priceInr != null) ...[
                          const SizedBox(height: 4),
                          Text('Rs ${r.priceInr!.toStringAsFixed(0)}',
                              style: const TextStyle(
                                  fontWeight: FontWeight.bold, fontSize: 14)),
                        ],
                        const SizedBox(height: 4),
                        RichText(
                          text: TextSpan(
                            style: const TextStyle(
                                color: Color(0xFF1E293B), fontSize: 13.5),
                            children: [
                              const TextSpan(text: 'Type: '),
                              TextSpan(
                                text: r.isPaidRemedy ? 'Paid Remedy' : 'Free Remedy',
                                style: TextStyle(
                                  color: r.isBooked
                                      ? const Color(0xFF7E8C2E)
                                      : const Color(0xFFB91C1C),
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 4),
                        RichText(
                          text: TextSpan(
                            style: const TextStyle(
                                color: Color(0xFF1E293B), fontSize: 13.5),
                            children: [
                              const TextSpan(text: 'Status: '),
                              TextSpan(
                                text: r.isBooked ? 'Booked' : 'Not booked',
                                style: TextStyle(
                                  color: r.isBooked
                                      ? const Color(0xFF4D8B31)
                                      : const Color(0xFFB91C1C),
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 10),
                  // Product Thumbnail Card
                  Container(
                    width: 84,
                    height: 84,
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFF2D1E17), Color(0xFF6B4C35)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(thumbIcon, color: const Color(0xFFF4C44E), size: 30),
                        const SizedBox(height: 4),
                        Text(
                          r.category,
                          style: const TextStyle(
                              color: Colors.white,
                              fontSize: 10,
                              fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: FilledButton(
                      onPressed: () => _openAddRemedySheet(
                        context,
                        customerName: r.customerName,
                        userCode: r.userCode,
                      ),
                      style: FilledButton.styleFrom(
                        backgroundColor: _kPartnerRose,
                        foregroundColor: const Color(0xFFF4C44E),
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10)),
                      ),
                      child: const Text('Suggest Next Remedy',
                          style: TextStyle(fontWeight: FontWeight.w600)),
                    ),
                  ),
                  const SizedBox(width: 8),
                  _squareIconBtn(
                    icon: r.isStarred ? Icons.star : Icons.star_border,
                    color: const Color(0xFFEAB308),
                    bg: const Color(0xFFECFDF5),
                    onTap: () => appState.toggleRemedyStar(r.id),
                  ),
                  if (!r.isBooked) ...[
                    const SizedBox(width: 8),
                    _squareIconBtn(
                      icon: Icons.delete_outline,
                      color: const Color(0xFFDC2626),
                      bg: const Color(0xFFFEF2F2),
                      onTap: () => appState.deleteRemedy(r.id),
                    ),
                  ],
                  const SizedBox(width: 8),
                  _squareIconBtn(
                    icon: Icons.assignment_outlined,
                    color: _kPartnerRose,
                    bg: const Color(0xFFFFF8E1),
                    onTap: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text(r.details)),
                      );
                    },
                  ),
                ],
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _squareIconBtn({
    required IconData icon,
    required Color color,
    required Color bg,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Container(
        width: 42,
        height: 42,
        decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(10)),
        child: Icon(icon, color: color, size: 22),
      ),
    );
  }
}

// ==============================================================================
// 3. MY COMMUNITY SCREEN (Followers | Favourites | Always Online)
// ==============================================================================
class MyCommunityScreen extends StatefulWidget {
  final Astrologer astrologer;
  const MyCommunityScreen({super.key, required this.astrologer});

  @override
  State<MyCommunityScreen> createState() => _MyCommunityScreenState();
}

class _MyCommunityScreenState extends State<MyCommunityScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabCtrl;

  @override
  void initState() {
    super.initState();
    _tabCtrl = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final appState = AppStateScope.of(context);
    final all = appState.followers;
    final favs = all.where((f) => f.isFavourite).toList();
    final alwaysOnline = all.where((f) => f.isAlwaysOnline).toList();

    return Scaffold(
      backgroundColor: const Color(0xFFF6F6F8),
      appBar: AppBar(
        backgroundColor: _kPartnerRose,
        foregroundColor: Colors.white,
        elevation: 0,
        title: const Text('My Community'),
      ),
      body: Column(
        children: [
          Container(
            color: Colors.white,
            child: TabBar(
              controller: _tabCtrl,
              labelColor: const Color(0xFF0F172A),
              unselectedLabelColor: Colors.grey.shade600,
              indicatorColor: _kPartnerRose,
              indicatorWeight: 2.5,
              labelStyle: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
              tabs: [
                Tab(
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Text('Followers'),
                      const SizedBox(width: 4),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: _kPartnerRose,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          '${1336 + all.length}',
                          style: const TextStyle(
                              color: Colors.white,
                              fontSize: 10,
                              fontWeight: FontWeight.bold),
                        ),
                      ),
                    ],
                  ),
                ),
                const Tab(text: 'Favourites'),
                const Tab(text: 'Always Online'),
              ],
            ),
          ),
          Expanded(
            child: TabBarView(
              controller: _tabCtrl,
              children: [
                _followerList(appState, all),
                _followerList(appState, favs),
                _followerList(appState, alwaysOnline),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _followerList(AppState appState, List<CommunityFollower> items) {
    if (items.isEmpty) {
      return const Center(child: Text('No followers in this list yet.'));
    }
    return ListView.builder(
      padding: const EdgeInsets.all(12),
      itemCount: items.length,
      itemBuilder: (_, idx) {
        final f = items[idx];
        return Card(
          margin: const EdgeInsets.only(bottom: 10),
          color: Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          child: ListTile(
            leading: CircleAvatar(
              radius: 21,
              backgroundColor: Color(f.avatarColor),
              child: Text(
                f.name.substring(0, 1).toUpperCase(),
                style: const TextStyle(
                    color: Colors.white, fontWeight: FontWeight.bold),
              ),
            ),
            title: Text(
              '${f.name} (${f.userCode})',
              style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14.5),
            ),
            subtitle: Text(f.followedDate,
                style: TextStyle(fontSize: 12, color: Colors.grey.shade600)),
            trailing: IconButton(
              icon: Icon(
                f.isFavourite ? Icons.favorite : Icons.favorite_border,
                color: f.isFavourite ? const Color(0xFFE11D48) : Colors.grey,
              ),
              onPressed: () => appState.toggleFollowerFavourite(f.id),
            ),
          ),
        );
      },
    );
  }
}

// ==============================================================================
// 4. OFFERS SCREEN (ALL OFFERS | HISTORY — 75%, 20%, 50% Happy Hours)
// ==============================================================================
class PartnerOffersScreen extends StatefulWidget {
  const PartnerOffersScreen({super.key});

  @override
  State<PartnerOffersScreen> createState() => _PartnerOffersScreenState();
}

class _PartnerOffersScreenState extends State<PartnerOffersScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabCtrl;
  String _historyFilter = 'All';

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
    final historyFiltered = appState.offerHistory.where((h) {
      if (_historyFilter == 'All') return true;
      return h.offerTitle.toLowerCase() == _historyFilter.toLowerCase();
    }).toList();

    return Scaffold(
      backgroundColor: const Color(0xFFF6F6F8),
      appBar: AppBar(
        backgroundColor: _kPartnerRose,
        foregroundColor: Colors.white,
        elevation: 0,
        title: const Text('Offers'),
      ),
      body: Column(
        children: [
          Container(
            width: double.infinity,
            color: Colors.white,
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 6),
            child: Text(
              'Loyal - Customers who have spoken with you for more than 15 minutes (including both call and chat)',
              style: TextStyle(fontSize: 12.5, color: Colors.grey.shade700, height: 1.35),
            ),
          ),
          Container(
            color: Colors.white,
            child: TabBar(
              controller: _tabCtrl,
              labelColor: const Color(0xFF0F172A),
              unselectedLabelColor: Colors.grey.shade600,
              indicatorColor: _kPartnerRose,
              indicatorWeight: 2.5,
              labelStyle: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13.5),
              tabs: const [
                Tab(text: 'ALL OFFERS'),
                Tab(text: 'HISTORY'),
              ],
            ),
          ),
          Expanded(
            child: TabBarView(
              controller: _tabCtrl,
              children: [
                // TAB 1: ALL OFFERS
                ListView(
                  padding: const EdgeInsets.all(14),
                  children: [
                    ...appState.partnerOffers.map((o) => _offerCard(appState, o)),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        Icon(Icons.info_outline, size: 17, color: Colors.grey.shade600),
                        const SizedBox(width: 6),
                        Text(
                          'Offer cannot be revoked before 60 mins',
                          style: TextStyle(fontSize: 12.5, color: Colors.grey.shade600),
                        ),
                      ],
                    ),
                  ],
                ),

                // TAB 2: OFFER HISTORY
                ListView(
                  padding: const EdgeInsets.all(14),
                  children: [
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: ['All', '50% off', '20% off', '75% off'].map((f) {
                          final active = _historyFilter == f;
                          return Padding(
                            padding: const EdgeInsets.only(right: 8),
                            child: ChoiceChip(
                              avatar: Icon(
                                Icons.percent,
                                size: 14,
                                color: active ? _kPartnerRose : Colors.black54,
                              ),
                              label: Text(f),
                              selected: active,
                              selectedColor: const Color(0xFFFFF8E1),
                              side: BorderSide(
                                  color: active ? _kPartnerRose : Colors.grey.shade400),
                              onSelected: (_) => setState(() => _historyFilter = f),
                            ),
                          );
                        }).toList(),
                      ),
                    ),
                    const SizedBox(height: 12),
                    ...historyFiltered.map(
                      (h) => Card(
                        margin: const EdgeInsets.only(bottom: 12),
                        color: Colors.white,
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14)),
                        child: Padding(
                          padding: const EdgeInsets.all(14),
                          child: Column(
                            children: [
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    h.offerTitle,
                                    style: const TextStyle(
                                      color: _kPartnerRose,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 16,
                                    ),
                                  ),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 10, vertical: 4),
                                    decoration: BoxDecoration(
                                      color: h.isInProgress
                                          ? const Color(0xFFDBEAFE)
                                          : const Color(0xFFDCFCE7),
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: Text(
                                      h.isInProgress ? 'In progress' : 'Completed',
                                      style: TextStyle(
                                        color: h.isInProgress
                                            ? const Color(0xFF1D4ED8)
                                            : const Color(0xFF15803D),
                                        fontWeight: FontWeight.w600,
                                        fontSize: 12,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 12),
                              Row(
                                children: [
                                  Expanded(
                                    child: _timeBox('Start Time *', h.startTime),
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: _timeBox('End Time *', h.endTime),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _offerCard(AppState appState, PartnerOffer o) {
    return Card(
      margin: const EdgeInsets.only(bottom: 14),
      color: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        o.title,
                        style: const TextStyle(
                          color: _kPartnerRose,
                          fontSize: 17,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      if (o.startTimeLabel != null && o.isActive) ...[
                        const SizedBox(height: 3),
                        Text(
                          'Start Time: ${o.startTimeLabel}',
                          style: const TextStyle(fontSize: 12, color: Color(0xFF334155)),
                        ),
                      ],
                    ],
                  ),
                ),
                Switch(
                  value: o.isActive,
                  activeThumbColor: const Color(0xFF28A75A),
                  onChanged: (v) {
                    appState.togglePartnerOffer(o.id, v);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          v
                              ? '${o.title} activated — synced live to Customer Marketplace!'
                              : '${o.title} deactivated.',
                        ),
                      ),
                    );
                  },
                ),
                Text(
                  o.isActive ? 'Active' : 'Inactive',
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 12.5,
                    color: o.isActive ? const Color(0xFF28A75A) : Colors.grey.shade600,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            _shareBlock(
              badge: 'New Users',
              badgeBg: const Color(0xFFDBEAFE),
              badgeFg: const Color(0xFF1D4ED8),
              baseRate: o.baseRate,
              offerRate: o.newUserRate,
              yourShare: o.newUserYourShare,
              platformShare: o.newUserPlatformShare,
            ),
            const SizedBox(height: 10),
            _shareBlock(
              badge: 'Loyal Users',
              badgeBg: const Color(0xFFFEF3C7),
              badgeFg: const Color(0xFF92400E),
              baseRate: o.baseRate,
              offerRate: o.loyalUserRate,
              yourShare: o.loyalUserYourShare,
              platformShare: o.loyalUserPlatformShare,
            ),
          ],
        ),
      ),
    );
  }

  Widget _shareBlock({
    required String badge,
    required Color badgeBg,
    required Color badgeFg,
    required double baseRate,
    required double offerRate,
    required double yourShare,
    required double platformShare,
  }) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                    color: badgeBg, borderRadius: BorderRadius.circular(8)),
                child: Text(badge,
                    style: TextStyle(
                        color: badgeFg, fontSize: 12, fontWeight: FontWeight.w600)),
              ),
              Row(
                children: [
                  Text(
                    '₹${baseRate.toStringAsFixed(1)}',
                    style: const TextStyle(
                      decoration: TextDecoration.lineThrough,
                      color: Colors.grey,
                      fontSize: 13.5,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    '₹${offerRate.toStringAsFixed(1)}',
                    style: const TextStyle(
                      color: Color(0xFF16A34A),
                      fontWeight: FontWeight.bold,
                      fontSize: 15,
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              _shareCell('Your Share', '₹${yourShare.toStringAsFixed(1)}'),
              _shareCell('AWY Share', '₹${platformShare.toStringAsFixed(1)}'),
              _shareCell('Customer pays', '₹${offerRate.toStringAsFixed(1)}'),
            ],
          ),
        ],
      ),
    );
  }

  Widget _shareCell(String label, String val) {
    return Expanded(
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 3),
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 6),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Column(
          children: [
            Text(label,
                style: TextStyle(fontSize: 11, color: Colors.grey.shade700),
                textAlign: TextAlign.center),
            const SizedBox(height: 4),
            Text(val,
                style:
                    const TextStyle(fontWeight: FontWeight.bold, fontSize: 14.5)),
          ],
        ),
      ),
    );
  }

  Widget _timeBox(String label, String val) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: TextStyle(fontSize: 11, color: Colors.grey.shade600)),
          const SizedBox(height: 4),
          Text(val,
              style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}

// ==============================================================================
// 5. MY REVIEWS SCREEN (Pinned, Video Testimonials, Flagged 0/10, Channel Filters)
// ==============================================================================
class MyReviewsScreen extends StatefulWidget {
  final Astrologer astrologer;
  const MyReviewsScreen({super.key, required this.astrologer});

  @override
  State<MyReviewsScreen> createState() => _MyReviewsScreenState();
}

class _MyReviewsScreenState extends State<MyReviewsScreen> {
  String _channelFilter = 'All';
  int _minStars = 0;
  bool _pinnedOnly = false;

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
    final appState = AppStateScope.of(context);
    final astro = appState.astrologers.firstWhere(
      (a) => a.id == widget.astrologer.id,
      orElse: () => widget.astrologer,
    );
    final filtered = appState.reviews.where((r) {
      if (_pinnedOnly && !r.isPinned) return false;
      if (_channelFilter != 'All' && r.channel != _channelFilter) return false;
      if (_minStars > 0 && r.rating < _minStars) return false;
      return true;
    }).toList();

    return Scaffold(
      backgroundColor: const Color(0xFFF6F6F8),
      appBar: AppBar(
        backgroundColor: _kPartnerRose,
        foregroundColor: Colors.white,
        elevation: 0,
        title: const Text('My Reviews'),
        actions: [
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 9, horizontal: 10),
            child: ElevatedButton.icon(
              onPressed: () => setState(() => _pinnedOnly = !_pinnedOnly),
              icon: Icon(
                Icons.push_pin,
                size: 14,
                color: _pinnedOnly ? _kPartnerRose : Colors.grey,
              ),
              label: Text(
                _pinnedOnly ? 'Pinned ✓' : 'Pinned',
                style: const TextStyle(fontSize: 12),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.white,
                foregroundColor: const Color(0xFF1E293B),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
              ),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          // Check Video Testimonials Row
          Material(
            color: Colors.white,
            child: ListTile(
              leading: const Icon(Icons.videocam, color: _kPartnerRose),
              title: const Text('Check Video Testimonials',
                  style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14.5)),
              trailing: const Icon(Icons.chevron_right),
              onTap: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Video testimonials from verified seekers appear here.'),
                  ),
                );
              },
            ),
          ),
          // Flagged Reviews 0/10 Quota Card
          Container(
            width: double.infinity,
            color: const Color(0xFFFFFBF0),
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    RichText(
                      text: const TextSpan(
                        style: TextStyle(color: Color(0xFF1E293B), fontSize: 14.5),
                        children: [
                          TextSpan(
                              text: 'Flagged reviews ',
                              style: TextStyle(fontWeight: FontWeight.bold)),
                          TextSpan(
                              text: '(excluding PO)',
                              style: TextStyle(color: Colors.black54, fontSize: 13)),
                        ],
                      ),
                    ),
                    Text(
                      '${astro.flaggedReviewsUsed}/10',
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14.5),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                ClipRRect(
                  borderRadius: BorderRadius.circular(6),
                  child: LinearProgressIndicator(
                    value: (astro.flaggedReviewsUsed / 10).clamp(0.0, 1.0),
                    minHeight: 8,
                    backgroundColor: Colors.white,
                    color: _kPartnerRose,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'System gives you maximum 10 flags for your reviews every month. Used balance will get reset every 1st day of the month.',
                  style: TextStyle(fontSize: 11.5, color: Colors.grey.shade700),
                ),
              ],
            ),
          ),

          // Filter Chips: All ★ | Call | Chat | Astromall
          Container(
            color: Colors.white,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  PopupMenuButton<int>(
                    onSelected: (v) => setState(() => _minStars = v),
                    itemBuilder: (_) => const [
                      PopupMenuItem(value: 0, child: Text('All Stars')),
                      PopupMenuItem(value: 5, child: Text('5 ★ Only')),
                      PopupMenuItem(value: 4, child: Text('4 ★ & above')),
                    ],
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(color: _kPartnerRose),
                      ),
                      child: Row(
                        children: [
                          Text(_minStars == 0 ? 'All' : '$_minStars+'),
                          const SizedBox(width: 4),
                          const Icon(Icons.star, size: 15, color: Colors.amber),
                          const Icon(Icons.keyboard_arrow_down, size: 16),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  _filterChip('All', Icons.list),
                  const SizedBox(width: 6),
                  _filterChip('Call', Icons.call),
                  const SizedBox(width: 6),
                  _filterChip('Chat', Icons.chat_bubble_outline),
                  const SizedBox(width: 6),
                  _filterChip('Astromall', Icons.shopping_bag_outlined),
                ],
              ),
            ),
          ),

          Expanded(
            child: filtered.isEmpty
                ? const Center(child: Text('No reviews matching this filter.'))
                : ListView.builder(
                    padding: const EdgeInsets.all(14),
                    itemCount: filtered.length,
                    itemBuilder: (_, idx) {
                      final r = filtered[idx];
                      return Card(
                        margin: const EdgeInsets.only(bottom: 12),
                        color: Colors.white,
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14)),
                        child: Padding(
                          padding: const EdgeInsets.all(14),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Row(
                                    children: [
                                      Text(r.customerName,
                                          style: const TextStyle(
                                              fontWeight: FontWeight.bold, fontSize: 15)),
                                      if (r.isPinned) ...[
                                        const SizedBox(width: 6),
                                        const Icon(Icons.push_pin,
                                            size: 14, color: _kPartnerRose),
                                      ],
                                    ],
                                  ),
                                  Row(
                                    children: [
                                      const Icon(Icons.star,
                                          color: Colors.amber, size: 16),
                                      const SizedBox(width: 3),
                                      Text('${r.rating} • ${r.channel}',
                                          style: const TextStyle(
                                              fontWeight: FontWeight.w600)),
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
                                  child: Text('Your Reply: ${r.partnerReply}',
                                      style: const TextStyle(fontSize: 12.5)),
                                ),
                              ],
                              const SizedBox(height: 6),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.end,
                                children: [
                                  TextButton.icon(
                                    onPressed: () => appState.toggleReviewPin(r.id),
                                    icon: Icon(
                                      r.isPinned
                                          ? Icons.push_pin
                                          : Icons.push_pin_outlined,
                                      size: 16,
                                    ),
                                    label: Text(r.isPinned ? 'Unpin' : 'Pin'),
                                  ),
                                  TextButton.icon(
                                    onPressed: r.isFlagged
                                        ? null
                                        : () {
                                            final ok =
                                                appState.flagReview(astro.id, r.id);
                                            ScaffoldMessenger.of(context).showSnackBar(
                                              SnackBar(
                                                content: Text(ok
                                                    ? 'Review flagged for Admin moderation.'
                                                    : 'Monthly flag limit (10/10) reached.'),
                                              ),
                                            );
                                          },
                                    icon: const Icon(Icons.flag_outlined, size: 16),
                                    label: Text(r.isFlagged ? 'Flagged' : 'Flag'),
                                  ),
                                  TextButton(
                                    onPressed: () => _openReplyDialog(context, r),
                                    child: Text(
                                        r.partnerReply == null ? 'Reply' : 'Edit Reply'),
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
      ),
    );
  }

  Widget _filterChip(String label, IconData icon) {
    final active = _channelFilter == label;
    return ChoiceChip(
      avatar: Icon(icon, size: 15),
      label: Text(label),
      selected: active,
      selectedColor: const Color(0xFFFFF8E1),
      side: BorderSide(color: active ? _kPartnerRose : Colors.grey.shade400),
      onSelected: (_) => setState(() => _channelFilter = label),
    );
  }
}
