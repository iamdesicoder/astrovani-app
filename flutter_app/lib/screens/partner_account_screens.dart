import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import '../config/app_config.dart';
import '../models/models.dart';
import '../state/app_state.dart';
import 'astrologer_tools_screens.dart';
import 'performance_dashboard_screen.dart';

const Color _kPartnerRose = Color(0xFF0F172A);

// ==============================================================================
// 1. PARTNER SETTINGS SCREEN (Exact 13-Tile Grid)
// ==============================================================================
class PartnerSettingsScreen extends StatelessWidget {
  final Astrologer astrologer;

  const PartnerSettingsScreen({super.key, required this.astrologer});

  void _openPhoneUpdateDialog(
    BuildContext context,
    AppState appState,
    Astrologer astro,
  ) {
    final regCtrl = TextEditingController(text: astro.registeredPhone);
    final priCtrl = TextEditingController(text: astro.primaryPhone);
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Update Phone Number'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: regCtrl,
              keyboardType: TextInputType.phone,
              decoration: const InputDecoration(
                labelText: 'Registered No.',
                border: OutlineInputBorder(),
                isDense: true,
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: priCtrl,
              keyboardType: TextInputType.phone,
              decoration: const InputDecoration(
                labelText: 'Primary Call No.',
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
              appState.updateAstrologerFullProfile(
                astroId: astro.id,
                registeredPhone: regCtrl.text.trim(),
                primaryPhone: priCtrl.text.trim(),
              );
              Navigator.pop(ctx);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Phone numbers updated!')),
              );
            },
            child: const Text('Update'),
          ),
        ],
      ),
    );
  }

  void _openBankDetailsDialog(
    BuildContext context,
    AppState appState,
    Astrologer astro,
  ) {
    final accCtrl = TextEditingController(text: astro.bankAccountNumber);
    final ifscCtrl = TextEditingController(text: astro.ifscCode);
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Bank Details for Settlements'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: accCtrl,
              decoration: const InputDecoration(
                labelText: 'Bank Account Number',
                border: OutlineInputBorder(),
                isDense: true,
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: ifscCtrl,
              textCapitalization: TextCapitalization.characters,
              decoration: const InputDecoration(
                labelText: 'IFSC Code',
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
              appState.updateAstrologerFullProfile(
                astroId: astro.id,
                bankAccountNumber: accCtrl.text.trim(),
                ifscCode: ifscCtrl.text.trim().toUpperCase(),
              );
              Navigator.pop(ctx);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Bank payout details saved.')),
              );
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  void _openPriceChangeDialog(
    BuildContext context,
    AppState appState,
    Astrologer astro,
  ) {
    final chatCtrl = TextEditingController(text: astro.ratePerMin.toStringAsFixed(0));
    final callCtrl = TextEditingController(text: astro.callRatePerMin.toStringAsFixed(0));
    final videoCtrl =
        TextEditingController(text: astro.videoRatePerMin.toStringAsFixed(0));
    final reasonCtrl = TextEditingController(
      text: 'High loyal repeat rate & 4.9 star average rating.',
    );

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Price Change Request'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: chatCtrl,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Requested Chat ₹/min',
                  border: OutlineInputBorder(),
                  isDense: true,
                ),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: callCtrl,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Requested Call ₹/min',
                  border: OutlineInputBorder(),
                  isDense: true,
                ),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: videoCtrl,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Requested Video ₹/min',
                  border: OutlineInputBorder(),
                  isDense: true,
                ),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: reasonCtrl,
                maxLines: 2,
                decoration: const InputDecoration(
                  labelText: 'Reason for Admin Review',
                  border: OutlineInputBorder(),
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          FilledButton(
            onPressed: () {
              appState.submitPriceChangeRequest(
                astro: astro,
                chatRate: double.tryParse(chatCtrl.text) ?? astro.ratePerMin,
                callRate: double.tryParse(callCtrl.text) ?? astro.callRatePerMin,
                videoRate: double.tryParse(videoCtrl.text) ?? astro.videoRatePerMin,
                reason: reasonCtrl.text,
              );
              Navigator.pop(ctx);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Price Change Request sent to Astro With You Admin!'),
                  backgroundColor: Colors.green,
                ),
              );
            },
            child: const Text('Submit Request'),
          ),
        ],
      ),
    );
  }

  void _openBillingAddressDialog(
    BuildContext context,
    AppState appState,
    Astrologer astro,
  ) {
    final addrCtrl = TextEditingController(text: astro.billingAddress);
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Update Billing Address'),
        content: TextField(
          controller: addrCtrl,
          maxLines: 3,
          decoration: const InputDecoration(
            labelText: 'Billing Address (for GST / TDS Invoices)',
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          FilledButton(
            onPressed: () {
              appState.updateAstrologerFullProfile(
                astroId: astro.id,
                billingAddress: addrCtrl.text.trim(),
              );
              Navigator.pop(ctx);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Billing address updated!')),
              );
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  void _showInfoDialog(BuildContext context, String title, String content) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(title),
        content: Text(content, style: const TextStyle(fontSize: 13.5, height: 1.45)),
        actions: [
          FilledButton(
              onPressed: () => Navigator.pop(ctx), child: const Text('Close')),
        ],
      ),
    );
  }

  Future<void> _pickGalleryPhoto(BuildContext context) async {
    try {
      final picker = ImagePicker();
      final img = await picker.pickImage(source: ImageSource.gallery);
      if (!context.mounted) return;
      if (img != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Added "${img.name}" to your Partner Gallery!')),
        );
      }
    } catch (_) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Gallery photo uploaded.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final appState = AppStateScope.of(context);
    final astro = appState.astrologers.firstWhere(
      (a) => a.id == astrologer.id,
      orElse: () => astrologer,
    );

    return Scaffold(
      backgroundColor: const Color(0xFFF6F6F8),
      appBar: AppBar(
        backgroundColor: _kPartnerRose,
        foregroundColor: Colors.white,
        elevation: 0,
        title: const Text('Settings'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(12),
        children: [
          GridView.count(
            crossAxisCount: 3,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisSpacing: 10,
            mainAxisSpacing: 10,
            childAspectRatio: 0.88,
            children: [
              _tile(
                label: 'Update Phone\nNumber',
                icon: Icons.smartphone_outlined,
                bg: const Color(0xFFD9F3EA),
                onTap: () => _openPhoneUpdateDialog(context, appState, astro),
              ),
              _tile(
                label: 'Important\nContacts to be\nSaved',
                icon: Icons.contact_phone_outlined,
                bg: const Color(0xFFFAF3C8),
                onTap: () => _showInfoDialog(
                  context,
                  'Important Contacts',
                  'Astro With You Partner Desk:\nPhone / WhatsApp: ${AppConfig.supportPhone}\nEmail: ${AppConfig.supportEmail}\n\nSave these numbers so incoming call routing & payout alerts are never blocked.',
                ),
              ),
              _tile(
                label: 'Training Videos',
                icon: Icons.play_circle_outline,
                bg: const Color(0xFFE4E2FA),
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const TrainingVideosScreen()),
                ),
              ),
              _tile(
                label: 'Terms &\nConditions',
                icon: Icons.verified_user_outlined,
                bg: const Color(0xFFFCE4DC),
                onTap: () => _showInfoDialog(
                  context,
                  'Terms & Conditions',
                  'Astro With You partners agree to provide ethical, non-fear-based Vedic consultations, keep client birth data confidential, and adhere to published payout schedules.',
                ),
              ),
              _tile(
                label: 'Bank Details',
                icon: Icons.account_balance_outlined,
                bg: const Color(0xFFDDF3E4),
                onTap: () => _openBankDetailsDialog(context, appState, astro),
              ),
              _tile(
                label: 'Price Change\nRequest',
                icon: Icons.currency_rupee,
                bg: const Color(0xFFE7ECF2),
                onTap: () => _openPriceChangeDialog(context, appState, astro),
              ),
              _tile(
                label: 'Download\nForm 16A',
                icon: Icons.download_outlined,
                bg: const Color(0xFFFAF3C8),
                onTap: () => _showInfoDialog(
                  context,
                  'Form 16A (TDS Certificate)',
                  'FY 2026-27 Q1–Q3 Form 16A TDS certificates for ${astro.realName} (ID: ${astro.partnerCode}) are ready for download from your registered email (${astro.email}).',
                ),
              ),
              _tile(
                label: 'Membership',
                icon: Icons.workspace_premium_outlined,
                bg: const Color(0xFFFADCEB),
                onTap: () => _showInfoDialog(
                  context,
                  'Partner Tier Membership',
                  'Current Badge: ${astro.performance.currentTier}\nPartner Rank: #${astro.partnerRank}\nPlatform Share: ${astro.commissionPercent.toStringAsFixed(0)}%\n\nComplete Earn Tag milestones in Performance Dashboard to unlock Top Choice & Celebrity perks.',
                ),
              ),
              _tile(
                label: 'Refer an\nAstrologer',
                icon: Icons.card_giftcard_outlined,
                bg: const Color(0xFFFCE4DC),
                onTap: () {
                  final code = 'AWY-REF-${astro.partnerCode}';
                  Clipboard.setData(ClipboardData(text: code));
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Referral code copied: $code — Share with fellow astrologers!'),
                    ),
                  );
                },
              ),
              _tile(
                label: 'Gallery',
                icon: Icons.add_photo_alternate_outlined,
                bg: const Color(0xFFD9F3EA),
                onTap: () => _pickGalleryPhoto(context),
              ),
              _tile(
                label: 'Update Billing\nAddress',
                icon: Icons.location_on_outlined,
                bg: const Color(0xFFDFEEFD),
                onTap: () => _openBillingAddressDialog(context, appState, astro),
              ),
              _tile(
                label: 'Invoice',
                icon: Icons.receipt_long_outlined,
                bg: const Color(0xFFDFEEFD),
                onTap: () => _showInfoDialog(
                  context,
                  'Monthly Partner Invoice',
                  'Partner: ${astro.realName} (ID: ${astro.partnerCode})\nBilling Address: ${astro.billingAddress}\n${astro.monthlyEarningLabel}: ₹${astro.monthlyEarningAmount.toStringAsFixed(2)}\nStatus: ${astro.monthlyEarningAcknowledged ? "Acknowledged" : "Pending Acknowledgment"}',
                ),
              ),
              _tile(
                label: 'Master Service\nAgreement',
                icon: Icons.description_outlined,
                bg: const Color(0xFFDDF5E4),
                onTap: () => _showInfoDialog(
                  context,
                  'Master Service Agreement (MSA)',
                  'Digitally accepted between Astro With You (www.astrowithyou.com) and ${astro.realName}. Covers independent consultation services, TDS deductions, and payout timelines.',
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          OutlinedButton.icon(
            onPressed: () {
              Navigator.pop(context);
              appState.logout();
            },
            icon: const Icon(Icons.logout, color: Colors.red),
            label: const Text('Switch Role / Logout',
                style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  Widget _tile({
    required String label,
    required IconData icon,
    required Color bg,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 10),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: Colors.grey.shade200),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircleAvatar(
              radius: 23,
              backgroundColor: bg,
              child: Icon(icon, color: const Color(0xFF1E293B), size: 22),
            ),
            const SizedBox(height: 8),
            Text(
              label,
              textAlign: TextAlign.center,
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w500,
                color: Color(0xFF1E293B),
                height: 1.15,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ==============================================================================
// 2. SUPPORT CHAT SCREEN (Empty State + "+ Create New Chat" Ticket Desk)
// ==============================================================================
class SupportChatScreen extends StatelessWidget {
  const SupportChatScreen({super.key});

  void _openCreateTicketDialog(BuildContext context) {
    final subjCtrl = TextEditingController();
    final msgCtrl = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Create New Support Ticket'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: subjCtrl,
              decoration: const InputDecoration(
                labelText: 'Subject (e.g. Payout Query / Call Routing)',
                border: OutlineInputBorder(),
                isDense: true,
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: msgCtrl,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: 'Describe your issue...',
                border: OutlineInputBorder(),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          FilledButton(
            onPressed: () {
              if (subjCtrl.text.trim().isEmpty || msgCtrl.text.trim().isEmpty) return;
              final ticket = AppStateScope.of(context)
                  .createSupportTicket(subjCtrl.text, msgCtrl.text);
              Navigator.pop(ctx);
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => _SupportTicketChatScreen(ticketId: ticket.id),
                ),
              );
            },
            style: FilledButton.styleFrom(backgroundColor: _kPartnerRose),
            child: const Text('Start Chat'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final tickets = AppStateScope.of(context).supportTickets;

    return Scaffold(
      backgroundColor: const Color(0xFFF6F6F8),
      appBar: AppBar(
        backgroundColor: _kPartnerRose,
        foregroundColor: Colors.white,
        elevation: 0,
        title: const Text('Support Chat'),
      ),
      body: Column(
        children: [
          Expanded(
            child: tickets.isEmpty
                ? const Center(
                    child: Text(
                      'No Ticket Available',
                      style: TextStyle(fontSize: 16, color: Color(0xFF1E293B)),
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.all(14),
                    itemCount: tickets.length,
                    itemBuilder: (_, idx) {
                      final t = tickets[idx];
                      return Card(
                        margin: const EdgeInsets.only(bottom: 10),
                        child: ListTile(
                          leading: const CircleAvatar(
                            backgroundColor: Color(0xFFFFF8E1),
                            child: Icon(Icons.support_agent, color: _kPartnerRose),
                          ),
                          title: Text(t.subject,
                              style: const TextStyle(fontWeight: FontWeight.bold)),
                          subtitle: Text(
                            '${t.messages.last}\n${DateFormat('dd MMM, hh:mm a').format(t.createdAt)}',
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                          isThreeLine: true,
                          trailing: Chip(
                            label: Text(t.status, style: const TextStyle(fontSize: 11)),
                          ),
                          onTap: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) =>
                                  _SupportTicketChatScreen(ticketId: t.id),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
          ),
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Text(
              'Data shown for last 3 days only',
              style: TextStyle(fontSize: 13, color: Colors.grey.shade600),
            ),
          ),
          SizedBox(
            width: double.infinity,
            child: Material(
              color: _kPartnerRose,
              child: InkWell(
                onTap: () => _openCreateTicketDialog(context),
                child: const SafeArea(
                  top: false,
                  child: Padding(
                    padding: EdgeInsets.symmetric(vertical: 15),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.add, color: Colors.white, size: 22),
                        SizedBox(width: 8),
                        Text(
                          'Create New Chat',
                          style: TextStyle(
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
      ),
    );
  }
}

class _SupportTicketChatScreen extends StatefulWidget {
  final String ticketId;
  const _SupportTicketChatScreen({required this.ticketId});

  @override
  State<_SupportTicketChatScreen> createState() => _SupportTicketChatScreenState();
}

class _SupportTicketChatScreenState extends State<_SupportTicketChatScreen> {
  final _replyCtrl = TextEditingController();

  @override
  void dispose() {
    _replyCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final appState = AppStateScope.of(context);
    final ticket = appState.supportTickets.firstWhere(
      (t) => t.id == widget.ticketId,
      orElse: () => appState.supportTickets.first,
    );

    return Scaffold(
      appBar: AppBar(
        backgroundColor: _kPartnerRose,
        foregroundColor: Colors.white,
        title: Text(ticket.subject),
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(14),
              itemCount: ticket.messages.length,
              itemBuilder: (_, idx) {
                final m = ticket.messages[idx];
                final isPartner = m.startsWith('Partner:');
                return Align(
                  alignment: isPartner ? Alignment.centerRight : Alignment.centerLeft,
                  child: Container(
                    margin: const EdgeInsets.symmetric(vertical: 4),
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
                    decoration: BoxDecoration(
                      color: isPartner ? const Color(0xFF0F172A) : Colors.grey.shade200,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      m,
                      style: TextStyle(
                        color: isPartner ? Colors.white : const Color(0xFF1E293B),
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
                      controller: _replyCtrl,
                      decoration: const InputDecoration(
                        hintText: 'Write message to support...',
                        border: OutlineInputBorder(),
                        isDense: true,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  FilledButton(
                    onPressed: () {
                      if (_replyCtrl.text.trim().isEmpty) return;
                      appState.sendSupportTicketMessage(ticket.id, _replyCtrl.text);
                      _replyCtrl.clear();
                    },
                    style: FilledButton.styleFrom(backgroundColor: _kPartnerRose),
                    child: const Text('Send'),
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
// 3. ASTROLOGER FULL EDITABLE PROFILE SCREEN (Basic Details, Qualification, Social Media)
// ==============================================================================
class AstrologerProfileEditScreen extends StatefulWidget {
  final Astrologer astrologer;
  final bool embeddedInTab;

  const AstrologerProfileEditScreen({
    super.key,
    required this.astrologer,
    this.embeddedInTab = false,
  });

  @override
  State<AstrologerProfileEditScreen> createState() =>
      _AstrologerProfileEditScreenState();
}

class _AstrologerProfileEditScreenState extends State<AstrologerProfileEditScreen> {
  late TextEditingController _dobCtrl;
  late TextEditingController _tobCtrl;
  late TextEditingController _pobCtrl;
  late TextEditingController _addrCtrl;
  late TextEditingController _cityCtrl;
  late TextEditingController _pinCtrl;
  late TextEditingController _collegeCtrl;
  late TextEditingController _instCtrl;
  late TextEditingController _instaCtrl;
  late TextEditingController _fbCtrl;
  late TextEditingController _liCtrl;
  late TextEditingController _ytCtrl;
  late TextEditingController _webCtrl;

  late String _faith;
  late String _qualification;
  late String _degree;

  @override
  void initState() {
    super.initState();
    final a = widget.astrologer;
    _dobCtrl = TextEditingController(text: a.dob);
    _tobCtrl = TextEditingController(text: a.tob);
    _pobCtrl = TextEditingController(text: a.pob);
    _addrCtrl = TextEditingController(text: a.currentAddress);
    _cityCtrl = TextEditingController(text: a.city);
    _pinCtrl = TextEditingController(text: a.pincode);
    _collegeCtrl = TextEditingController(text: a.collegeUniversity);
    _instCtrl = TextEditingController(text: a.astrologyInstitute);
    _instaCtrl = TextEditingController(text: a.instagramLink);
    _fbCtrl = TextEditingController(text: a.facebookLink);
    _liCtrl = TextEditingController(text: a.linkedinLink);
    _ytCtrl = TextEditingController(text: a.youtubeLink);
    _webCtrl = TextEditingController(text: a.websiteLink);
    _faith = a.faith;
    _qualification = a.highestQualification;
    _degree = a.degreeDiploma;
  }

  @override
  void dispose() {
    _dobCtrl.dispose();
    _tobCtrl.dispose();
    _pobCtrl.dispose();
    _addrCtrl.dispose();
    _cityCtrl.dispose();
    _pinCtrl.dispose();
    _collegeCtrl.dispose();
    _instCtrl.dispose();
    _instaCtrl.dispose();
    _fbCtrl.dispose();
    _liCtrl.dispose();
    _ytCtrl.dispose();
    _webCtrl.dispose();
    super.dispose();
  }

  void _editSinglePhone(AppState appState, Astrologer astro, bool isPrimary) {
    final ctrl = TextEditingController(
      text: isPrimary ? astro.primaryPhone : astro.registeredPhone,
    );
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(isPrimary ? 'Edit Primary No.' : 'Edit Registered No.'),
        content: TextField(
          controller: ctrl,
          keyboardType: TextInputType.phone,
          decoration: const InputDecoration(border: OutlineInputBorder(), isDense: true),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          FilledButton(
            onPressed: () {
              appState.updateAstrologerFullProfile(
                astroId: astro.id,
                registeredPhone: isPrimary ? null : ctrl.text.trim(),
                primaryPhone: isPrimary ? ctrl.text.trim() : null,
              );
              Navigator.pop(ctx);
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  void _saveProfile(AppState appState, Astrologer astro) {
    appState.updateAstrologerFullProfile(
      astroId: astro.id,
      dob: _dobCtrl.text.trim(),
      tob: _tobCtrl.text.trim(),
      pob: _pobCtrl.text.trim(),
      faith: _faith,
      currentAddress: _addrCtrl.text.trim(),
      city: _cityCtrl.text.trim(),
      pincode: _pinCtrl.text.trim(),
      highestQualification: _qualification,
      degreeDiploma: _degree,
      collegeUniversity: _collegeCtrl.text.trim(),
      astrologyInstitute: _instCtrl.text.trim(),
      instagramLink: _instaCtrl.text.trim(),
      facebookLink: _fbCtrl.text.trim(),
      linkedinLink: _liCtrl.text.trim(),
      youtubeLink: _ytCtrl.text.trim(),
      websiteLink: _webCtrl.text.trim(),
    );
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Astrologer Profile submitted & saved!'),
        backgroundColor: Colors.green,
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

    final bodyContent = Column(
      children: [
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(12, 12, 12, 18),
            children: [
              // Top Identity Summary Header
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CircleAvatar(
                    radius: 36,
                    backgroundColor: Color(astro.accentColorValue),
                    backgroundImage: (!kIsWeb &&
                            astro.profileImagePath != null &&
                            File(astro.profileImagePath!).existsSync())
                        ? FileImage(File(astro.profileImagePath!))
                        : null,
                    child: (!kIsWeb &&
                            astro.profileImagePath != null &&
                            File(astro.profileImagePath!).existsSync())
                        ? null
                        : Text(
                            astro.avatarInitials,
                            style: const TextStyle(
                                color: Colors.white,
                                fontSize: 22,
                                fontWeight: FontWeight.bold),
                          ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Real Name ${astro.realName}',
                            style: const TextStyle(
                                fontWeight: FontWeight.w600, fontSize: 14.5)),
                        const SizedBox(height: 2),
                        Text('Display Name : ${astro.name}',
                            style: const TextStyle(fontSize: 13.5)),
                        const SizedBox(height: 2),
                        Text(astro.email,
                            style: TextStyle(
                                fontSize: 13, color: Colors.grey.shade700)),
                        const SizedBox(height: 2),
                        Row(
                          children: [
                            Flexible(
                              child: Text('Registered No. : ${astro.registeredPhone}',
                                  style: const TextStyle(fontSize: 12.5)),
                            ),
                            const SizedBox(width: 6),
                            GestureDetector(
                              onTap: () => _editSinglePhone(appState, astro, false),
                              child: const Icon(Icons.edit, size: 15),
                            ),
                          ],
                        ),
                        const SizedBox(height: 2),
                        Row(
                          children: [
                            Flexible(
                              child: Text('Primary No. : ${astro.primaryPhone}',
                                  style: const TextStyle(fontSize: 12.5)),
                            ),
                            const SizedBox(width: 6),
                            GestureDetector(
                              onTap: () => _editSinglePhone(appState, astro, true),
                              child: const Icon(Icons.edit, size: 15),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),

              // Quick Performance Dashboard Shortcut
              OutlinedButton.icon(
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => PerformanceDashboardScreen(astrologer: astro),
                  ),
                ),
                icon: const Icon(Icons.insights, size: 18),
                label: const Text('Open Performance Dashboard & Earn Tags'),
                style: OutlinedButton.styleFrom(
                  side: const BorderSide(color: _kPartnerRose),
                  foregroundColor: const Color(0xFF0F172A),
                ),
              ),
              const SizedBox(height: 12),

              // 1. BASIC DETAILS SECTION
              _sectionBox(
                title: 'Basic Details',
                children: [
                  _underlineField('Date Of Birth', _dobCtrl),
                  _underlineField('Time of Birth', _tobCtrl,
                      hint: 'Please select Time of birth'),
                  _underlineField('Place of birth', _pobCtrl),
                  _underlineDropdown(
                    label: 'Faith',
                    value: _faith,
                    items: const ['Hindu', 'Sikh', 'Jain', 'Buddhist', 'Other'],
                    onChanged: (v) => setState(() => _faith = v),
                  ),
                  _underlineField('Current Address', _addrCtrl),
                  _underlineField('City', _cityCtrl),
                  _underlineField('Pincode', _pinCtrl, isNumber: true),
                ],
              ),
              const SizedBox(height: 14),

              // 2. QUALIFICATION SECTION
              _sectionBox(
                title: 'Qualification',
                children: [
                  _underlineDropdown(
                    label: 'Select your Highest qualification',
                    value: _qualification,
                    items: const [
                      'Post Graduated',
                      'Graduated',
                      'Doctorate / PhD',
                      'Acharya / Shastri',
                      'Diploma',
                    ],
                    onChanged: (v) => setState(() => _qualification = v),
                  ),
                  _underlineDropdown(
                    label: 'Degree/Diploma',
                    value: _degree,
                    items: const ['B.com', 'B.A.', 'B.Sc.', 'M.A.', 'M.Com', 'Jyotish Acharya'],
                    onChanged: (v) => setState(() => _degree = v),
                  ),
                  _underlineField('College/School/University', _collegeCtrl),
                  _underlineField(
                      'From where did you learn Astrology?', _instCtrl),
                ],
              ),
              const SizedBox(height: 14),

              // 3. SOCIAL MEDIA SECTION
              _sectionBox(
                title: 'Social Media',
                children: [
                  _underlineField('Instagram profile link', _instaCtrl),
                  _underlineField('Facebook profile link', _fbCtrl),
                  _underlineField('Linkedin profile link', _liCtrl),
                  _underlineField('Youtube channel link', _ytCtrl),
                  _underlineField('Website profile link', _webCtrl),
                ],
              ),

              if (widget.embeddedInTab) ...[
                const SizedBox(height: 12),
                OutlinedButton.icon(
                  onPressed: appState.logout,
                  icon: const Icon(Icons.logout, color: Colors.red),
                  label: const Text('Switch Role / Logout',
                      style: TextStyle(color: Colors.red)),
                ),
              ],
            ],
          ),
        ),

        // Bottom Full-Width Submit Bar
        SizedBox(
          width: double.infinity,
          child: Material(
            color: _kPartnerRose,
            child: InkWell(
              onTap: () => _saveProfile(appState, astro),
              child: const SafeArea(
                top: false,
                child: Padding(
                  padding: EdgeInsets.symmetric(vertical: 14),
                  child: Text(
                    'Submit',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );

    if (widget.embeddedInTab) {
      return Container(color: const Color(0xFFF6F6F8), child: bodyContent);
    }

    return Scaffold(
      backgroundColor: const Color(0xFFF6F6F8),
      appBar: AppBar(
        backgroundColor: _kPartnerRose,
        foregroundColor: Colors.white,
        elevation: 0,
        title: const Text('Astrologer Profile'),
        actions: [
          IconButton(
            icon: const Icon(Icons.support_agent_outlined),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const SupportChatScreen()),
            ),
          ),
        ],
      ),
      body: bodyContent,
    );
  }

  Widget _sectionBox({required String title, required List<Widget> children}) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.grey.shade400),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            title,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: Colors.grey.shade700,
            ),
          ),
          const SizedBox(height: 10),
          ...children,
        ],
      ),
    );
  }

  Widget _underlineField(
    String label,
    TextEditingController ctrl, {
    String? hint,
    bool isNumber = false,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label,
              style: const TextStyle(fontSize: 13.5, color: Color(0xFF334155))),
          TextField(
            controller: ctrl,
            keyboardType: isNumber ? TextInputType.number : TextInputType.text,
            style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
            decoration: InputDecoration(
              hintText: hint,
              hintStyle: TextStyle(color: Colors.grey.shade400, fontSize: 13.5),
              isDense: true,
              contentPadding: const EdgeInsets.symmetric(vertical: 8),
              enabledBorder: const UnderlineInputBorder(
                borderSide: BorderSide(color: _kPartnerRose),
              ),
              focusedBorder: const UnderlineInputBorder(
                borderSide: BorderSide(color: Color(0xFF0F172A), width: 1.8),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _underlineDropdown({
    required String label,
    required String value,
    required List<String> items,
    required ValueChanged<String> onChanged,
  }) {
    final safeVal = items.contains(value) ? value : items.first;
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label,
              style: const TextStyle(fontSize: 13.5, color: Color(0xFF334155))),
          DropdownButtonFormField<String>(
            initialValue: safeVal,
            decoration: const InputDecoration(
              isDense: true,
              contentPadding: EdgeInsets.symmetric(vertical: 8),
              enabledBorder: UnderlineInputBorder(
                borderSide: BorderSide(color: _kPartnerRose),
              ),
            ),
            items: items
                .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                .toList(),
            onChanged: (v) {
              if (v != null) onChanged(v);
            },
          ),
        ],
      ),
    );
  }
}
