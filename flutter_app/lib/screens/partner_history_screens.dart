import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import '../l10n/app_strings.dart';
import 'astromall_market_screen.dart';
import '../models/models.dart';
import '../services/astrology_service.dart';
import '../state/app_state.dart';
import '../widgets/brand_logo.dart';
import '../widgets/north_indian_chart.dart';
import 'partner_engagement_screens.dart';

const Color _kPartnerRose = Color(0xFFF39C9B);

/// Shared diagonal "Loyal" golden ribbon banner used across History & Assistant Chat
class LoyalCornerRibbon extends StatelessWidget {
  const LoyalCornerRibbon({super.key});

  @override
  Widget build(BuildContext context) {
    return Positioned(
      top: 10,
      left: -26,
      child: Transform.rotate(
        angle: -0.785398, // -45 degrees
        child: Container(
          width: 92,
          padding: const EdgeInsets.symmetric(vertical: 2),
          alignment: Alignment.center,
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [Color(0xFFFDE047), Color(0xFFD9A621)],
            ),
          ),
          child: const Text(
            'Loyal',
            style: TextStyle(
              fontSize: 10.5,
              fontWeight: FontWeight.bold,
              color: Color(0xFF1E293B),
            ),
          ),
        ),
      ),
    );
  }
}

// ==============================================================================
// 1. CALLING HISTORY & CHAT HISTORY SCREEN
// ==============================================================================
class CallChatHistoryScreen extends StatefulWidget {
  final Astrologer astrologer;
  final bool isChatHistory;
  final bool embedded;

  const CallChatHistoryScreen({
    super.key,
    required this.astrologer,
    required this.isChatHistory,
    this.embedded = false,
  });

  @override
  State<CallChatHistoryScreen> createState() => _CallChatHistoryScreenState();
}

class _CallChatHistoryScreenState extends State<CallChatHistoryScreen> {
  final Set<String> _expandedEarnings = {};

