import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../l10n/app_strings.dart';
import '../models/models.dart';
import '../state/app_state.dart';

const Color _kMallRose = Color(0xFFF39C9B);

/// Shared modal sheet:
/// - Admin -> publishes immediately to User AstroMall (approved)
/// - Astrologer -> submits a Listing Request (pending) that MUST be accepted by Admin first
void showAddAstromallProductSheet(
  BuildContext context, {
  required String listedByRole, // 'Admin' or 'Astrologer'
  required String listedByName,
  String? listedByAstroId,
}) {
  final isAdmin = listedByRole == 'Admin';
  final nameCtrl = TextEditingController();
  final priceCtrl = TextEditingController(text: '799');
  final benefitCtrl = TextEditingController();
  final tagCtrl = TextEditingController(
    text: isAdmin ? 'Official' : 'Astrologer Energized',
  );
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
          16,
          16,
          16,
          MediaQuery.of(ctx).viewInsets.bottom + 20,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              isAdmin
                  ? 'Add Official AstroMall Product'
                  : 'Request New AstroMall Listing',
              style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 4),
            Text(
              isAdmin
                  ? 'Published directly to the User AstroMall Marketplace as $listedByName.'
                  : 'Your listing request will appear under "Requests" and go live to Users only after Admin approval.',
              style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: nameCtrl,
              decoration: const InputDecoration(
                labelText: 'Product / Pooja Name *',
                border: OutlineInputBorder(),
                isDense: true,
              ),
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
                    items: const [
                      'Bracelets',
                      'E-Pooja',
                      'Gemstone',
                      'Rudraksha',
                      'Vastu',
                      'Yantra',
                    ].map((c) => DropdownMenuItem(value: c, child: Text(c))).toList(),
                    onChanged: (v) {
                      if (v != null) setSheetState(() => category = v);
                    },
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: TextField(
                    controller: priceCtrl,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Price (₹) *',
                      border: OutlineInputBorder(),
                      isDense: true,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            TextField(
              controller: tagCtrl,
              decoration: const InputDecoration(
                labelText: 'Badge Tag (e.g. Temple Siddhi / Lab Certified)',
                border: OutlineInputBorder(),
                isDense: true,
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: benefitCtrl,
              maxLines: 2,
              decoration: const InputDecoration(
                labelText: 'Product Benefits / Ritual Details *',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 14),
            FilledButton.icon(
              onPressed: () {
                if (nameCtrl.text.trim().isEmpty) return;
                final price = double.tryParse(priceCtrl.text.trim()) ?? 699;
                final product = AstromallProduct(
                  id: 'am_${DateTime.now().millisecondsSinceEpoch}',
                  name: nameCtrl.text.trim(),
                  category: category,
                  priceInr: price,
                  benefit: benefitCtrl.text.trim().isEmpty
                      ? 'Authentic energized Astro With You spiritual offering.'
                      : benefitCtrl.text.trim(),
                  listedByRole: listedByRole,
                  listedByName: listedByName,
                  listedByAstroId: listedByAstroId,
                  isActive: isAdmin,
                  badgeTag:
                      tagCtrl.text.trim().isEmpty ? 'Verified' : tagCtrl.text.trim(),
                  approvalStatus: isAdmin
                      ? ListingApprovalStatus.approved
                      : ListingApprovalStatus.pending,
                  requestedAt: DateTime.now(),
                );

                final state = AppStateScope.of(context);
                if (isAdmin) {
                  state.addAstromallProduct(product);
                } else {
                  state.submitAstrologerListingRequest(product);
                }
                Navigator.pop(ctx);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      isAdmin
                          ? '"${product.name}" is now LIVE on User AstroMall!'
                          : 'Listing request for "${product.name}" submitted — awaiting Admin approval.',
                    ),
                    backgroundColor: isAdmin ? Colors.green : Colors.orange.shade800,
                  ),
                );
              },
              icon: Icon(isAdmin ? Icons.storefront : Icons.send_outlined),
              label: Text(
                isAdmin ? 'Publish to AstroMall' : 'Submit Listing Request',
              ),
              style: FilledButton.styleFrom(
                backgroundColor:
                    isAdmin ? const Color(0xFF0F172A) : _kMallRose,
                foregroundColor:
                    isAdmin ? const Color(0xFFF4C44E) : const Color(0xFF0F172A),
                padding: const EdgeInsets.symmetric(vertical: 13),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

// ==============================================================================
// ASTROLOGER SCREEN: MY ASTROMALL LISTINGS (Requests | Listed + "+ Add New Listings")
// ==============================================================================
class MyAstromallListingsScreen extends StatefulWidget {
  final Astrologer astrologer;

  const MyAstromallListingsScreen({super.key, required this.astrologer});

  @override
  State<MyAstromallListingsScreen> createState() =>
      _MyAstromallListingsScreenState();
}

class _MyAstromallListingsScreenState extends State<MyAstromallListingsScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabCtrl;
  bool _showSearch = false;
  String _searchQuery = '';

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

  List<AstromallProduct> _applySearch(List<AstromallProduct> list) {
    if (_searchQuery.trim().isEmpty) return list;
    final q = _searchQuery.toLowerCase();
    return list
        .where((p) =>
            p.name.toLowerCase().contains(q) ||
            p.category.toLowerCase().contains(q))
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    final appState = AppStateScope.of(context);
    final requests =
        _applySearch(appState.astrologerListingRequests(widget.astrologer.id));
    final listed =
        _applySearch(appState.astrologerListedProducts(widget.astrologer.id));

    return Scaffold(
      appBar: AppBar(
        backgroundColor: _kMallRose,
        foregroundColor: const Color(0xFF1E293B),
        elevation: 0,
        title: Text(
          AppStrings.t(context, 'my_astromall_listings'),
          style: const TextStyle(
            fontWeight: FontWeight.w500,
            fontSize: 18.5,
            color: Color(0xFF1E293B),
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.search, color: Color(0xFF1E293B), size: 25),
            onPressed: () => setState(() => _showSearch = !_showSearch),
          ),
        ],
      ),
      body: Column(
        children: [
          if (_showSearch)
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 10, 12, 6),
              child: TextField(
                onChanged: (v) => setState(() => _searchQuery = v),
                decoration: const InputDecoration(
                  hintText: 'Search by product name or category...',
                  prefixIcon: Icon(Icons.search),
                  isDense: true,
                  border: OutlineInputBorder(),
                ),
              ),
            ),

          // 2-Tab Bar: Requests | Listed (exact underline style)
          Material(
            color: Theme.of(context).cardColor,
            child: TabBar(
              controller: _tabCtrl,
              labelColor: Theme.of(context).brightness == Brightness.dark
                  ? Colors.white
                  : const Color(0xFF0F172A),
              unselectedLabelColor: Colors.grey.shade600,
              indicatorColor: _kMallRose,
              indicatorWeight: 2.8,
              indicatorSize: TabBarIndicatorSize.tab,
              labelStyle:
                  const TextStyle(fontSize: 14.5, fontWeight: FontWeight.w600),
              tabs: [
                Tab(
                  text: requests.isEmpty
                      ? AppStrings.t(context, 'requests')
                      : '${AppStrings.t(context, "requests")} (${requests.length})',
                ),
                Tab(
                  text: listed.isEmpty
                      ? AppStrings.t(context, 'listed')
                      : '${AppStrings.t(context, "listed")} (${listed.length})',
                ),
              ],
            ),
          ),

          Expanded(
            child: TabBarView(
              controller: _tabCtrl,
              children: [
                // TAB 1: REQUESTS (Pending / Rejected — awaiting Admin acceptance)
                requests.isEmpty
                    ? Center(
                        child: Text(
                          AppStrings.t(context, 'no_data_available'),
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w500,
                            color: Color(0xFF334155),
                          ),
                        ),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.all(14),
                        itemCount: requests.length,
                        itemBuilder: (_, idx) {
                          final p = requests[idx];
                          final isRejected =
                              p.approvalStatus == ListingApprovalStatus.rejected;
                          final badgeColor =
                              isRejected ? Colors.red : Colors.orange.shade800;
                          return Card(
                            margin: const EdgeInsets.only(bottom: 12),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                              side: BorderSide(
                                color: badgeColor.withValues(alpha: 0.45),
                              ),
                            ),
                            child: Padding(
                              padding: const EdgeInsets.all(14),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                            horizontal: 8, vertical: 3),
                                        decoration: BoxDecoration(
                                          color: badgeColor.withValues(alpha: 0.12),
                                          borderRadius: BorderRadius.circular(8),
                                        ),
                                        child: Text(
                                          isRejected
                                              ? 'REJECTED BY ADMIN'
                                              : 'PENDING ADMIN APPROVAL',
                                          style: TextStyle(
                                            color: badgeColor,
                                            fontSize: 10.5,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                      ),
                                      Text(
                                        '₹${p.priceInr.toStringAsFixed(0)}',
                                        style: const TextStyle(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 16,
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    p.name,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 15,
                                    ),
                                  ),
                                  const SizedBox(height: 3),
                                  Text(
                                    '${p.category} • ${p.badgeTag}',
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: Colors.grey.shade600,
                                    ),
                                  ),
                                  const SizedBox(height: 5),
                                  Text(p.benefit,
                                      style: const TextStyle(fontSize: 12.5)),
                                  if (p.adminRemarks.isNotEmpty) ...[
                                    const SizedBox(height: 8),
                                    Text(
                                      'Status: ${p.adminRemarks}',
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: isRejected
                                            ? Colors.red.shade700
                                            : Colors.orange.shade900,
                                        fontStyle: FontStyle.italic,
                                      ),
                                    ),
                                  ],
                                  const SizedBox(height: 6),
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      if (p.requestedAt != null)
                                        Text(
                                          'Requested ${DateFormat("dd MMM, hh:mm a").format(p.requestedAt!)}',
                                          style: TextStyle(
                                            fontSize: 11,
                                            color: Colors.grey.shade600,
                                          ),
                                        )
                                      else
                                        const SizedBox.shrink(),
                                      TextButton.icon(
                                        onPressed: () =>
                                            appState.deleteAstromallProduct(p.id),
                                        icon: const Icon(Icons.delete_outline,
                                            size: 16, color: Colors.red),
                                        label: const Text('Withdraw',
                                            style: TextStyle(
                                                color: Colors.red, fontSize: 12)),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),

                // TAB 2: LISTED (Admin-approved & LIVE on User AstroMall)
                listed.isEmpty
                    ? Center(
                        child: Text(
                          AppStrings.t(context, 'no_data_available'),
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w500,
                            color: Color(0xFF334155),
                          ),
                        ),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.all(14),
                        itemCount: listed.length,
                        itemBuilder: (_, idx) {
                          final p = listed[idx];
                          return Card(
                            margin: const EdgeInsets.only(bottom: 12),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: Padding(
                              padding: const EdgeInsets.all(14),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                            horizontal: 8, vertical: 3),
                                        decoration: BoxDecoration(
                                          color: p.isActive
                                              ? const Color(0xFFDCFCE7)
                                              : Colors.grey.shade200,
                                          borderRadius: BorderRadius.circular(8),
                                        ),
                                        child: Text(
                                          p.isActive
                                              ? 'APPROVED • LIVE'
                                              : 'PAUSED BY ADMIN',
                                          style: TextStyle(
                                            color: p.isActive
                                                ? const Color(0xFF15803D)
                                                : Colors.grey.shade700,
                                            fontSize: 10.5,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                      ),
                                      Text(
                                        '₹${p.priceInr.toStringAsFixed(0)}',
                                        style: const TextStyle(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 16,
                                          color: Color(0xFF16A34A),
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    p.name,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 15,
                                    ),
                                  ),
                                  const SizedBox(height: 3),
                                  Text(
                                    '${p.category} • ${p.badgeTag}',
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: Colors.grey.shade600,
                                    ),
                                  ),
                                  const SizedBox(height: 5),
                                  Text(p.benefit,
                                      style: const TextStyle(fontSize: 12.5)),
                                  const SizedBox(height: 10),
                                  Align(
                                    alignment: Alignment.centerRight,
                                    child: OutlinedButton(
                                      onPressed: () {
                                        appState.addSuggestedRemedy(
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
                                        ScaffoldMessenger.of(context).showSnackBar(
                                          SnackBar(
                                            content: Text(
                                                '"${p.name}" suggested as remedy!'),
                                          ),
                                        );
                                      },
                                      style: OutlinedButton.styleFrom(
                                        side: const BorderSide(color: _kMallRose),
                                      ),
                                      child: const Text('Suggest Remedy',
                                          style: TextStyle(fontSize: 12)),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
              ],
            ),
          ),

          // Bottom Pinned Button: "+ Add New Listings"
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 14),
              child: SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: () {
                    showAddAstromallProductSheet(
                      context,
                      listedByRole: 'Astrologer',
                      listedByName: widget.astrologer.name,
                      listedByAstroId: widget.astrologer.id,
                    );
                    _tabCtrl.animateTo(0); // Switch to Requests tab to see new pending request
                  },
                  icon: const Icon(Icons.add, size: 22),
                  label: Text(
                    AppStrings.t(context, 'add_new_listings'),
                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 16,
                    ),
                  ),
                  style: FilledButton.styleFrom(
                    backgroundColor: _kMallRose,
                    foregroundColor: const Color(0xFF0F172A),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ==============================================================================
// CUSTOMER SCREEN: ASTROMALL MARKETPLACE (Shows ONLY Admin-Approved & Active Items)
// ==============================================================================
class AstromallMarketScreen extends StatefulWidget {
  final VoidCallback onOpenWallet;

  const AstromallMarketScreen({super.key, required this.onOpenWallet});

  @override
  State<AstromallMarketScreen> createState() => _AstromallMarketScreenState();
}

class _AstromallMarketScreenState extends State<AstromallMarketScreen> {
  String _selectedCategory = 'All';
  String _searchQuery = '';

  static const _categories = [
    'All',
    'Bracelets',
    'E-Pooja',
    'Gemstone',
    'Rudraksha',
    'Vastu',
    'Yantra',
  ];

  void _confirmPurchase(BuildContext context, AstromallProduct product) {
    final appState = AppStateScope.of(context);
    if (appState.walletBalance < product.priceInr) {
      showDialog(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Text('Insufficient Wallet Balance'),
          content: Text(
            '${product.name} costs ₹${product.priceInr.toStringAsFixed(0)}, while your wallet balance is ₹${appState.walletBalance.toStringAsFixed(0)}. Recharge your wallet to order.',
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
            FilledButton(
              onPressed: () {
                Navigator.pop(ctx);
                widget.onOpenWallet();
              },
              child: const Text('Recharge Wallet'),
            ),
          ],
        ),
      );
      return;
    }

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Confirm AstroMall Order'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(product.name, style: const TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 6),
            Text('Seller: ${product.listedByName} (${product.listedByRole})'),
            Text('Amount: ₹${product.priceInr.toStringAsFixed(0)} (from Wallet)'),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          FilledButton(
            onPressed: () {
              final ok = appState.purchaseAstromallProduct(product: product);
              Navigator.pop(ctx);
              if (ok) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                        'Order placed for ${product.name}! Synced with Astrologer & Wallet.'),
                    backgroundColor: Colors.green,
                  ),
                );
              }
            },
            style: FilledButton.styleFrom(backgroundColor: Colors.green),
            child: const Text('Pay & Order'),
          ),
        ],
      ),
    );
  }

  void _openMyOrdersSheet(BuildContext context, AppState appState) {
    final orders = appState.astromallOrders;
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => ListView(
        padding: const EdgeInsets.all(16),
        shrinkWrap: true,
        children: [
          Text(
            '${AppStrings.t(context, "my_orders")} (${orders.length})',
            style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 10),
          if (orders.isEmpty)
            const Padding(
              padding: EdgeInsets.all(20),
              child: Text('No AstroMall orders placed yet.'),
            )
          else
            ...orders.map(
              (o) => Card(
                margin: const EdgeInsets.only(bottom: 8),
                child: ListTile(
                  leading: const CircleAvatar(
                    backgroundColor: Color(0xFFFFF8E1),
                    child: Icon(Icons.shopping_bag, color: Color(0xFFB8860B), size: 18),
                  ),
                  title: Text(o.productName,
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13.5)),
                  subtitle: Text(
                    'Order #${o.orderId} • Qty ${o.quantity}\n${o.orderedAtLabel}',
                    style: const TextStyle(fontSize: 11.5),
                  ),
                  isThreeLine: true,
                  trailing: Chip(
                    label: Text(o.status,
                        style: const TextStyle(fontSize: 10.5, color: Colors.green)),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  IconData _categoryIcon(String cat) {
    return switch (cat) {
      'Bracelets' => Icons.auto_awesome,
      'E-Pooja' => Icons.local_fire_department,
      'Gemstone' => Icons.diamond_outlined,
      'Rudraksha' => Icons.spa_outlined,
      'Vastu' => Icons.home_work_outlined,
      _ => Icons.stars_outlined,
    };
  }

  @override
  Widget build(BuildContext context) {
    final appState = AppStateScope.of(context);
    final products = appState.activeAstromallProducts.where((p) {
      final matchesCat =
          _selectedCategory == 'All' || p.category == _selectedCategory;
      final q = _searchQuery.toLowerCase();
      final matchesQ = q.isEmpty ||
          p.name.toLowerCase().contains(q) ||
          p.category.toLowerCase().contains(q) ||
          p.listedByName.toLowerCase().contains(q);
      return matchesCat && matchesQ;
    }).toList();

    return Column(
      children: [
        Container(
          width: double.infinity,
          margin: const EdgeInsets.fromLTRB(16, 12, 16, 6),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFF0F172A), Color(0xFF2B2D5C)],
            ),
            borderRadius: BorderRadius.circular(14),
          ),
          child: Row(
            children: [
              const Icon(Icons.storefront, color: Color(0xFFF4C44E), size: 32),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Astro With You ${AppStrings.t(context, "astromall")}',
                      style: const TextStyle(
                        color: Color(0xFFF4C44E),
                        fontWeight: FontWeight.bold,
                        fontSize: 15,
                      ),
                    ),
                    const SizedBox(height: 2),
                    const Text(
                      'Admin-verified Bracelets, Gemstones & Live E-Poojas by Official Store & Astrologers.',
                      style: TextStyle(color: Colors.white70, fontSize: 11.5),
                    ),
                  ],
                ),
              ),
              OutlinedButton(
                onPressed: () => _openMyOrdersSheet(context, appState),
                style: OutlinedButton.styleFrom(
                  foregroundColor: const Color(0xFFF4C44E),
                  side: const BorderSide(color: Color(0xFFF4C44E)),
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                ),
                child: Text(
                  AppStrings.t(context, 'my_orders'),
                  style: const TextStyle(fontSize: 11),
                ),
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 6, 16, 6),
          child: TextField(
            onChanged: (v) => setState(() => _searchQuery = v),
            decoration: InputDecoration(
              hintText: 'Search Bracelets, Gemstones, E-Pooja, Astrologer...',
              prefixIcon: const Icon(Icons.search),
              filled: true,
              contentPadding: const EdgeInsets.symmetric(vertical: 0, horizontal: 14),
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
          child: products.isEmpty
              ? const Center(child: Text('No products found in this category.'))
              : ListView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 20),
                  itemCount: products.length,
                  itemBuilder: (_, idx) {
                    final p = products[idx];
                    final isAstroListing = p.listedByRole == 'Astrologer';
                    return Card(
                      margin: const EdgeInsets.only(bottom: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(14),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              width: 72,
                              height: 78,
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  colors: isAstroListing
                                      ? const [Color(0xFF4C1D95), Color(0xFF7C3AED)]
                                      : const [Color(0xFF1E293B), Color(0xFF475569)],
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                ),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(_categoryIcon(p.category),
                                      color: const Color(0xFFF4C44E), size: 28),
                                  const SizedBox(height: 4),
                                  Text(
                                    p.category,
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 9.5,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Wrap(
                                    spacing: 6,
                                    runSpacing: 4,
                                    children: [
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                            horizontal: 7, vertical: 2),
                                        decoration: BoxDecoration(
                                          color: isAstroListing
                                              ? const Color(0xFFF3E8FF)
                                              : const Color(0xFFFFF8E1),
                                          borderRadius: BorderRadius.circular(6),
                                        ),
                                        child: Text(
                                          isAstroListing
                                              ? 'Listed by ${p.listedByName}'
                                              : 'Official Store',
                                          style: TextStyle(
                                            fontSize: 10,
                                            fontWeight: FontWeight.bold,
                                            color: isAstroListing
                                                ? const Color(0xFF6B21A8)
                                                : const Color(0xFF92400E),
                                          ),
                                        ),
                                      ),
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                            horizontal: 7, vertical: 2),
                                        decoration: BoxDecoration(
                                          color: const Color(0xFFDCFCE7),
                                          borderRadius: BorderRadius.circular(6),
                                        ),
                                        child: Text(
                                          p.badgeTag,
                                          style: const TextStyle(
                                            fontSize: 10,
                                            fontWeight: FontWeight.bold,
                                            color: Color(0xFF15803D),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 5),
                                  Text(
                                    p.name,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 14.5,
                                    ),
                                  ),
                                  const SizedBox(height: 3),
                                  Text(
                                    p.benefit,
                                    style: TextStyle(
                                        fontSize: 12, color: Colors.grey.shade700),
                                  ),
                                  const SizedBox(height: 10),
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text(
                                        '₹${p.priceInr.toStringAsFixed(0)}',
                                        style: const TextStyle(
                                          fontSize: 17,
                                          fontWeight: FontWeight.bold,
                                          color: Color(0xFF16A34A),
                                        ),
                                      ),
                                      FilledButton(
                                        onPressed: () => _confirmPurchase(context, p),
                                        style: FilledButton.styleFrom(
                                          backgroundColor: const Color(0xFF0F172A),
                                          foregroundColor: const Color(0xFFF4C44E),
                                          padding: const EdgeInsets.symmetric(
                                              horizontal: 16, vertical: 8),
                                        ),
                                        child: Text(
                                          AppStrings.t(context, 'buy_now'),
                                          style: const TextStyle(
                                              fontWeight: FontWeight.bold, fontSize: 12.5),
                                        ),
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
