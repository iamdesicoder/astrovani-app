import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../l10n/app_strings.dart';
import '../models/models.dart';
import '../services/pseudonym_generator.dart';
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
        backgroundColor: const Color(0xFF0F172A),
        foregroundColor: Colors.white,
        title: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Astro With You Admin Panel',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            Text('KYC Inspector • Pseudonyms • Commission • Payouts',
                style: TextStyle(fontSize: 11, color: Color(0xFFF4C44E))),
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

  // ============================================================================
  // FULL-SCREEN INTERACTIVE KYC INSPECTORS (Photos, Docs, Video KYC & Face Match)
  // ============================================================================
  void _openDocumentOrPhotoInspector(
    BuildContext context, {
    required String title,
    required UploadedDocument? doc,
    required AstrologerKycApplication app,
  }) {
    final path = doc?.localPath;
    final hasFile = !kIsWeb && path != null && File(path).existsSync();
    final isImageFile = path != null &&
        (path.toLowerCase().endsWith('.jpg') ||
            path.toLowerCase().endsWith('.jpeg') ||
            path.toLowerCase().endsWith('.png') ||
            path.toLowerCase().endsWith('.webp'));

    showDialog(
      context: context,
      builder: (ctx) => Dialog(
        insetPadding: const EdgeInsets.all(14),
        backgroundColor: const Color(0xFF0F172A),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AppBar(
              backgroundColor: const Color(0xFF0F172A),
              foregroundColor: Colors.white,
              automaticallyImplyLeading: false,
              title: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title,
                      style: const TextStyle(
                          fontSize: 15, fontWeight: FontWeight.bold)),
                  Text(
                    doc != null
                        ? '${doc.fileName} (${doc.readableSize})'
                        : 'No file attached',
                    style:
                        const TextStyle(fontSize: 11, color: Color(0xFFF4C44E)),
                  ),
                ],
              ),
              actions: [
                IconButton(
                  icon: const Icon(Icons.close),
                  onPressed: () => Navigator.pop(ctx),
                ),
              ],
            ),
            if (hasFile && isImageFile)
              SizedBox(
                height: 360,
                child: InteractiveViewer(
                  minScale: 0.8,
                  maxScale: 4.5,
                  child: Image.file(File(path), fit: BoxFit.contain),
                ),
              )
            else
              Container(
                margin: const EdgeInsets.all(16),
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        CircleAvatar(
                          backgroundColor: const Color(0xFF0F172A),
                          child: Icon(
                            doc?.isLiveCaptured == true
                                ? Icons.camera_front
                                : Icons.description,
                            color: const Color(0xFFF4C44E),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                doc?.docType ?? title,
                                style: const TextStyle(
                                    fontWeight: FontWeight.bold, fontSize: 14.5),
                              ),
                              Text(
                                doc?.fileName ?? 'Document Record',
                                style: TextStyle(
                                    fontSize: 12, color: Colors.grey.shade700),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const Divider(height: 22),
                    _infoLine('Applicant Real Name', app.fullName),
                    _infoLine('Govt ID Number', app.govtIdNumber),
                    _infoLine('PAN Card Number', app.panNumber),
                    _infoLine('Bank Holder', app.bankHolderName),
                    _infoLine('IFSC / Account',
                        '${app.ifscCode} • ${app.bankAccountNumber}'),
                    if (doc != null)
                      _infoLine(
                        'Uploaded At',
                        DateFormat('dd MMM yyyy, hh:mm a')
                            .format(doc.uploadedAt),
                      ),
                    const SizedBox(height: 10),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFFF8E1),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        hasFile
                            ? 'Local PDF/document file verified on device: $path'
                            : 'Sample / Cloud Document Preview — real uploaded JPG/PNG images display full pinch-to-zoom here automatically.',
                        style: const TextStyle(
                            fontSize: 11.5, color: Color(0xFF0F172A)),
                      ),
                    ),
                  ],
                ),
              ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
              child: FilledButton(
                onPressed: () => Navigator.pop(ctx),
                style: FilledButton.styleFrom(
                  backgroundColor: const Color(0xFFE5B23E),
                  foregroundColor: const Color(0xFF0F172A),
                ),
                child: const Text('Done Inspecting',
                    style: TextStyle(fontWeight: FontWeight.bold)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _openSideBySideFaceMatch(
      BuildContext context, AstrologerKycApplication app) {
    showDialog(
      context: context,
      builder: (ctx) => Dialog(
        insetPadding: const EdgeInsets.all(14),
        backgroundColor: const Color(0xFF0F172A),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Face Match Verification',
                    style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 16),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close, color: Colors.white),
                    onPressed: () => Navigator.pop(ctx),
                  ),
                ],
              ),
              Text(
                'Compare Uploaded Profile Photo vs Live Captured Photo for ${app.fullName}',
                style: const TextStyle(color: Colors.white70, fontSize: 12),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: _largeMatchTile('Profile Photo', app.profilePhoto),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _largeMatchTile('Live KYC Selfie', app.livePhoto),
                  ),
                ],
              ),
              if (app.videoKyc != null) ...[
                const SizedBox(height: 12),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: Colors.white10,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: Colors.green),
                  ),
                  child: Text(
                    'Automated Video KYC Liveness: ${app.videoKyc!.livenessScore}% • Spoken OTP: ${app.videoKyc!.spokenOtpCode}',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                        color: Color(0xFF86EFAC),
                        fontWeight: FontWeight.bold,
                        fontSize: 12),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _largeMatchTile(String label, UploadedDocument? doc) {
    final path = doc?.localPath;
    final hasFile = !kIsWeb && path != null && File(path).existsSync();
    return Column(
      children: [
        Text(label,
            style: const TextStyle(
                color: Color(0xFFF4C44E),
                fontSize: 12,
                fontWeight: FontWeight.bold)),
        const SizedBox(height: 6),
        ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: hasFile
              ? InteractiveViewer(
                  maxScale: 3.5,
                  child: Image.file(File(path),
                      height: 210, width: double.infinity, fit: BoxFit.cover),
                )
              : Container(
                  height: 210,
                  width: double.infinity,
                  color: const Color(0xFF1E293B),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        doc?.isLiveCaptured == true
                            ? Icons.camera_front
                            : Icons.account_circle,
                        size: 48,
                        color: const Color(0xFFF4C44E),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        doc?.fileName ?? 'No image',
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                            color: Colors.white70, fontSize: 11),
                      ),
                    ],
                  ),
                ),
        ),
      ],
    );
  }

  void _openVideoKycInspector(
      BuildContext context, AstrologerKycApplication app) {
    final v = app.videoKyc;
    if (v == null) return;
    final snapPath = v.frameSnapshotPath;
    final hasSnap =
        !kIsWeb && snapPath != null && File(snapPath).existsSync();

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Row(
          children: [
            const Icon(Icons.video_camera_front, color: Colors.green),
            const SizedBox(width: 8),
            Expanded(
              child: Text('Video KYC Audit — ${app.fullName}',
                  style: const TextStyle(fontSize: 15.5)),
            ),
          ],
        ),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (hasSnap) ...[
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: InteractiveViewer(
                    maxScale: 3.0,
                    child: Image.file(
                      File(snapPath),
                      height: 200,
                      width: double.infinity,
                      fit: BoxFit.cover,
                    ),
                  ),
                ),
                const SizedBox(height: 10),
              ],
              _infoLine('Liveness Score', '${v.livenessScore}% PASSED'),
              _infoLine('Spoken OTP Code', v.spokenOtpCode),
              _infoLine('Clip Duration', '${v.durationSeconds} seconds'),
              _infoLine(
                'Recorded At',
                DateFormat('dd MMM yyyy, hh:mm a').format(v.recordedAt),
              ),
              if (v.videoPath != null)
                _infoLine('Video Clip File', v.videoPath!.split('/').last),
              const Divider(height: 18),
              const Text('Automated Checks Passed:',
                  style:
                      TextStyle(fontWeight: FontWeight.bold, fontSize: 12.5)),
              const SizedBox(height: 6),
              ...v.completedChecks.map(
                (c) => Padding(
                  padding: const EdgeInsets.only(bottom: 4),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(Icons.check_circle,
                          size: 16, color: Colors.green),
                      const SizedBox(width: 6),
                      Expanded(
                          child: Text(c, style: const TextStyle(fontSize: 12))),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
        actions: [
          FilledButton(
            onPressed: () => Navigator.pop(ctx),
            style: FilledButton.styleFrom(
              backgroundColor: const Color(0xFF0F172A),
              foregroundColor: const Color(0xFFF4C44E),
            ),
            child: const Text('Close Audit'),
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
            _kpiCard(
                'Verified Astro', '${appState.astrologers.length}', Colors.green),
            const SizedBox(width: 10),
            _kpiCard(
              'Pending Mall',
              '${appState.pendingAstromallRequestCount}',
              Colors.indigo,
            ),
          ],
        ),
        const SizedBox(height: 18),
        const Text(
          'Astrologer KYC & Video Verification Queue',
          style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 4),
        Text(
          'Tap any photo, document, or Video KYC card below to open full-screen & verify before approving.',
          style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
        ),
        const SizedBox(height: 10),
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
                        '${app.fullName} (Real Legal Name)',
                        style: const TextStyle(
                            fontWeight: FontWeight.bold, fontSize: 15.5),
                      ),
                      Text(
                        '${app.email} • ${app.phone}',
                        style: TextStyle(
                            fontSize: 11.5, color: Colors.grey.shade600),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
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
              style:
                  const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w500),
            ),
            const Divider(height: 18),
            _infoLine('Govt ID Number', app.govtIdNumber),
            _infoLine('PAN Number', app.panNumber),
            _infoLine(
                'Bank / IFSC', '${app.bankAccountNumber} (${app.ifscCode})'),
            if (app.upiId.isNotEmpty) _infoLine('UPI ID', app.upiId),
            _infoLine('Requested Rate',
                '₹${app.requestedRatePerMin.toStringAsFixed(0)} / min'),
            const SizedBox(height: 10),

            // Tappable Side-by-Side Comparison: Profile Picture vs Live Photo
            Row(
              children: [
                Expanded(
                  child: InkWell(
                    onTap: () => _openDocumentOrPhotoInspector(
                      context,
                      title: 'Profile Picture (Uploaded)',
                      doc: app.profilePhoto,
                      app: app,
                    ),
                    borderRadius: BorderRadius.circular(10),
                    child: _adminPhotoBox(
                      title: 'Profile Pic (Tap)',
                      doc: app.profilePhoto,
                      badgeText: 'OPEN',
                      badgeColor: const Color(0xFF0F172A),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: InkWell(
                    onTap: () => _openDocumentOrPhotoInspector(
                      context,
                      title: 'Live KYC Photo (Captured)',
                      doc: app.livePhoto,
                      app: app,
                    ),
                    borderRadius: BorderRadius.circular(10),
                    child: _adminPhotoBox(
                      title: 'Live KYC (Tap)',
                      doc: app.livePhoto,
                      badgeText: 'OPEN',
                      badgeColor: Colors.green,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),

            // Compare Faces & Inspect Video KYC Action Row
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => _openSideBySideFaceMatch(context, app),
                    icon: const Icon(Icons.compare, size: 16),
                    label: const Text('Compare Faces',
                        style: TextStyle(fontSize: 12)),
                  ),
                ),
                if (app.videoKyc != null) ...[
                  const SizedBox(width: 8),
                  Expanded(
                    child: FilledButton.icon(
                      onPressed: () => _openVideoKycInspector(context, app),
                      icon: const Icon(Icons.video_camera_front, size: 16),
                      label: Text(
                        'Video KYC (${app.videoKyc!.livenessScore}%)',
                        style: const TextStyle(fontSize: 12),
                      ),
                      style: FilledButton.styleFrom(
                        backgroundColor: const Color(0xFF0F172A),
                        foregroundColor: const Color(0xFFF4C44E),
                      ),
                    ),
                  ),
                ],
              ],
            ),
            const SizedBox(height: 10),

            // Tappable Submitted Verification Documents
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
                    'Submitted KYC Documents (${app.documents.length}) — Tap to Open',
                    style: const TextStyle(
                        fontWeight: FontWeight.bold, fontSize: 12.5),
                  ),
                  const SizedBox(height: 6),
                  ...app.documents.map(
                    (d) => InkWell(
                      onTap: () => _openDocumentOrPhotoInspector(
                        context,
                        title: d.docType,
                        doc: d,
                        app: app,
                      ),
                      borderRadius: BorderRadius.circular(8),
                      child: Container(
                        margin: const EdgeInsets.only(bottom: 5),
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 7),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: Colors.grey.shade300),
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.visibility_outlined,
                                size: 16, color: Color(0xFF0F172A)),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                '${d.docType}\n${d.fileName} (${d.readableSize})',
                                style: const TextStyle(fontSize: 11.5),
                              ),
                            ),
                            const Text(
                              'View',
                              style: TextStyle(
                                fontSize: 11.5,
                                fontWeight: FontWeight.bold,
                                color: Colors.indigo,
                              ),
                            ),
                          ],
                        ),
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
                      style:
                          OutlinedButton.styleFrom(foregroundColor: Colors.red),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: FilledButton.icon(
                      onPressed: () =>
                          _openApproveDialog(context, appState, app),
                      icon: const Icon(Icons.check, size: 18),
                      label: const Text('Approve & Assign Alias'),
                      style: FilledButton.styleFrom(
                          backgroundColor: Colors.green),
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
    final aliasCtrl = TextEditingController(
      text: PseudonymGenerator.generateUnique(
          appState.astrologers.map((a) => a.name)),
    );
    final rateCtrl = TextEditingController(
        text: app.requestedRatePerMin.toStringAsFixed(0));
    final commCtrl = TextEditingController(text: '40');

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDlgState) => AlertDialog(
          title: const Text('Approve KYC & Assign Public Alias'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Real Legal Name: ${app.fullName}\n(Hidden from Users — visible only to Admin & Payouts)',
                  style: TextStyle(fontSize: 12, color: Colors.grey.shade700),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: aliasCtrl,
                        decoration: const InputDecoration(
                          labelText: 'Unique Public Alias (Users See This) *',
                          border: OutlineInputBorder(),
                          isDense: true,
                        ),
                      ),
                    ),
                    const SizedBox(width: 6),
                    IconButton(
                      tooltip: 'Generate New Random Unique Alias',
                      icon: const Icon(Icons.casino_outlined,
                          color: Color(0xFF0F172A)),
                      onPressed: () {
                        setDlgState(() {
                          aliasCtrl.text = PseudonymGenerator.generateUnique(
                            [
                              ...appState.astrologers.map((a) => a.name),
                              aliasCtrl.text,
                            ],
                          );
                        });
                      },
                    ),
                  ],
                ),
                const SizedBox(height: 10),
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
          ),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text('Cancel')),
            FilledButton(
              onPressed: () {
                final rate = double.tryParse(rateCtrl.text.trim()) ??
                    app.requestedRatePerMin;
                final comm = double.tryParse(commCtrl.text.trim()) ?? 40.0;
                appState.approveKycApplication(
                  applicationId: app.id,
                  approvedRatePerMin: rate,
                  commissionPercent: comm,
                  assignedPublicName: aliasCtrl.text.trim(),
                );
                Navigator.pop(ctx);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      '${app.fullName} approved as "${aliasCtrl.text.trim()}" (real name hidden from Users)!',
                    ),
                    backgroundColor: Colors.green,
                  ),
                );
              },
              style: FilledButton.styleFrom(backgroundColor: Colors.green),
              child: const Text('Confirm Approval'),
            ),
          ],
        ),
      ),
    );
  }

  void _openRejectDialog(
    BuildContext context,
    AppState appState,
    AstrologerKycApplication app,
  ) {
    final reasonCtrl = TextEditingController(
      text:
          'PAN card or Live Photo mismatch. Please re-submit clear documents & Video KYC.',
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
          TextButton(
              onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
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

  // --- TAB 2: LIVE ASTROLOGERS & PSEUDONYM DIRECTORY ---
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
              child: Text(a.avatarInitials,
                  style: const TextStyle(color: Colors.white)),
            ),
            title: Text(
              '${a.name}  (Real: ${a.realName})',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 14,
                decoration: a.isSuspended ? TextDecoration.lineThrough : null,
              ),
            ),
            subtitle: Text(
              'Public Alias shown to Users: ${a.name}\nRate ₹${a.ratePerMin.toStringAsFixed(0)}/m • Comm ${a.commissionPercent.toStringAsFixed(0)}% • ${a.effectiveStatus.name.toUpperCase()}',
              style: const TextStyle(fontSize: 11.5),
            ),
            isThreeLine: true,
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

  // --- TAB 3: ASTROMALL CATALOG MANAGER (IMAGES + ADMIN COMMISSION CONTROL) ---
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
                        'Inspect uploaded item images, approve/decline requests & set Admin Commission %.',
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
              style:
                  const TextStyle(fontSize: 16.5, fontWeight: FontWeight.bold),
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
                    const SizedBox(height: 8),
                    if (p.imagePaths.isNotEmpty) ...[
                      SizedBox(
                        height: 76,
                        child: ListView.separated(
                          scrollDirection: Axis.horizontal,
                          itemCount: p.imagePaths.length,
                          separatorBuilder: (_, __) => const SizedBox(width: 8),
                          itemBuilder: (_, idx) {
                            final path = p.imagePaths[idx];
                            final hasImg = !kIsWeb && File(path).existsSync();
                            return GestureDetector(
                              onTap: () => showProductImageViewer(
                                  context, '${p.name} (Photo ${idx + 1})', path),
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(10),
                                child: hasImg
                                    ? Image.file(File(path),
                                        width: 76,
                                        height: 76,
                                        fit: BoxFit.cover)
                                    : Container(
                                        width: 76,
                                        height: 76,
                                        color: const Color(0xFF0F172A),
                                        child: const Icon(Icons.image,
                                            color: Color(0xFFF4C44E)),
                                      ),
                              ),
                            );
                          },
                        ),
                      ),
                      const SizedBox(height: 8),
                    ],
                    Text(p.name,
                        style: const TextStyle(
                            fontWeight: FontWeight.bold, fontSize: 15)),
                    Text(
                      '${p.category} • Stock: ${p.stockQuantity} • ${p.badgeTag}',
                      style:
                          TextStyle(fontSize: 12, color: Colors.grey.shade600),
                    ),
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
                            label: const Text('Decline'),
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
                            label: const Text('Approve & Set Comm %'),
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
            style:
                const TextStyle(fontSize: 16.5, fontWeight: FontWeight.bold)),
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
                '${p.category} • ₹${p.priceInr.toStringAsFixed(0)} • Admin Comm: ${p.adminCommissionPercent.toStringAsFixed(0)}%\nBy ${p.listedByName} (${p.listedByRole})',
                style: const TextStyle(fontSize: 11.5),
              ),
              isThreeLine: true,
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Switch(
                    value: p.isActive,
                    onChanged: (_) =>
                        appState.toggleAstromallProductActive(p.id),
                  ),
                  IconButton(
                    icon: const Icon(Icons.delete_outline,
                        color: Colors.red, size: 20),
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
    final priceCtrl =
        TextEditingController(text: p.priceInr.toStringAsFixed(0));
    final commCtrl =
        TextEditingController(text: p.adminCommissionPercent.toStringAsFixed(0));

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDlgState) {
          final parsedPrice =
              double.tryParse(priceCtrl.text.trim()) ?? p.priceInr;
          final parsedComm = (double.tryParse(commCtrl.text.trim()) ?? 25.0)
              .clamp(0.0, 90.0);
          final adminCut = parsedPrice * (parsedComm / 100.0);
          final astroNet = parsedPrice - adminCut;

          return AlertDialog(
            title: Text('Approve "${p.name}"'),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Requested by ${p.listedByName}. Set the final marketplace price & Admin commission %:',
                    style: const TextStyle(fontSize: 12.5),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: priceCtrl,
                    keyboardType: TextInputType.number,
                    onChanged: (_) => setDlgState(() {}),
                    decoration: const InputDecoration(
                      labelText: 'Approved Marketplace Price (₹)',
                      border: OutlineInputBorder(),
                      isDense: true,
                    ),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: commCtrl,
                    keyboardType: TextInputType.number,
                    onChanged: (_) => setDlgState(() {}),
                    decoration: const InputDecoration(
                      labelText: 'Admin Commission (%)',
                      border: OutlineInputBorder(),
                      isDense: true,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFF8E1),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: const Color(0xFFE5B23E)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Live Revenue Split per Sale:',
                            style: TextStyle(
                                fontWeight: FontWeight.bold, fontSize: 12)),
                        const SizedBox(height: 4),
                        Text(
                          '• Admin Commission (${parsedComm.toStringAsFixed(0)}%): ₹${adminCut.toStringAsFixed(2)}',
                          style: const TextStyle(fontSize: 12),
                        ),
                        Text(
                          '• Astrologer Share (${(100 - parsedComm).toStringAsFixed(0)}%): ₹${astroNet.toStringAsFixed(2)}',
                          style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                              color: Colors.green),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(
                  onPressed: () => Navigator.pop(ctx),
                  child: const Text('Cancel')),
              FilledButton(
                onPressed: () {
                  appState.approveAstromallListing(
                    p.id,
                    approvedPrice: parsedPrice,
                    adminCommissionPercent: parsedComm,
                  );
                  Navigator.pop(ctx);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        '"${p.name}" approved (${parsedComm.toStringAsFixed(0)}% Admin commission) & LIVE!',
                      ),
                      backgroundColor: Colors.green,
                    ),
                  );
                },
                style: FilledButton.styleFrom(backgroundColor: Colors.green),
                child: const Text('Approve & Publish'),
              ),
            ],
          );
        },
      ),
    );
  }

  void _openRejectListingDialog(
    BuildContext context,
    AppState appState,
    AstromallProduct p,
  ) {
    final reasonCtrl = TextEditingController(
      text: 'Please upload clearer product images and certification details.',
    );
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Decline "${p.name}"'),
        content: TextField(
          controller: reasonCtrl,
          maxLines: 3,
          decoration: const InputDecoration(
            labelText: 'Decline Reason (visible to Astrologer)',
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          FilledButton(
            onPressed: () {
              appState.rejectAstromallListing(p.id, reason: reasonCtrl.text);
              Navigator.pop(ctx);
            },
            style: FilledButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Decline Request'),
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
          color: const Color(0xFF0F172A),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Issue Demo User Refund',
                        style: TextStyle(
                            color: Colors.white, fontWeight: FontWeight.bold)),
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
                      const SnackBar(
                          content: Text('₹50 refund credited to Customer wallet.')),
                    );
                  },
                  style: FilledButton.styleFrom(
                    backgroundColor: const Color(0xFFE5B23E),
                    foregroundColor: const Color(0xFF0F172A),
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
              title: Text(
                  '${p.astrologerName} — ₹${p.amountInr.toStringAsFixed(0)}',
                  style: const TextStyle(
                      fontWeight: FontWeight.bold, fontSize: 14)),
              subtitle: Text(
                '${p.upiOrBank}\n${DateFormat('dd MMM, hh:mm a').format(p.requestedAt)}',
                style: const TextStyle(fontSize: 11.5),
              ),
              isThreeLine: true,
              trailing: p.status == 'Paid'
                  ? const Chip(
                      label: Text('PAID',
                          style: TextStyle(fontSize: 11, color: Colors.green)),
                    )
                  : FilledButton(
                      onPressed: () => appState.markPayoutPaid(p.id),
                      style:
                          FilledButton.styleFrom(backgroundColor: Colors.green),
                      child: const Text('Mark Paid'),
                    ),
            ),
          ),
        ),
        if (appState.priceChangeRequests.isNotEmpty) ...[
          const SizedBox(height: 18),
          Text(
              'Partner Price Change Requests (${appState.priceChangeRequests.length})',
              style:
                  const TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          ...appState.priceChangeRequests.map(
            (pr) => Card(
              margin: const EdgeInsets.only(bottom: 8),
              child: ListTile(
                leading: const CircleAvatar(
                  backgroundColor: Color(0xFFFFF8E1),
                  child: Icon(Icons.currency_rupee,
                      color: Color(0xFFB8860B), size: 18),
                ),
                title: Text('${pr.astrologerName} (ID: ${pr.partnerCode})',
                    style: const TextStyle(
                        fontWeight: FontWeight.bold, fontSize: 13.5)),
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
              style:
                  const TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          ...appState.supportTickets.map(
            (tk) => Card(
              margin: const EdgeInsets.only(bottom: 8),
              child: ListTile(
                leading: const CircleAvatar(
                  backgroundColor: Color(0xFF0F172A),
                  child: Icon(Icons.support_agent,
                      color: Color(0xFFF4C44E), size: 18),
                ),
                title: Text(tk.subject,
                    style: const TextStyle(
                        fontWeight: FontWeight.bold, fontSize: 13.5)),
                subtitle:
                    Text(tk.messages.first, style: const TextStyle(fontSize: 12)),
                trailing:
                    Chip(label: Text(tk.status, style: const TextStyle(fontSize: 11))),
              ),
            ),
          ),
        ],
        if (appState.ceoFeedbacks.isNotEmpty) ...[
          const SizedBox(height: 18),
          Text('CEO Office Partner Feedback (${appState.ceoFeedbacks.length})',
              style:
                  const TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          ...appState.ceoFeedbacks.map(
            (fb) => Card(
              margin: const EdgeInsets.only(bottom: 8),
              child: ListTile(
                leading: const CircleAvatar(
                  backgroundColor: Color(0xFF0F172A),
                  child: Icon(Icons.feedback_outlined,
                      color: Color(0xFFF4C44E), size: 18),
                ),
                title: Text('${fb.astrologerName} (ID: ${fb.partnerCode})',
                    style: const TextStyle(
                        fontWeight: FontWeight.bold, fontSize: 13.5)),
                subtitle:
                    Text(fb.message, style: const TextStyle(fontSize: 12.5)),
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
                  style: const TextStyle(
                      fontSize: 10.5, fontWeight: FontWeight.bold),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
                decoration: BoxDecoration(
                  color: badgeColor,
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(
                  badgeText,
                  style: const TextStyle(
                      color: Colors.white,
                      fontSize: 8.5,
                      fontWeight: FontWeight.bold),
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
            Text(label,
                style: TextStyle(fontSize: 11, color: Colors.grey.shade700)),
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
              style:
                  const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }
}
