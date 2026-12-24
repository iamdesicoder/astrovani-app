import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../config/app_config.dart';
import '../data/mock_data.dart';
import '../models/models.dart';
import '../widgets/brand_logo.dart';

class ServicesAboutScreen extends StatelessWidget {
  final void Function(String filterCategory) onSelectService;

  const ServicesAboutScreen({super.key, required this.onSelectService});

  void _copyToClipboard(BuildContext context, String label, String value) {
    Clipboard.setData(ClipboardData(text: value));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('$label copied: $value')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        // Hero Banner from astrowithyou.com
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFF0F172A), Color(0xFF1E2952)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: const Color(0x66E5B23E)),
          ),
          child: Column(
            children: [
              const BrandLogo(size: 74),
              const SizedBox(height: 12),
              const Text(
                'The stars have a message for you.',
                style: TextStyle(
                  color: Color(0xFFF4C44E),
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 0.4,
                ),
              ),
              const SizedBox(height: 4),
              const Text(
                AppConfig.tagline,
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Personalized readings, Vedic insights, and daily horoscopes — connect with trusted guidance whenever you need clarity.',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.white70, fontSize: 12.5, height: 1.4),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  _statPill('15+ Yrs', 'Experience'),
                  const SizedBox(width: 8),
                  _statPill('100K+', 'Happy Clients'),
                  const SizedBox(width: 8),
                  _statPill('Worldwide', 'Online'),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),

        // All 9 Services from astrowithyou.com/services/
        const Text(
          'How We Can Help You',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 4),
        Text(
          '9 services rooted in classical Jyotish — tap any service to consult or generate your chart.',
          style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
        ),
        const SizedBox(height: 12),
        ...MockData.officialServices.map(
          (AstroServiceItem srv) => Card(
            margin: const EdgeInsets.only(bottom: 10),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
            child: ListTile(
              onTap: () => onSelectService(srv.filterCategory),
              leading: CircleAvatar(
                backgroundColor: const Color(0xFF0F172A),
                child: Text(
                  srv.symbol,
                  style: const TextStyle(
                    color: Color(0xFFF4C44E),
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              title: Text(
                srv.title,
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
              ),
              subtitle: Text(srv.subtitle, style: const TextStyle(fontSize: 12)),
              trailing: const Icon(Icons.arrow_forward_ios, size: 15),
            ),
          ),
        ),
        const SizedBox(height: 16),

        // About Philosophy Card from astrowithyou.com/about/
        Card(
          color: const Color(0xFFFFFBF0),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: const BorderSide(color: Color(0xFFE5B23E)),
          ),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Guiding Lives with Wisdom & Experience',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF0F172A),
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Our practice blends traditional Vedic methods with clear, compassionate communication — so you can make decisions with confidence, not fear.',
                  style: TextStyle(fontSize: 12.5, height: 1.45),
                ),
                const Divider(height: 20),
                _pillar('Classical Jyotish, modern clarity',
                    'Traditional birth chart reading translated into clear timing, strengths, and next steps.'),
                _pillar('No fear, no fluff',
                    'Grounded, ethical, confidential guidance — remedies offered only when genuinely supportive.'),
                _pillar('Your life, your questions',
                    'Marriage, career moves, relationships, business health, Vastu, and personal timing.'),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),

        // Contact Us Card from astrowithyou.com/contact/
        Card(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Contact Astro With You',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 10),
                ListTile(
                  dense: true,
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.phone, color: Color(0xFF0F172A)),
                  title: const Text(AppConfig.supportPhone,
                      style: TextStyle(fontWeight: FontWeight.w600)),
                  subtitle: const Text('Call / WhatsApp Consultation Desk'),
                  trailing: IconButton(
                    icon: const Icon(Icons.copy, size: 18),
                    onPressed: () =>
                        _copyToClipboard(context, 'Phone', AppConfig.supportPhone),
                  ),
                ),
                ListTile(
                  dense: true,
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.email_outlined, color: Color(0xFF0F172A)),
                  title: const Text(AppConfig.supportEmail,
                      style: TextStyle(fontWeight: FontWeight.w600)),
                  subtitle: const Text('Official Support & Inquiries'),
                  trailing: IconButton(
                    icon: const Icon(Icons.copy, size: 18),
                    onPressed: () =>
                        _copyToClipboard(context, 'Email', AppConfig.supportEmail),
                  ),
                ),
                ListTile(
                  dense: true,
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.language, color: Color(0xFF0F172A)),
                  title: const Text('www.astrowithyou.com',
                      style: TextStyle(fontWeight: FontWeight.w600)),
                  subtitle: const Text(AppConfig.locationLabel),
                  trailing: IconButton(
                    icon: const Icon(Icons.copy, size: 18),
                    onPressed: () =>
                        _copyToClipboard(context, 'Website', AppConfig.websiteUrl),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        const Text(
          AppConfig.copyrightText,
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 11, color: Colors.grey),
        ),
        const SizedBox(height: 16),
      ],
    );
  }

  Widget _statPill(String big, String small) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 6),
        decoration: BoxDecoration(
          color: Colors.white10,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Column(
          children: [
            Text(
              big,
              style: const TextStyle(
                color: Color(0xFFF4C44E),
                fontWeight: FontWeight.bold,
                fontSize: 13.5,
              ),
            ),
            Text(
              small,
              style: const TextStyle(color: Colors.white70, fontSize: 10),
            ),
          ],
        ),
      ),
    );
  }

  Widget _pillar(String title, String body) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.check_circle, size: 16, color: Color(0xFFD49A00)),
          const SizedBox(width: 8),
          Expanded(
            child: RichText(
              text: TextSpan(
                style: const TextStyle(color: Color(0xFF1E293B), fontSize: 12.5),
                children: [
                  TextSpan(
                    text: '$title: ',
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  TextSpan(text: body),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
