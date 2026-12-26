import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import '../l10n/app_strings.dart';
import '../models/models.dart';
import '../state/app_state.dart';

const Color _kBrandNavy = Color(0xFF0F172A);
const Color _kBrandGold = Color(0xFFE5B23E);
const Color _kBrandGoldBright = Color(0xFFF4C44E);

/// Shared full-screen zoomable product image viewer
void showProductImageViewer(BuildContext context, String title, String? path) {
  final hasFile = !kIsWeb && path != null && File(path).existsSync();
  showDialog(
    context: context,
    builder: (ctx) => Dialog(
      backgroundColor: _kBrandNavy,
      insetPadding: const EdgeInsets.all(16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          AppBar(
            backgroundColor: _kBrandNavy,
            foregroundColor: Colors.white,
            automaticallyImplyLeading: false,
            title: Text(title,
                style: const TextStyle(fontSize: 15),
                overflow: TextOverflow.ellipsis),
            actions: [
              IconButton(
                icon: const Icon(Icons.close),
                onPressed: () => Navigator.pop(ctx),
              ),
            ],
          ),
          SizedBox(
            height: 340,
            width: double.infinity,
            child: hasFile
                ? InteractiveViewer(
                    minScale: 0.8,
                    maxScale: 4.0,
                    child: Image.file(File(path), fit: BoxFit.contain),
                  )
                : const Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.auto_awesome,
                            color: _kBrandGoldBright, size: 64),
                        SizedBox(height: 8),
                        Text(
                          'Official AstroMall Product Visual',
                          style: TextStyle(color: Colors.white70),
                        ),
                      ],
                    ),
                  ),
          ),
          const SizedBox(height: 10),
        ],
      ),
    ),
  );
}

