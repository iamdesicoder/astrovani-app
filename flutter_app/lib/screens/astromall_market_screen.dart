import 'package:flutter/material.dart';
import '../l10n/app_strings.dart';
import '../models/models.dart';
import '../state/app_state.dart';

/// Shared modal sheet allowing BOTH Admins and Astrologers to list items on AstroMall
void showAddAstromallProductSheet(
  BuildContext context, {
  required String listedByRole, // 'Admin' or 'Astrologer'
  required String listedByName,
  String? listedByAstroId,
}) {
  final nameCtrl = TextEditingController();
  final priceCtrl = TextEditingController(text: '799');
  final benefitCtrl = TextEditingController();
  final tagCtrl = TextEditingController(
    text: listedByRole == 'Admin' ? 'Official' : 'Astrologer Energized',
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
              listedByRole == 'Admin'
                  ? 'Add Official AstroMall Product'
                  : 'List Product / E-Pooja on AstroMall',
              style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 4),
            Text(
              'Will appear immediately in the User AstroMall Marketplace as listed by $listedByName.',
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
                AppStateScope.of(context).addAstromallProduct(
                  AstromallProduct(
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
                    isActive: true,
                    badgeTag:
                        tagCtrl.text.trim().isEmpty ? 'Verified' : tagCtrl.text.trim(),
                  ),
                );
                Navigator.pop(ctx);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                        '"${nameCtrl.text.trim()}" is now LIVE on User AstroMall!'),
                    backgroundColor: Colors.green,
                  ),
                );
              },
              icon: const Icon(Icons.storefront),
              label: const Text('Publish to AstroMall'),
              style: FilledButton.styleFrom(
                backgroundColor: const Color(0xFF0F172A),
                foregroundColor: const Color(0xFFF4C44E),
                padding: const EdgeInsets.symmetric(vertical: 13),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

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
        // Hero Banner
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
                      'Energized Bracelets, Gemstones & Live E-Poojas by Official Store & Verified Astrologers.',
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

        // Search Bar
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

        // Category Chips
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

        // Product Cards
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