  void _copy(String label, String val) {
    Clipboard.setData(ClipboardData(text: val));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(duration: const Duration(seconds: 1), content: Text('$label copied: $val')),
    );
  }

  Future<void> _openCustomerKundli(OrderRecord order) async {
    final profile = BirthProfile(
      id: 'bp_${order.id}',
      fullName: order.customerName,
      gender: order.customerGender,
      birthDate: DateTime(1990, 6, 15),
      birthTime: '10:30',
      birthPlace: order.customerPob,
      latitude: 28.6139,
      longitude: 77.2090,
    );
    final report = await AstrologyService.generateKundli(profile);
    if (!mounted) return;
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.78,
        maxChildSize: 0.92,
        builder: (_, scrollCtrl) => ListView(
          controller: scrollCtrl,
          padding: const EdgeInsets.all(16),
          children: [
            Text(
              'Kundli — ${order.customerName} (${order.userCode})',
              style: const TextStyle(fontSize: 16.5, fontWeight: FontWeight.bold),
            ),
            Text(
              'DOB: ${order.customerDob}\nPOB: ${order.customerPob}',
              style: TextStyle(fontSize: 12, color: Colors.grey.shade700),
            ),
            const SizedBox(height: 14),
            Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 300),
                child: NorthIndianChart(
                  ascendantSignNumber: report.ascendantSignNumber,
                  housePlanets: report.housePlanets,
                ),
              ),
            ),
            const SizedBox(height: 14),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Ascendant: ${report.ascendant}'),
                    Text('Moon Sign: ${report.moonSign}'),
                    Text('Nakshatra: ${report.nakshatra}'),
                    Text('Mangal Dosha: ${report.mangalDosha}'),
                    Text('Dasha: ${report.currentDasha}'),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _openNoteDialog(AppState appState, OrderRecord order) {
    final ctrl = TextEditingController(text: order.partnerNote);
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Consultation Note — ${order.customerName}'),
        content: TextField(
          controller: ctrl,
          maxLines: 3,
          decoration: const InputDecoration(
            hintText: 'Add private consultation notes or remedy follow-up...',
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          FilledButton(
            onPressed: () {
              appState.saveOrderNote(order.id, ctrl.text);
              Navigator.pop(ctx);
            },
            child: const Text('Save Note'),
          ),
        ],
      ),
    );
  }

  void _openDefaultMessageDialog(AppState appState, Astrologer astro) {
    final ctrl = TextEditingController(text: astro.defaultChatMessage);
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Create Default Chat Message'),
        content: TextField(
          controller: ctrl,
          maxLines: 4,
          decoration: const InputDecoration(
            hintText: 'Auto-greeting sent when you accept a new chat...',
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          FilledButton(
            onPressed: () {
              appState.setDefaultChatMessage(astro.id, ctrl.text);
              Navigator.pop(ctx);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Default chat message saved!'),
                  backgroundColor: Colors.green,
                ),
              );
            },
            style: FilledButton.styleFrom(backgroundColor: _kPartnerRose),
            child: const Text('Save Default'),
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
    final records = appState.orderHistory.where((o) {
      return widget.isChatHistory
          ? o.channel == SessionChannel.chat
          : o.channel != SessionChannel.chat;
    }).toList();

    final content = Column(
        children: [
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(12, 12, 12, 16),
              children: [
                if (records.isEmpty)
                  const Padding(
                    padding: EdgeInsets.only(top: 80),
                    child: Center(
                      child: Text('No history available for the last 3 days.'),
                    ),
                  )
                else
                  ...records.map((o) => _buildOrderCard(context, appState, astro, o)),
                const SizedBox(height: 8),
                Center(
                  child: Text(
                    'Data shown for last 3 days only',
                    style: TextStyle(fontSize: 12.5, color: Colors.grey.shade600),
                  ),
                ),
              ],
            ),
          ),
          if (widget.isChatHistory)
            SizedBox(
              width: double.infinity,
              child: Material(
                color: _kPartnerRose,
                child: InkWell(
                  onTap: () => _openDefaultMessageDialog(appState, astro),
                  child: SafeArea(
                    top: false,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.add, color: Colors.white, size: 22),
                          const SizedBox(width: 8),
                          Text(
                            AppStrings.t(context, 'create_default_msg'),
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w600,
                              fontSize: 16,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      );
    if (widget.embedded) return content;
    return Scaffold(
      appBar: AppBar(
        backgroundColor: _kPartnerRose,
        foregroundColor: Colors.white,
        elevation: 0,
        title: Text(
          widget.isChatHistory ? 'Chat History' : 'Calling History',
          style: const TextStyle(fontWeight: FontWeight.w500),
        ),
      ),
      body: content,
    );
  }

  Widget _buildOrderCard(
    BuildContext context,
    AppState appState,
    Astrologer astro,
    OrderRecord o,
  ) {
    final isExpanded = _expandedEarnings.contains(o.id);
    final dateStr = widget.isChatHistory
        ? DateFormat('dd MMM yy, hh:mm a').format(o.completedAt)
        : '${DateFormat('dd MMM yyyy').format(o.completedAt)} (${o.timeRange})';

    return Card(
      margin: const EdgeInsets.only(bottom: 14),
      elevation: 1.5,
      color: Colors.white,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      child: Stack(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Top Row: New/Repeat (indian) | Completed ✓ | icons
                Row(
                  children: [
                    const SizedBox(width: 24),
                    Text(
                      '${o.isRepeat ? "Repeat" : "New"} (${o.isIndian ? "indian" : "intl"})',
                      style: const TextStyle(
                        color: Color(0xFF3B82C4),
                        fontSize: 13.5,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const Padding(
                      padding: EdgeInsets.symmetric(horizontal: 8),
                      child: Text('|', style: TextStyle(color: Colors.grey)),
                    ),
                    Text(
                      o.status,
                      style: const TextStyle(
                        color: Color(0xFF2E9E5B),
                        fontSize: 13.5,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(width: 5),
                    const Icon(Icons.check_circle, color: Color(0xFF2E9E5B), size: 17),
                    const Spacer(),
                    InkWell(
                      onTap: () => _openNoteDialog(appState, o),
                      child: const Icon(Icons.assignment_outlined,
                          size: 20, color: _kPartnerRose),
                    ),
                    const SizedBox(width: 10),
                    PopupMenuButton<String>(
                      padding: EdgeInsets.zero,
                      icon: const Icon(Icons.more_vert, size: 20, color: Colors.black54),
                      onSelected: (v) {
                        if (v == 'copy') _copy('Order ID', o.orderCode);
                        if (v == 'note') _openNoteDialog(appState, o);
                      },
                      itemBuilder: (_) => const [
                        PopupMenuItem(value: 'copy', child: Text('Copy Order ID')),
                        PopupMenuItem(value: 'note', child: Text('Add / Edit Note')),
                      ],
                    ),
                    InkWell(
                      onTap: () => appState.toggleOrderFavorite(o.id),
                      child: Icon(
                        o.isFavorite ? Icons.favorite : Icons.favorite_border,
                        size: 21,
                        color: o.isFavorite ? const Color(0xFFE11D48) : Colors.black54,
                      ),
                    ),
                  ],
                ),
                const Divider(height: 18),

                // Brand + Order ID + Expandable Earnings
                Row(
                  children: [
                    const BrandLogo(size: 24, showGlow: false),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Row(
                        children: [
                          Flexible(
                            child: Text(
                              'Astro With You (#${o.orderCode})',
                              style: const TextStyle(
                                fontWeight: FontWeight.w600,
                                fontSize: 13,
                                color: Color(0xFF1E293B),
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          const SizedBox(width: 4),
                          GestureDetector(
                            onTap: () => _copy('Order ID', o.orderCode),
                            child: const Icon(Icons.copy,
                                size: 15, color: _kPartnerRose),
                          ),
                        ],
                      ),
                    ),
                    InkWell(
                      onTap: () {
                        setState(() {
                          if (isExpanded) {
                            _expandedEarnings.remove(o.id);
                          } else {
                            _expandedEarnings.add(o.id);
                          }
                        });
                      },
                      child: Row(
                        children: [
                          Text(
                            '₹ ${o.partnerEarning.toStringAsFixed(1)}',
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 15.5,
                            ),
                          ),
                          Icon(
                            isExpanded
                                ? Icons.keyboard_arrow_up
                                : Icons.keyboard_arrow_down,
                            size: 18,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                if (isExpanded) ...[
                  const SizedBox(height: 6),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF8FAFC),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      'Gross Paid by Customer: ₹${o.totalAmount.toStringAsFixed(1)}  •  Your Share: ₹${o.partnerEarning.toStringAsFixed(1)}',
                      style: TextStyle(fontSize: 11.5, color: Colors.grey.shade700),
                    ),
                  ),
                ],
                const SizedBox(height: 4),
                Text(dateStr,
                    style: const TextStyle(fontSize: 12.5, color: Color(0xFF334155))),
                const SizedBox(height: 10),

                // Structured Customer Details Table
                _detailRow('Name', '${o.customerName} (${o.userCode})',
                    copyVal: o.userCode),
                if (!widget.isChatHistory) _detailRow('Gender', o.customerGender),
                _detailRow('DOB', o.customerDob),
                _detailRow(
                  'Duration',
                  widget.isChatHistory
                      ? '${o.durationMins} minutes (${o.timeRange})'
                      : '${o.durationMins} minutes',
                ),
                _detailRow('Rate', '₹ ${o.ratePerMin.toStringAsFixed(1)}/min'),
                _detailRow('offer', o.offerLabel, valueColor: const Color(0xFFD97706)),
                _detailRow('POB', o.customerPob, copyVal: o.customerPob),

                if (o.partnerNote.isNotEmpty) ...[
                  const SizedBox(height: 6),
                  Text('Note: ${o.partnerNote}',
                      style: const TextStyle(
                          fontSize: 11.5,
                          fontStyle: FontStyle.italic,
                          color: Colors.indigo)),
                ],
                const SizedBox(height: 12),

                // 3 Action Buttons: Suggest Remedy | Open Kundli | Chat Assistant
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => SuggestedRemediesScreen(
                                astrologer: astro,
                                prefillCustomer: o.customerName,
                                prefillUserCode: o.userCode,
                              ),
                            ),
                          );
                        },
                        style: OutlinedButton.styleFrom(
                          side: const BorderSide(color: _kPartnerRose),
                          foregroundColor: const Color(0xFF1E293B),
                          padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 4),
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8)),
                        ),
                        child: const Text('Suggest Remedy',
                            style: TextStyle(fontSize: 11.5),
                            overflow: TextOverflow.ellipsis),
                      ),
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => _openCustomerKundli(o),
                        style: OutlinedButton.styleFrom(
                          side: const BorderSide(color: _kPartnerRose),
                          foregroundColor: const Color(0xFF1E293B),
                          padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 4),
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8)),
                        ),
                        child: const Text('Open Kundli',
                            style: TextStyle(fontSize: 11.5),
                            overflow: TextOverflow.ellipsis),
                      ),
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: FilledButton.icon(
                        onPressed: () {
                          final thread = appState.ensureAssistantThread(
                            customerName: o.customerName,
                            userCode: o.userCode,
                            isLoyal: o.isLoyal,
                          );
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => AssistantThreadDetailScreen(threadId: thread.id),
                            ),
                          );
                        },
                        icon: const Icon(Icons.support_agent, size: 14),
                        label: const Text('Chat Assistant',
                            style: TextStyle(fontSize: 11),
                            overflow: TextOverflow.ellipsis),
                        style: FilledButton.styleFrom(
                          backgroundColor: const Color(0xFF28A75A),
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 4),
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8)),
                        ),
                      ),
                    ),
                  ],
                ),

                // Refund link for Chat History
                if (widget.isChatHistory) ...[
                  const SizedBox(height: 10),
                  GestureDetector(
                    onTap: o.refundRequested
                        ? null
                        : () {
                            appState.requestOrderRefund(o.id);
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                    'Refund initiated for ${o.customerName} (#${o.orderCode}).'),
                              ),
                            );
                          },
                    child: Text(
                      o.refundRequested ? 'Refund Requested' : 'Refund',
                      style: TextStyle(
                        color: o.refundRequested ? Colors.grey : const Color(0xFFD9534F),
                        decoration: TextDecoration.underline,
                        decorationColor:
                            o.refundRequested ? Colors.grey : const Color(0xFFD9534F),
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
          if (o.isLoyal) const LoyalCornerRibbon(),
        ],
      ),
    );
  }

  Widget _detailRow(String label, String value, {String? copyVal, Color? valueColor}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2.5),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 74,
            child: Text(
              label,
              style: const TextStyle(fontSize: 13, color: Color(0xFF475569)),
            ),
          ),
          const Text(':   ', style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold)),
          Expanded(
            child: Text(
              value,
              style: TextStyle(
                fontSize: 13,
                color: valueColor ?? const Color(0xFF1E293B),
                fontWeight: valueColor != null ? FontWeight.w600 : FontWeight.w500,
              ),
            ),
          ),
          if (copyVal != null) ...[
            const SizedBox(width: 6),
            GestureDetector(
              onTap: () => _copy(label, copyVal),
              child: const Icon(Icons.copy, size: 15, color: _kPartnerRose),
            ),
          ],
        ],
      ),
    );
  }
}

