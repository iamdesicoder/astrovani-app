import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/models.dart';
import '../l10n/app_strings.dart';
import '../state/app_state.dart';
import 'astromall_market_screen.dart';

class AdminShell extends StatefulWidget {
  const AdminShell({super.key});

  @override
  State<AdminShell> createState() => _AdminShellState();
}

class _AdminShellState extends State<AdminShell> {
  int _tabIdx = 0;

  @override
  Widget build(BuildContext context) {
    final appState = AppStateScope.of(context);

    final tabs = [
      _buildKycQueueTab(context, appState),
      _buildAstrologersTab(context, appState),
      _buildAstromallAdminTab(context, appState),
      _buildFinanceTab(context, appState),
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Astro With You Admin Panel',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            Text('KYC • Rates • AstroMall • Payouts',
                style: TextStyle(fontSize: 11, color: Color(0xFFF4B400))),
          ],
        ),
        actions: [
          IconButton(
            onPressed: () => AppStrings.showLanguagePicker(context),
            icon: const Icon(Icons.translate_outlined),
            tooltip: AppStrings.t(context, 'select_language'),
          ),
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
        destinations: [
          NavigationDestination(
            icon: Badge(
              isLabelVisible: appState.pendingKycCount > 0,
              label: Text('${appState.pendingKycCount}'),
              child: const Icon(Icons.fact_check_outlined),
            ),
            selectedIcon: const Icon(Icons.fact_check),
            label: AppStrings.t(context, 'kyc_queue'),
          ),
          NavigationDestination(
            icon: const Icon(Icons.groups_outlined),
            selectedIcon: const Icon(Icons.groups),
            label: AppStrings.t(context, 'astrologers'),
          ),
          NavigationDestination(
            icon: Badge(
              isLabelVisible: appState.pendingAstromallRequestCount > 0,
              label: Text('${appState.pendingAstromallRequestCount}'),
              child: const Icon(Icons.storefront_outlined),
            ),
            selectedIcon: const Icon(Icons.storefront),
            label: AppStrings.t(context, 'astromall'),
          ),
          NavigationDestination(
            icon: const Icon(Icons.account_balance_outlined),
            selectedIcon: const Icon(Icons.account_balance),
            label: AppStrings.t(context, 'finance'),
          ),
        ],
      ),
    );
  }

  // --- TAB 1: ASTROLOGER KYC & DOCUMENT VERIFICATION QUEUE ---
  Widget _buildKycQueueTab(BuildContext context, AppState appState) {
    final apps = appState.kycApplications;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Row(
          children: [
            _kpiCard('Pending KYC', '${appState.pendingKycCount}', Colors.orange),
            const SizedBox(width: 10),
            _kpiCard('Verified Astro', '${appState.astrologers.length}', Colors.green),
            const SizedBox(width: 10),
            _kpiCard(
              'Pending Payouts',
              '${appState.payoutRequests.where((p) => p.status == 'Pending').length}',
              Colors.indigo,
            ),
          ],
        ),
        const SizedBox(height: 18),
        const Text(
          'Astrologer KYC & Document Applications',
          style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        if (apps.isEmpty)
          const Card(
            child: Padding(
              padding: EdgeInsets.all(20),
              child: Text('No KYC applications submitted yet.'),
            ),
          )
        else
          ...apps.map((app) => _kycApplicationCard(context, appState, app)),
      ],
    );
  }

  Widget _kycApplicationCard(
    BuildContext context,
    AppState appState,
    AstrologerKycApplication app,
  ) {
    final statusColor = app.status == KycStatus.approved
        ? Colors.green
        : app.status == KycStatus.rejected
            ? Colors.red
            : Colors.orange;

    return Card(
      margin: const EdgeInsets.only(bottom: 14),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      child: Padding(
        padding: const EdgeInsets.all(15),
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
                        app.fullName,
                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                      ),
                      Text(
                        '${app.email} • ${app.phone}',
                        style: TextStyle(fontSize: 11.5, color: Colors.grey.shade600),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: statusColor.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    app.status.name.toUpperCase(),
                    style: TextStyle(
                      color: statusColor,
                      fontWeight: FontWeight.bold,
                      fontSize: 11,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              '${app.specialties.join(', ')} • ${app.languages.join(', ')} • ${app.experienceYears} yrs exp',
              style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w500),
            ),
            const Divider(height: 18),
            _infoLine('Govt ID (Masked)', app.maskedGovtId),
            _infoLine('PAN Number', app.panNumber),
            _infoLine('Bank / IFSC', '${app.bankAccountNumber} (${app.ifscCode})'),
            if (app.upiId.isNotEmpty) _infoLine('UPI ID', app.upiId),
            _infoLine('Requested Rate', '₹${app.requestedRatePerMin.toStringAsFixed(0)} / min'),
            const SizedBox(height: 10),

            // Side-by-Side Comparison: Uploaded Profile Picture vs Live Captured Photo
            Row(
              children: [
                Expanded(
                  child: _adminPhotoBox(
                    title: 'Profile Pic (Uploaded)',
                    doc: app.profilePhoto,
                    badgeText: 'UPLOAD',
                    badgeColor: Colors.blueGrey,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _adminPhotoBox(
                    title: 'Live KYC Photo',
                    doc: app.livePhoto,
                    badgeText: 'LIVE CAPTURED',
                    badgeColor: Colors.green,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),

            // Submitted Verification Documents
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: Colors.grey.shade100,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Submitted KYC Documents (${app.documents.length})',
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12.5),
                  ),
                  const SizedBox(height: 6),
                  ...app.documents.map(
                    (d) => Padding(
                      padding: const EdgeInsets.symmetric(vertical: 2),
                      child: Row(
                        children: [
                          const Icon(Icons.verified_outlined, size: 15, color: Colors.green),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              '${d.docType}: ${d.fileName} (${d.readableSize})',
                              style: const TextStyle(fontSize: 11.5),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),

            if (app.adminRemarks.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(
                'Admin Remarks: ${app.adminRemarks}',
                style: TextStyle(fontSize: 12, color: Colors.grey.shade700),
              ),
            ],

            if (app.status == KycStatus.pending) ...[
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => _openRejectDialog(context, appState, app),
                      icon: const Icon(Icons.close, size: 18),
                      label: const Text('Reject'),
                      style: OutlinedButton.styleFrom(foregroundColor: Colors.red),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: FilledButton.icon(
                      onPressed: () => _openApproveDialog(context, appState, app),
                      icon: const Icon(Icons.check, size: 18),
                      label: const Text('Approve & Publish'),
                      style: FilledButton.styleFrom(backgroundColor: Colors.green),
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }

  void _openApproveDialog(
    BuildContext context,
    AppState appState,
    AstrologerKycApplication app,
  ) {
    final rateCtrl =
        TextEditingController(text: app.requestedRatePerMin.toStringAsFixed(0));
    final commCtrl = TextEditingController(text: '40');

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Approve ${app.fullName}'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'Set the final per-minute rate & platform commission before publishing to the live User Marketplace:',
              style: TextStyle(fontSize: 12.5),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: rateCtrl,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Approved Chat Rate (₹ / min)',
                border: OutlineInputBorder(),
                isDense: true,
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: commCtrl,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Platform Commission (%)',
                border: OutlineInputBorder(),
                isDense: true,
              ),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          FilledButton(
            onPressed: () {
              final rate = double.tryParse(rateCtrl.text.trim()) ?? app.requestedRatePerMin;
              final comm = double.tryParse(commCtrl.text.trim()) ?? 40.0;
              appState.approveKycApplication(
                applicationId: app.id,
                approvedRatePerMin: rate,
                commissionPercent: comm,
              );
              Navigator.pop(ctx);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('${app.fullName} approved & published to Marketplace!'),
                  backgroundColor: Colors.green,
                ),
              );
            },
            style: FilledButton.styleFrom(backgroundColor: Colors.green),
            child: const Text('Confirm Approval'),
          ),
        ],
      ),
    );
  }

  void _openRejectDialog(
    BuildContext context,
    AppState appState,
    AstrologerKycApplication app,
  ) {
    final reasonCtrl = TextEditingController(
      text: 'PAN card or Astrology certificate scan is blurred. Please re-upload clearly.',
    );
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Reject ${app.fullName}'),
        content: TextField(
          controller: reasonCtrl,
          maxLines: 3,
          decoration: const InputDecoration(
            labelText: 'Rejection Reason (visible to astrologer)',
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          FilledButton(
            onPressed: () {
              appState.rejectKycApplication(
                applicationId: app.id,
                reason: reasonCtrl.text,
              );
              Navigator.pop(ctx);
            },
            style: FilledButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Reject KYC'),
          ),
        ],
      ),
    );
  }

  // --- TAB 2: LIVE ASTROLOGERS & RATE MANAGER ---
  Widget _buildAstrologersTab(BuildContext context, AppState appState) {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: appState.astrologers.length,
      itemBuilder: (_, idx) {
        final a = appState.astrologers[idx];
        return Card(
          margin: const EdgeInsets.only(bottom: 10),
          child: ListTile(
            leading: CircleAvatar(
              backgroundColor:
                  a.isSuspended ? Colors.grey : Color(a.accentColorValue),
              child: Text(a.avatarInitials, style: const TextStyle(color: Colors.white)),
            ),
            title: Text(
              a.name,
              style: TextStyle(
                fontWeight: FontWeight.bold,
                decoration: a.isSuspended ? TextDecoration.lineThrough : null,
              ),
            ),
            subtitle: Text(
              'Chat/Call ₹${a.ratePerMin.toStringAsFixed(0)}/m • PO@5: ${a.po5OfferEnabled ? "ON" : "OFF"} • ${a.effectiveStatus.name.toUpperCase()}',
              style: const TextStyle(fontSize: 12),
            ),
            trailing: Switch(
              value: !a.isSuspended,
              onChanged: (active) {
                appState.adminUpdateAstrologer(
                  astrologerId: a.id,
                  isSuspended: !active,
                );
              },
            ),
          ),
        );
      },
    );
  }


  // --- TAB 3: ASTROMALL CATALOG MANAGER (ADMIN DIRECT + ASTROLOGER APPROVAL QUEUE) ---
  Widget _buildAstromallAdminTab(BuildContext context, AppState appState) {
    final pendingReqs = appState.pendingAstromallRequests;
    final approvedProducts = appState.approvedAstromallProducts;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Card(
          color: const Color(0xFF0F172A),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('AstroMall Store Manager',
                          style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 15.5)),
                      SizedBox(height: 3),
                      Text(
                        'Add official products or approve/reject Astrologer listing requests.',
                        style: TextStyle(color: Colors.white70, fontSize: 11.5),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                FilledButton.icon(
                  onPressed: () => showAddAstromallProductSheet(
                    context,
                    listedByRole: 'Admin',
                    listedByName: 'Astro With You Official',
                  ),
                  icon: const Icon(Icons.add, size: 17),
                  label: Text(AppStrings.t(context, 'add_product')),
                  style: FilledButton.styleFrom(
                    backgroundColor: const Color(0xFFE5B23E),
                    foregroundColor: const Color(0xFF0F172A),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),

        // PENDING ASTROLOGER LISTING REQUESTS QUEUE
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Astrologer Listing Requests (${pendingReqs.length})',
              style: const TextStyle(fontSize: 16.5, fontWeight: FontWeight.bold),
            ),
            if (pendingReqs.isNotEmpty)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: Colors.orange.shade100,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  'Action Needed',
                  style: TextStyle(
                    color: Colors.orange.shade900,
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 8),
        if (pendingReqs.isEmpty)
          const Card(
            child: Padding(
              padding: EdgeInsets.all(16),
              child: Text('No pending Astrologer listing requests right now.'),
            ),
          )
        else
          ...pendingReqs.map(
            (p) => Card(
              margin: const EdgeInsets.only(bottom: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
                side: BorderSide(color: Colors.orange.shade300),
              ),
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: Colors.orange.shade50,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            'REQUESTED BY ${p.listedByName.toUpperCase()}',
                            style: TextStyle(
                              color: Colors.orange.shade900,
                              fontSize: 10.5,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        Text(
                          '₹${p.priceInr.toStringAsFixed(0)}',
                          style: const TextStyle(
                              fontWeight: FontWeight.bold, fontSize: 16),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(p.name,
                        style: const TextStyle(
                            fontWeight: FontWeight.bold, fontSize: 15)),
                    Text('${p.category} • ${p.badgeTag}',
                        style: TextStyle(
                            fontSize: 12, color: Colors.grey.shade600)),
                    const SizedBox(height: 4),
                    Text(p.benefit, style: const TextStyle(fontSize: 12.5)),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: () =>
                                _openRejectListingDialog(context, appState, p),
                            icon: const Icon(Icons.close, size: 17),
                            label: const Text('Reject'),
                            style: OutlinedButton.styleFrom(
                                foregroundColor: Colors.red),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: FilledButton.icon(
                            onPressed: () =>
                                _openApproveListingDialog(context, appState, p),
                            icon: const Icon(Icons.check, size: 17),
                            label: const Text('Approve & List'),
                            style: FilledButton.styleFrom(
                                backgroundColor: Colors.green),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),

        const SizedBox(height: 18),
        Text('Approved AstroMall Listings (${approvedProducts.length})',
            style: const TextStyle(fontSize: 16.5, fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        ...approvedProducts.map(
          (p) => Card(
            margin: const EdgeInsets.only(bottom: 10),
            child: ListTile(
              title: Text(
                p.name,
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                  decoration: p.isActive ? null : TextDecoration.lineThrough,
                ),
              ),
              subtitle: Text(
                '${p.category} • ₹${p.priceInr.toStringAsFixed(0)} • By ${p.listedByName} (${p.listedByRole})',
                style: const TextStyle(fontSize: 12),
              ),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Switch(
                    value: p.isActive,
                    onChanged: (_) => appState.toggleAstromallProductActive(p.id),
                  ),
                  IconButton(
                    icon: const Icon(Icons.delete_outline, color: Colors.red, size: 20),
                    onPressed: () => appState.deleteAstromallProduct(p.id),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  void _openApproveListingDialog(
    BuildContext context,
    AppState appState,
    AstromallProduct p,
  ) {
    final priceCtrl = TextEditingController(text: p.priceInr.toStringAsFixed(0));
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Approve "${p.name}"'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Requested by ${p.listedByName}. Confirm final marketplace price before publishing to Users:',
              style: const TextStyle(fontSize: 12.5),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: priceCtrl,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Approved Price (₹)',
                border: OutlineInputBorder(),
                isDense: true,
              ),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          FilledButton(
            onPressed: () {
              final finalPrice = double.tryParse(priceCtrl.text.trim()) ?? p.priceInr;
              appState.approveAstromallListing(p.id, approvedPrice: finalPrice);
              Navigator.pop(ctx);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('"${p.name}" approved & LIVE in User AstroMall!'),
                  backgroundColor: Colors.green,
                ),
              );
            },
            style: FilledButton.styleFrom(backgroundColor: Colors.green),
            child: const Text('Approve & Publish'),
          ),
        ],
      ),
    );
  }

  void _openRejectListingDialog(
    BuildContext context,
    AppState appState,
    AstromallProduct p,
  ) {
    final reasonCtrl = TextEditingController(
      text: 'Please provide clearer product certification and pricing details.',
    );
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Reject "${p.name}"'),
        content: TextField(
          controller: reasonCtrl,
          maxLines: 3,
          decoration: const InputDecoration(
            labelText: 'Rejection Reason (visible to Astrologer)',
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          FilledButton(
            onPressed: () {
              appState.rejectAstromallListing(p.id, reason: reasonCtrl.text);
              Navigator.pop(ctx);
            },
            style: FilledButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Reject Request'),
          ),
        ],
      ),
    );
  }

  // --- TAB 4: PAYOUT SETTLEMENTS & MANUAL REFUNDS ---
  Widget _buildFinanceTab(BuildContext context, AppState appState) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Card(
          color: const Color(0xFF1A1A2E),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Issue Demo User Refund',
                        style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                    Text('Credits ₹50 back to Customer Wallet',
                        style: TextStyle(color: Colors.white70, fontSize: 11.5)),
                  ],
                ),
                FilledButton(
                  onPressed: () {
                    appState.creditWallet(
                      amount: 50,
                      type: 'refund',
                      description: 'Admin Dispute Refund Credit',
                    );
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('₹50 refund credited to Customer wallet.')),
                    );
                  },
                  style: FilledButton.styleFrom(
                    backgroundColor: const Color(0xFFF4B400),
                    foregroundColor: const Color(0xFF1A1A2E),
                  ),
                  child: const Text('+₹50 Refund'),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 18),
        const Text('Astrologer Payout Requests',
            style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        ...appState.payoutRequests.map(
          (p) => Card(
            margin: const EdgeInsets.only(bottom: 10),
            child: ListTile(
              title: Text('${p.astrologerName} — ₹${p.amountInr.toStringAsFixed(0)}',
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
              subtitle: Text(
                '${p.upiOrBank}\n${DateFormat('dd MMM, hh:mm a').format(p.requestedAt)}',
                style: const TextStyle(fontSize: 11.5),
              ),
              isThreeLine: true,
              trailing: p.status == 'Paid'
                  ? const Chip(
                      label: Text('PAID', style: TextStyle(fontSize: 11, color: Colors.green)),
                    )
                  : FilledButton(
                      onPressed: () => appState.markPayoutPaid(p.id),
                      style: FilledButton.styleFrom(backgroundColor: Colors.green),
                      child: const Text('Mark Paid'),
                    ),
            ),
          ),
        ),
        if (appState.priceChangeRequests.isNotEmpty) ...[
          const SizedBox(height: 18),
          Text('Partner Price Change Requests (${appState.priceChangeRequests.length})',
              style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          ...appState.priceChangeRequests.map(
            (pr) => Card(
              margin: const EdgeInsets.only(bottom: 8),
              child: ListTile(
                leading: const CircleAvatar(
                  backgroundColor: Color(0xFFFFF8E1),
                  child: Icon(Icons.currency_rupee, color: Color(0xFFB8860B), size: 18),
                ),
                title: Text('${pr.astrologerName} (ID: ${pr.partnerCode})',
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13.5)),
                subtitle: Text(
                    'Chat ₹${pr.requestedChatRate.toStringAsFixed(0)} • Call ₹${pr.requestedCallRate.toStringAsFixed(0)} • Video ₹${pr.requestedVideoRate.toStringAsFixed(0)}\n${pr.reason}',
                    style: const TextStyle(fontSize: 12)),
                isThreeLine: true,
              ),
            ),
          ),
        ],
        if (appState.supportTickets.isNotEmpty) ...[
          const SizedBox(height: 18),
          Text('Partner Support Tickets (${appState.supportTickets.length})',
              style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          ...appState.supportTickets.map(
            (tk) => Card(
              margin: const EdgeInsets.only(bottom: 8),
              child: ListTile(
                leading: const CircleAvatar(
                  backgroundColor: Color(0xFFFFEFEA),
                  child: Icon(Icons.support_agent, color: Color(0xFFD94A3D), size: 18),
                ),
                title: Text(tk.subject,
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13.5)),
                subtitle: Text(tk.messages.first, style: const TextStyle(fontSize: 12)),
                trailing: Chip(label: Text(tk.status, style: const TextStyle(fontSize: 11))),
              ),
            ),
          ),
        ],
        if (appState.ceoFeedbacks.isNotEmpty) ...[
          const SizedBox(height: 18),
          Text('CEO Office Partner Feedback (${appState.ceoFeedbacks.length})',
              style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          ...appState.ceoFeedbacks.map(
            (fb) => Card(
              margin: const EdgeInsets.only(bottom: 8),
              child: ListTile(
                leading: const CircleAvatar(
                  backgroundColor: Color(0xFF0F172A),
                  child: Icon(Icons.feedback_outlined, color: Color(0xFFF4C44E), size: 18),
                ),
                title: Text('${fb.astrologerName} (ID: ${fb.partnerCode})',
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13.5)),
                subtitle: Text(fb.message, style: const TextStyle(fontSize: 12.5)),
              ),
            ),
          ),
        ],
      ],
    );
  }

  Widget _adminPhotoBox({
    required String title,
    required UploadedDocument? doc,
    required String badgeText,
    required Color badgeColor,
  }) {
    final path = doc?.localPath;
    final hasFile = !kIsWeb && path != null && File(path).existsSync();
    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: Colors.grey.shade50,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.grey.shade300),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Flexible(
                child: Text(
                  title,
                  style: const TextStyle(fontSize: 10.5, fontWeight: FontWeight.bold),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
                decoration: BoxDecoration(
                  color: badgeColor,
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(
                  badgeText,
                  style: const TextStyle(
                      color: Colors.white, fontSize: 8.5, fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: hasFile
                ? Image.file(
                    File(path),
                    height: 82,
                    width: double.infinity,
                    fit: BoxFit.cover,
                  )
                : Container(
                    height: 82,
                    width: double.infinity,
                    color: Colors.grey.shade200,
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          doc?.isLiveCaptured == true
                              ? Icons.camera_front
                              : Icons.account_circle,
                          color: Colors.grey.shade600,
                          size: 28,
                        ),
                        const SizedBox(height: 2),
                        Text(
                          doc?.fileName ?? 'Missing',
                          style: const TextStyle(fontSize: 9.5),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
          ),
        ],
      ),
    );
  }

  Widget _kpiCard(String label, String value, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: Colors.grey.shade200),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(value,
                style: TextStyle(
                    fontSize: 22, fontWeight: FontWeight.bold, color: color)),
            const SizedBox(height: 2),
            Text(label, style: TextStyle(fontSize: 11, color: Colors.grey.shade700)),
          ],
        ),
      ),
    );
  }

  Widget _infoLine(String k, String v) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(k, style: TextStyle(fontSize: 12, color: Colors.grey.shade700)),
          Flexible(
            child: Text(
              v,
              textAlign: TextAlign.right,
              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }
}
