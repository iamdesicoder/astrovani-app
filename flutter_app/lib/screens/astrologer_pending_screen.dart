import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/models.dart';
import '../state/app_state.dart';
import 'astrologer_kyc_screen.dart';

class AstrologerPendingScreen extends StatelessWidget {
  final AstrologerKycApplication? application;

  const AstrologerPendingScreen({super.key, required this.application});

  @override
  Widget build(BuildContext context) {
    final appState = AppStateScope.of(context);
    final app = application;
    final isRejected = app?.status == KycStatus.rejected;

    return Scaffold(
      appBar: AppBar(
        title: const Text('KYC Verification Status'),
        actions: [
          TextButton.icon(
            onPressed: appState.logout,
            icon: const Icon(Icons.logout, color: Color(0xFFE5B23E), size: 18),
            label: const Text('Switch Role', style: TextStyle(color: Color(0xFFE5B23E))),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Container(
            padding: const EdgeInsets.all(22),
            decoration: BoxDecoration(
              color: isRejected ? Colors.red.shade50 : const Color(0xFFFFF8E1),
              borderRadius: BorderRadius.circular(18),
              border: Border.all(
                color: isRejected ? Colors.red.shade300 : const Color(0xFFE5B23E),
              ),
            ),
            child: Column(
              children: [
                Icon(
                  isRejected ? Icons.cancel_outlined : Icons.hourglass_top_rounded,
                  size: 56,
                  color: isRejected ? Colors.red.shade700 : const Color(0xFFD49A00),
                ),
                const SizedBox(height: 12),
                Text(
                  isRejected
                      ? 'KYC Application Rejected'
                      : 'KYC Verification Under Review',
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                Text(
                  isRejected
                      ? (app?.adminRemarks.isNotEmpty == true
                          ? 'Admin Remarks: ${app!.adminRemarks}'
                          : 'Some documents could not be verified. Please re-submit.')
                      : 'Your identity, bank details & astrology certificates have been submitted to the Admin team. Once approved, your Partner Dashboard will unlock automatically.',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 13, color: Colors.grey.shade800, height: 1.4),
                ),
                if (app != null) ...[
                  const SizedBox(height: 12),
                  Chip(
                    label: Text(
                      'Submitted ${DateFormat('dd MMM yyyy, hh:mm a').format(app.submittedAt)}',
                      style: const TextStyle(fontSize: 11),
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 16),

          if (app != null) ...[
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Submitted KYC Summary',
                        style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                    const Divider(),
                    _row('Name', app.fullName),
                    _row('Email', app.email),
                    _row('Govt ID', app.maskedGovtId),
                    _row('PAN', app.panNumber),
                    _row('Bank IFSC', app.ifscCode),
                    _row('Requested Rate', '₹${app.requestedRatePerMin.toStringAsFixed(0)} / min'),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Submitted Photos & Documents (${app.documents.length + 2})',
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                    ),
                    const Divider(),
                    if (app.profilePhoto != null)
                      ListTile(
                        dense: true,
                        contentPadding: EdgeInsets.zero,
                        leading: const Icon(Icons.account_circle_outlined, color: Colors.blue),
                        title: Text(app.profilePhoto!.docType,
                            style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                        subtitle: Text(
                            '${app.profilePhoto!.fileName} • ${app.profilePhoto!.readableSize}',
                            style: const TextStyle(fontSize: 11)),
                      ),
                    if (app.videoKyc != null)
                      ListTile(
                        dense: true,
                        contentPadding: EdgeInsets.zero,
                        leading: const Icon(Icons.video_camera_front, color: Colors.green),
                        title: const Text('Automated Video KYC',
                            style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                        subtitle: Text(
                            'Liveness ${app.videoKyc!.livenessScore}% • Spoken OTP ${app.videoKyc!.spokenOtpCode} (${app.videoKyc!.durationSeconds}s)',
                            style: const TextStyle(fontSize: 11)),
                      ),
                    if (app.livePhoto != null)
                      ListTile(
                        dense: true,
                        contentPadding: EdgeInsets.zero,
                        leading: const Icon(Icons.camera_front, color: Colors.green),
                        title: Text(app.livePhoto!.docType,
                            style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                        subtitle: Text(
                            'Captured ${DateFormat('hh:mm:ss a').format(app.livePhoto!.uploadedAt)} • ${app.livePhoto!.readableSize}',
                            style: const TextStyle(fontSize: 11)),
                      ),
                    ...app.documents.map(
                      (d) => ListTile(
                        dense: true,
                        contentPadding: EdgeInsets.zero,
                        leading: const Icon(Icons.description_outlined, color: Colors.green),
                        title: Text(d.docType,
                            style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                        subtitle: Text('${d.fileName} • ${d.readableSize}',
                            style: const TextStyle(fontSize: 11)),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],

          const SizedBox(height: 16),
          if (isRejected)
            FilledButton.icon(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => AstrologerKycScreen(
                      prefillName: app?.fullName ?? appState.userName,
                      prefillEmail: app?.email ?? appState.userEmail,
                    ),
                  ),
                );
              },
              icon: const Icon(Icons.refresh),
              label: const Text('Re-Submit KYC Documents'),
              style: FilledButton.styleFrom(
                backgroundColor: const Color(0xFF0F172A),
                padding: const EdgeInsets.symmetric(vertical: 14),
              ),
            ),
          const SizedBox(height: 10),
          OutlinedButton.icon(
            onPressed: appState.logout,
            icon: const Icon(Icons.admin_panel_settings_outlined),
            label: const Text('Switch to Admin Login to Approve (Demo)'),
            style: OutlinedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 13),
            ),
          ),
        ],
      ),
    );
  }

  Widget _row(String k, String v) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(k, style: TextStyle(color: Colors.grey.shade700, fontSize: 13)),
          Text(v, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
        ],
      ),
    );
  }
}