/// Shared modal sheet:
/// - Admin -> publishes immediately to User AstroMall (approved)
/// - Astrologer -> requests listing with Images, Price, Stock & Details (pending Admin approval + Commission setup)
void showAddAstromallProductSheet(
  BuildContext context, {
  required String listedByRole, // 'Admin' or 'Astrologer'
  required String listedByName,
  String? listedByAstroId,
}) {
  final isAdmin = listedByRole == 'Admin';
  final nameCtrl = TextEditingController();
  final priceCtrl = TextEditingController(text: '799');
  final stockCtrl = TextEditingController(text: '25');
  final benefitCtrl = TextEditingController();
  final tagCtrl = TextEditingController(
    text: isAdmin ? 'Official' : 'Astrologer Energized',
  );
  String category = 'Bracelets';
  final List<String> pickedImagePaths = [];
  final ImagePicker picker = ImagePicker();

  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, setSheetState) {
        Future<void> pickFromGallery() async {
          try {
            final imgs = await picker.pickMultiImage(
              maxWidth: 1080,
              imageQuality: 85,
            );
            if (imgs.isEmpty) return;
            setSheetState(() {
              for (final img in imgs) {
                if (pickedImagePaths.length < 4) {
                  pickedImagePaths.add(img.path);
                }
              }
            });
          } catch (_) {
            final single = await picker.pickImage(
              source: ImageSource.gallery,
              maxWidth: 1080,
              imageQuality: 85,
            );
            if (single != null) {
              setSheetState(() {
                if (pickedImagePaths.length < 4) {
                  pickedImagePaths.add(single.path);
                }
              });
            }
          }
        }

        Future<void> captureFromCamera() async {
          try {
            final img = await picker.pickImage(
              source: ImageSource.camera,
              maxWidth: 1080,
              imageQuality: 85,
            );
            if (img == null) return;
            setSheetState(() {
              if (pickedImagePaths.length < 4) {
                pickedImagePaths.add(img.path);
              }
            });
          } catch (_) {}
        }

        return Padding(
          padding: EdgeInsets.fromLTRB(
            16,
            16,
            16,
            MediaQuery.of(ctx).viewInsets.bottom + 20,
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  isAdmin
                      ? 'Add Official AstroMall Product'
                      : 'Request New Marketplace Listing',
                  style: const TextStyle(
                      fontSize: 17, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 4),
                Text(
                  isAdmin
                      ? 'Published directly to the User AstroMall Marketplace as $listedByName.'
                      : 'Upload product photos, price & details. Admin will review images, set commission %, and approve before it goes live to Users.',
                  style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
                ),
                const SizedBox(height: 12),

                // Product Images Section (Gallery + Camera)
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF8FAFC),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.grey.shade300),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Product Images (${pickedImagePaths.length}/4) *',
                            style: const TextStyle(
                                fontWeight: FontWeight.bold, fontSize: 12.5),
                          ),
                          Row(
                            children: [
                              TextButton.icon(
                                onPressed: pickFromGallery,
                                icon: const Icon(Icons.photo_library_outlined,
                                    size: 16),
                                label: const Text('Gallery',
                                    style: TextStyle(fontSize: 12)),
                              ),
                              TextButton.icon(
                                onPressed: captureFromCamera,
                                icon: const Icon(Icons.camera_alt_outlined,
                                    size: 16),
                                label: const Text('Camera',
                                    style: TextStyle(fontSize: 12)),
                              ),
                            ],
                          ),
                        ],
                      ),
                      if (pickedImagePaths.isEmpty)
                        Text(
                          'Add clear photos of the item/certificate for Admin verification.',
                          style: TextStyle(
                              fontSize: 11.5, color: Colors.grey.shade600),
                        )
                      else
                        SizedBox(
                          height: 74,
                          child: ListView.separated(
                            scrollDirection: Axis.horizontal,
                            itemCount: pickedImagePaths.length,
                            separatorBuilder: (_, __) =>
                                const SizedBox(width: 8),
                            itemBuilder: (_, idx) {
                              final p = pickedImagePaths[idx];
                              return Stack(
                                children: [
                                  ClipRRect(
                                    borderRadius: BorderRadius.circular(10),
                                    child: (!kIsWeb && File(p).existsSync())
                                        ? Image.file(File(p),
                                            width: 72,
                                            height: 72,
                                            fit: BoxFit.cover)
                                        : Container(
                                            width: 72,
                                            height: 72,
                                            color: _kBrandNavy,
                                            child: const Icon(Icons.image,
                                                color: _kBrandGoldBright),
                                          ),
                                  ),
                                  Positioned(
                                    top: 2,
                                    right: 2,
                                    child: GestureDetector(
                                      onTap: () => setSheetState(
                                          () => pickedImagePaths.removeAt(idx)),
                                      child: const CircleAvatar(
                                        radius: 10,
                                        backgroundColor: Colors.black87,
                                        child: Icon(Icons.close,
                                            size: 12, color: Colors.white),
                                      ),
                                    ),
                                  ),
                                ],
                              );
                            },
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 10),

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
                      flex: 3,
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
                        ]
                            .map((c) =>
                                DropdownMenuItem(value: c, child: Text(c)))
                            .toList(),
                        onChanged: (v) {
                          if (v != null) setSheetState(() => category = v);
                        },
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      flex: 2,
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
                    const SizedBox(width: 8),
                    Expanded(
                      flex: 2,
                      child: TextField(
                        controller: stockCtrl,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          labelText: 'Stock Qty',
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
                    labelText: 'Product Description, Benefits & Ritual Details *',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 14),
                FilledButton.icon(
                  onPressed: () {
                    if (nameCtrl.text.trim().isEmpty) return;
                    final price = double.tryParse(priceCtrl.text.trim()) ?? 699;
                    final stock = int.tryParse(stockCtrl.text.trim()) ?? 20;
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
                      badgeTag: tagCtrl.text.trim().isEmpty
                          ? 'Verified'
                          : tagCtrl.text.trim(),
                      approvalStatus: isAdmin
                          ? ListingApprovalStatus.approved
                          : ListingApprovalStatus.pending,
                      requestedAt: DateTime.now(),
                      imagePaths: List<String>.from(pickedImagePaths),
                      stockQuantity: stock,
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
                              : 'Listing request for "${product.name}" submitted — awaiting Admin approval & commission setup.',
                        ),
                        backgroundColor:
                            isAdmin ? Colors.green : Colors.orange.shade800,
                      ),
                    );
                  },
                  icon: Icon(isAdmin ? Icons.storefront : Icons.send_outlined),
                  label: Text(
                    isAdmin
                        ? 'Publish to AstroMall'
                        : 'Submit Listing Request to Admin',
                  ),
                  style: FilledButton.styleFrom(
                    backgroundColor: _kBrandNavy,
                    foregroundColor: _kBrandGoldBright,
                    padding: const EdgeInsets.symmetric(vertical: 13),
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

  Widget _thumb(AstromallProduct p) {
    final path = p.imagePaths.isNotEmpty ? p.imagePaths.first : null;
    final hasFile = !kIsWeb && path != null && File(path).existsSync();
    return GestureDetector(
      onTap: () => showProductImageViewer(context, p.name, path),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(10),
        child: hasFile
            ? Image.file(File(path), width: 62, height: 62, fit: BoxFit.cover)
            : Container(
                width: 62,
                height: 62,
                color: _kBrandNavy,
                child: const Icon(Icons.auto_awesome,
                    color: _kBrandGoldBright, size: 26),
              ),
      ),
    );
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
        backgroundColor: _kBrandNavy,
        foregroundColor: Colors.white,
        elevation: 0,
        title: Text(
          AppStrings.t(context, 'my_astromall_listings'),
          style: const TextStyle(
            fontWeight: FontWeight.w600,
            fontSize: 18,
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.search, color: _kBrandGoldBright, size: 24),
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

          // 2-Tab Bar: Requests | Listed (Brand Gold Indicator)
          Material(
            color: Theme.of(context).cardColor,
            child: TabBar(
              controller: _tabCtrl,
              labelColor: Theme.of(context).brightness == Brightness.dark
                  ? _kBrandGoldBright
                  : _kBrandNavy,
              unselectedLabelColor: Colors.grey.shade600,
              indicatorColor: _kBrandGold,
              indicatorWeight: 3.0,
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
                            color: Color(0xFF64748B),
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
                                          color:
                                              badgeColor.withValues(alpha: 0.12),
                                          borderRadius:
                                              BorderRadius.circular(8),
                                        ),
                                        child: Text(
                                          isRejected
                                              ? 'DECLINED BY ADMIN'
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
                                  const SizedBox(height: 10),
                                  Row(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      _thumb(p),
                                      const SizedBox(width: 12),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              p.name,
                                              style: const TextStyle(
                                                fontWeight: FontWeight.bold,
                                                fontSize: 15,
                                              ),
                                            ),
                                            const SizedBox(height: 3),
                                            Text(
                                              '${p.category} • Stock: ${p.stockQuantity} • ${p.imagePaths.length} photo(s)',
                                              style: TextStyle(
                                                fontSize: 12,
                                                color: Colors.grey.shade600,
                                              ),
                                            ),
                                            const SizedBox(height: 4),
                                            Text(p.benefit,
                                                style: const TextStyle(
                                                    fontSize: 12.5)),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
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

                // TAB 2: LISTED (Admin-approved & LIVE on User AstroMall with Commission Info)
                listed.isEmpty
                    ? Center(
                        child: Text(
                          AppStrings.t(context, 'no_data_available'),
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w500,
                            color: Color(0xFF64748B),
                          ),
                        ),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.all(14),
                        itemCount: listed.length,
                        itemBuilder: (_, idx) {
                          final p = listed[idx];
                          final netShare = p.priceInr *
                              (1 - p.adminCommissionPercent / 100);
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
                                          borderRadius:
                                              BorderRadius.circular(8),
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
                                  const SizedBox(height: 10),
                                  Row(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      _thumb(p),
                                      const SizedBox(width: 12),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              p.name,
                                              style: const TextStyle(
                                                fontWeight: FontWeight.bold,
                                                fontSize: 15,
                                              ),
                                            ),
                                            const SizedBox(height: 3),
                                            Text(
                                              '${p.category} • Admin Commission: ${p.adminCommissionPercent.toStringAsFixed(0)}% • Your Net: ₹${netShare.toStringAsFixed(0)}',
                                              style: const TextStyle(
                                                fontSize: 11.5,
                                                color: Color(0xFF92400E),
                                                fontWeight: FontWeight.w600,
                                              ),
                                            ),
                                            const SizedBox(height: 4),
                                            Text(p.benefit,
                                                style: const TextStyle(
                                                    fontSize: 12.5)),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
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
                                            astrologerName:
                                                widget.astrologer.name,
                                            remedyTitle: p.name,
                                            category: p.category,
                                            details: p.benefit,
                                            priceInr: p.priceInr,
                                            isBooked: false,
                                            createdAt: DateTime.now(),
                                          ),
                                        );
                                        ScaffoldMessenger.of(context)
                                            .showSnackBar(
                                          SnackBar(
                                            content: Text(
                                                '"${p.name}" suggested as remedy!'),
                                          ),
                                        );
                                      },
                                      style: OutlinedButton.styleFrom(
                                        side:
                                            const BorderSide(color: _kBrandGold),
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

          // Bottom Pinned Button: "+ Add New Listings" (Brand Navy & Gold)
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
                    _tabCtrl.animateTo(0);
                  },
                  icon: const Icon(Icons.add, size: 22),
                  label: Text(
                    AppStrings.t(context, 'add_new_listings'),
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 15.5,
                    ),
                  ),
                  style: FilledButton.styleFrom(
                    backgroundColor: _kBrandNavy,
                    foregroundColor: _kBrandGoldBright,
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
            TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text('Cancel')),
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
            Text(product.name,
                style: const TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 6),
            Text('Seller: ${product.listedByName} (${product.listedByRole})'),
            Text(
                'Amount: ₹${product.priceInr.toStringAsFixed(0)} (from Wallet)'),
          ],
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          FilledButton(
            onPressed: () {
              final ok = appState.purchaseAstromallProduct(product: product);
              Navigator.pop(ctx);
              if (ok) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                        'Order placed for ${product.name}! Synced with Wallet & Orders.'),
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
                    child: Icon(Icons.shopping_bag,
                        color: Color(0xFFB8860B), size: 18),
                  ),
                  title: Text(o.productName,
                      style: const TextStyle(
                          fontWeight: FontWeight.bold, fontSize: 13.5)),
                  subtitle: Text(
                    'Order #${o.orderId} • Qty ${o.quantity}\n${o.orderedAtLabel}',
                    style: const TextStyle(fontSize: 11.5),
                  ),
                  isThreeLine: true,
                  trailing: Chip(
                    label: Text(o.status,
                        style: const TextStyle(
                            fontSize: 10.5, color: Colors.green)),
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
              const Icon(Icons.storefront,
                  color: _kBrandGoldBright, size: 32),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Astro With You ${AppStrings.t(context, "astromall")}',
                      style: const TextStyle(
                        color: _kBrandGoldBright,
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
                  foregroundColor: _kBrandGoldBright,
                  side: const BorderSide(color: _kBrandGoldBright),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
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
              contentPadding:
                  const EdgeInsets.symmetric(vertical: 0, horizontal: 14),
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
                selectedColor: _kBrandGold,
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
                    final imgPath =
                        p.imagePaths.isNotEmpty ? p.imagePaths.first : null;
                    final hasImg = !kIsWeb &&
                        imgPath != null &&
                        File(imgPath).existsSync();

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
                            GestureDetector(
                              onTap: () => showProductImageViewer(
                                  context, p.name, imgPath),
                              child: hasImg
                                  ? ClipRRect(
                                      borderRadius: BorderRadius.circular(12),
                                      child: Image.file(
                                        File(imgPath),
                                        width: 74,
                                        height: 80,
                                        fit: BoxFit.cover,
                                      ),
                                    )
                                  : Container(
                                      width: 74,
                                      height: 80,
                                      decoration: BoxDecoration(
                                        gradient: LinearGradient(
                                          colors: isAstroListing
                                              ? const [
                                                  Color(0xFF1E2952),
                                                  Color(0xFF334155)
                                                ]
                                              : const [
                                                  Color(0xFF0F172A),
                                                  Color(0xFF334155)
                                                ],
                                          begin: Alignment.topLeft,
                                          end: Alignment.bottomRight,
                                        ),
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      child: Column(
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        children: [
                                          Icon(_categoryIcon(p.category),
                                              color: _kBrandGoldBright,
                                              size: 28),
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
                                          color: const Color(0xFFFFF8E1),
                                          borderRadius:
                                              BorderRadius.circular(6),
                                        ),
                                        child: Text(
                                          isAstroListing
                                              ? 'By ${p.listedByName}'
                                              : 'Official Store',
                                          style: const TextStyle(
                                            fontSize: 10,
                                            fontWeight: FontWeight.bold,
                                            color: Color(0xFF92400E),
                                          ),
                                        ),
                                      ),
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                            horizontal: 7, vertical: 2),
                                        decoration: BoxDecoration(
                                          color: const Color(0xFFDCFCE7),
                                          borderRadius:
                                              BorderRadius.circular(6),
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
                                        fontSize: 12,
                                        color: Colors.grey.shade700),
                                  ),
                                  const SizedBox(height: 10),
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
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
                                        onPressed: () =>
                                            _confirmPurchase(context, p),
                                        style: FilledButton.styleFrom(
                                          backgroundColor: _kBrandNavy,
                                          foregroundColor: _kBrandGoldBright,
                                          padding: const EdgeInsets.symmetric(
                                              horizontal: 16, vertical: 8),
                                        ),
                                        child: Text(
                                          AppStrings.t(context, 'buy_now'),
                                          style: const TextStyle(
                                              fontWeight: FontWeight.bold,
                                              fontSize: 12.5),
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