// ==============================================================================
// 2. ASTROMALL ORDERS & LISTINGS SCREEN
// ==============================================================================
class AstromallOrdersScreen extends StatefulWidget {
  final Astrologer astrologer;
  final bool embedded;
  final bool showSearchExternal;

  const AstromallOrdersScreen({
    super.key,
    required this.astrologer,
    this.embedded = false,
    this.showSearchExternal = false,
  });

  @override
  State<AstromallOrdersScreen> createState() => _AstromallOrdersScreenState();
}

class _AstromallOrdersScreenState extends State<AstromallOrdersScreen> {
  int _selectedSegment = 0; // 0 = Orders, 1 = Chats
  String _searchQuery = '';
  bool _showSearch = false;

  void _openListingsSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.7,
        builder: (_, sc) => ListView(
          controller: sc,
          padding: const EdgeInsets.all(16),
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('My Astromall Listings',
                    style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
                FilledButton.icon(
                  onPressed: () {
                    Navigator.pop(ctx);
                    showAddAstromallProductSheet(
                      context,
                      listedByRole: 'Astrologer',
                      listedByName: widget.astrologer.name,
                      listedByAstroId: widget.astrologer.id,
                    );
                  },
                  icon: const Icon(Icons.add, size: 16),
                  label: const Text('List Product'),
                  style: FilledButton.styleFrom(
                    backgroundColor: const Color(0xFF0F172A),
                    foregroundColor: const Color(0xFFF4C44E),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            ...AppStateScope.of(context).astromallProducts.map(
              (p) => Card(
                margin: const EdgeInsets.only(bottom: 10),
                child: ListTile(
                  title: Text(p.name,
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                  subtitle: Text('${p.category} • ₹${p.priceInr.toStringAsFixed(0)}\n${p.benefit}',
                      style: const TextStyle(fontSize: 12)),
                  isThreeLine: true,
                  trailing: FilledButton(
                    onPressed: () {
                      AppStateScope.of(context).addSuggestedRemedy(
                        SuggestedRemedy(
                          id: 'rem_${DateTime.now().millisecondsSinceEpoch}',
                          customerName: 'Abhay',
                          userCode: 'AWY-GN2X47M',
                          astrologerName: widget.astrologer.name,
                          remedyTitle: p.name,
                          category: p.category,
                          details: p.benefit,
                          priceInr: p.priceInr,
                          isBooked: false,
                          createdAt: DateTime.now(),
                        ),
                      );
                      Navigator.pop(ctx);
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('${p.name} suggested to user!')),
                      );
                    },
                    style: FilledButton.styleFrom(backgroundColor: _kPartnerRose),
                    child: const Text('Suggest'),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final appState = AppStateScope.of(context);
    final orders = appState.astromallOrders.where((o) {
      if (_searchQuery.isEmpty) return true;
      final q = _searchQuery.toLowerCase();
      return o.customerName.toLowerCase().contains(q) ||
          o.productName.toLowerCase().contains(q) ||
          o.orderId.contains(q);
    }).toList();

    final mallBody = Column(
        children: [
          if (_showSearch || widget.showSearchExternal)
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 10, 12, 0),
              child: TextField(
                onChanged: (v) => setState(() => _searchQuery = v),
                decoration: const InputDecoration(
                  hintText: 'Search Order ID, Customer, or Product...',
                  prefixIcon: Icon(Icons.search),
                  filled: true,
                  fillColor: Colors.white,
                  isDense: true,
                  border: OutlineInputBorder(),
                ),
              ),
            ),

          // Segmented Pill Tabs: Orders | Chats
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 12, 12, 10),
            child: Row(
              children: [
                Expanded(
                  child: _pillTab('Orders', _selectedSegment == 0,
                      () => setState(() => _selectedSegment = 0)),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _pillTab('Chats', _selectedSegment == 1,
                      () => setState(() => _selectedSegment = 1)),
                ),
              ],
            ),
          ),

          Expanded(
            child: _selectedSegment == 0
                ? ListView.builder(
                    padding: const EdgeInsets.fromLTRB(12, 2, 12, 16),
                    itemCount: orders.length,
                    itemBuilder: (_, idx) {
                      final o = orders[idx];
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
                                children: [
                                  Text(
                                    o.isIndian ? 'Indian' : 'Intl',
                                    style: const TextStyle(
                                        color: Color(0xFF3B82C4),
                                        fontWeight: FontWeight.w500),
                                  ),
                                  const Padding(
                                    padding: EdgeInsets.symmetric(horizontal: 8),
                                    child: Text('|', style: TextStyle(color: Colors.grey)),
                                  ),
                                  Text(
                                    o.status,
                                    style: const TextStyle(
                                        color: Color(0xFF2E9E5B),
                                        fontWeight: FontWeight.w600),
                                  ),
                                  const SizedBox(width: 5),
                                  const Icon(Icons.check_circle,
                                      color: Color(0xFF2E9E5B), size: 17),
                                  const Spacer(),
                                  const Icon(Icons.assignment_outlined,
                                      size: 20, color: _kPartnerRose),
                                  const SizedBox(width: 12),
                                  InkWell(
                                    onTap: () =>
                                        appState.toggleAstromallOrderFavorite(o.id),
                                    child: Icon(
                                      o.isFavorite
                                          ? Icons.favorite
                                          : Icons.favorite_border,
                                      size: 21,
                                      color: o.isFavorite
                                          ? const Color(0xFFE11D48)
                                          : Colors.black54,
                                    ),
                                  ),
                                ],
                              ),
                              const Divider(height: 18),
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Row(
                                          children: [
                                            Flexible(
                                              child: Text(
                                                'Order Id: ${o.orderId}',
                                                style: const TextStyle(
                                                    fontWeight: FontWeight.w600,
                                                    fontSize: 13.5),
                                              ),
                                            ),
                                            const SizedBox(width: 6),
                                            GestureDetector(
                                              onTap: () {
                                                Clipboard.setData(
                                                    ClipboardData(text: o.orderId));
                                                ScaffoldMessenger.of(context).showSnackBar(
                                                  const SnackBar(
                                                      content: Text('Order ID copied!')),
                                                );
                                              },
                                              child: const Icon(Icons.copy,
                                                  size: 15, color: _kPartnerRose),
                                            ),
                                          ],
                                        ),
                                        const SizedBox(height: 3),
                                        Text(o.orderedAtLabel,
                                            style: TextStyle(
                                                fontSize: 11.5,
                                                color: Colors.grey.shade600)),
                                      ],
                                    ),
                                  ),
                                  Column(
                                    crossAxisAlignment: CrossAxisAlignment.end,
                                    children: [
                                      Text(
                                        '₹${o.partnerEarning.toStringAsFixed(2)}',
                                        style: const TextStyle(
                                            fontWeight: FontWeight.bold, fontSize: 16),
                                      ),
                                      Text('Your Earnings',
                                          style: TextStyle(
                                              fontSize: 10.5,
                                              color: Colors.grey.shade600)),
                                    ],
                                  ),
                                ],
                              ),
                              const SizedBox(height: 10),
                              Row(
                                children: [
                                  Flexible(
                                    child: Text(
                                      'Name: ${o.customerName} (${o.userCode})',
                                      style: const TextStyle(
                                          fontWeight: FontWeight.w500, fontSize: 13.5),
                                    ),
                                  ),
                                  const SizedBox(width: 6),
                                  const Icon(Icons.copy, size: 15, color: _kPartnerRose),
                                ],
                              ),
                              const SizedBox(height: 4),
                              Text('Product Name: ${o.productName}',
                                  style: const TextStyle(fontSize: 13)),
                              const SizedBox(height: 4),
                              Text('Quantity: ${o.quantity}',
                                  style: const TextStyle(fontSize: 13)),
                              const SizedBox(height: 12),
                              Row(
                                children: [
                                  OutlinedButton(
                                    onPressed: () {
                                      Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                          builder: (_) => SuggestedRemediesScreen(
                                            astrologer: widget.astrologer,
                                            prefillCustomer: o.customerName,
                                            prefillUserCode: o.userCode,
                                          ),
                                        ),
                                      );
                                    },
                                    style: OutlinedButton.styleFrom(
                                      side: const BorderSide(color: _kPartnerRose),
                                      foregroundColor: const Color(0xFF1E293B),
                                      shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(8)),
                                    ),
                                    child: const Text('Suggest Remedy',
                                        style: TextStyle(fontSize: 12)),
                                  ),
                                  const SizedBox(width: 10),
                                  FilledButton(
                                    onPressed: () {
                                      final t = appState.ensureAssistantThread(
                                        customerName: o.customerName,
                                        userCode: o.userCode,
                                      );
                                      Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                          builder: (_) =>
                                              AssistantThreadDetailScreen(threadId: t.id),
                                        ),
                                      );
                                    },
                                    style: FilledButton.styleFrom(
                                      backgroundColor: const Color(0xFF28A75A),
                                      shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(8)),
                                    ),
                                    child: const Text('Chat Assistant',
                                        style: TextStyle(fontSize: 12)),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  )
                : ListView(
                    padding: const EdgeInsets.all(14),
                    children: appState.astromallOrders
                        .map(
                          (o) => Card(
                            margin: const EdgeInsets.only(bottom: 10),
                            child: ListTile(
                              leading: const CircleAvatar(
                                backgroundColor: Color(0xFFFFEFEA),
                                child: Icon(Icons.chat_bubble_outline,
                                    color: _kPartnerRose, size: 18),
                              ),
                              title: Text('${o.customerName} (${o.userCode})',
                                  style: const TextStyle(
                                      fontWeight: FontWeight.bold, fontSize: 14)),
                              subtitle: Text('Order #${o.orderId} • ${o.productName}',
                                  maxLines: 1, overflow: TextOverflow.ellipsis),
                              trailing: const Icon(Icons.chevron_right),
                              onTap: () {
                                final t = appState.ensureAssistantThread(
                                  customerName: o.customerName,
                                  userCode: o.userCode,
                                );
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) =>
                                        AssistantThreadDetailScreen(threadId: t.id),
                                  ),
                                );
                              },
                            ),
                          ),
                        )
                        .toList(),
                  ),
          ),

          // Bottom CTA Button: My Astromall Listings (with + List Product inside)
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(14, 6, 14, 12),
              child: SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: () => _openListingsSheet(context),
                  style: FilledButton.styleFrom(
                    backgroundColor: _kPartnerRose,
                    foregroundColor: const Color(0xFF0F172A),
                    padding: const EdgeInsets.symmetric(vertical: 13),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10)),
                  ),
                  child: const Text(
                    'My Astromall Listings (+ Add Product)',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                  ),
                ),
              ),
            ),
          ),
        ],
      );

    if (widget.embedded) return mallBody;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: _kPartnerRose,
        foregroundColor: Colors.white,
        elevation: 0,
        title: const Text('AstroMall Orders', style: TextStyle(fontSize: 18)),
        actions: [
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 9),
            child: ElevatedButton.icon(
              onPressed: () => _openListingsSheet(context),
              icon: const Icon(Icons.volunteer_activism, size: 15),
              label: const Text('Astromall\nListings',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 9.5, height: 1.05)),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.white,
                foregroundColor: const Color(0xFF0F172A),
                padding: const EdgeInsets.symmetric(horizontal: 10),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
              ),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.search),
            onPressed: () => setState(() => _showSearch = !_showSearch),
          ),
          IconButton(
            icon: const Icon(Icons.filter_alt_outlined),
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Showing all CLOSED & ACTIVE AstroMall orders.')),
              );
            },
          ),
        ],
      ),
      body: mallBody,
    );
  }

  Widget _pillTab(String label, bool active, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 11),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: active ? const Color(0xFFEB7E84) : const Color(0xFFECECEC),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: active ? Colors.white : const Color(0xFF475569),
            fontWeight: FontWeight.w600,
            fontSize: 14,
          ),
        ),
      ),
    );
  }
}
