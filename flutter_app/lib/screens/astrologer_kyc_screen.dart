import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import '../models/models.dart';
import '../state/app_state.dart';

class AstrologerKycScreen extends StatefulWidget {
  final String prefillName;
  final String prefillEmail;

  const AstrologerKycScreen({
    super.key,
    this.prefillName = '',
    this.prefillEmail = '',
  });

  @override
  State<AstrologerKycScreen> createState() => _AstrologerKycScreenState();
}

class _AstrologerKycScreenState extends State<AstrologerKycScreen> {
  int _currentStep = 0;

  // Step 1: Profile
  late final TextEditingController _nameCtrl;
  late final TextEditingController _emailCtrl;
  final _phoneCtrl = TextEditingController();
  final _bioCtrl = TextEditingController();
  final _expCtrl = TextEditingController(text: '5');
  final _rateCtrl = TextEditingController(text: '15');

  final Set<String> _selectedSpecialties = {'Vedic', 'Kundli'};
  final Set<String> _selectedLanguages = {'Hindi', 'English'};

  static const _allSpecialties = [
    'Vedic', 'Kundli', 'Tarot', 'Numerology', 'Vastu', 'KP', 'Career', 'Love'
  ];
  static const _allLanguages = [
    'Hindi', 'English', 'Sanskrit', 'Marathi', 'Gujarati', 'Tamil', 'Punjabi', 'Bengali'
  ];

  // Step 2: KYC & Bank Details
  final _aadhaarCtrl = TextEditingController();
  final _panCtrl = TextEditingController();
  final _bankHolderCtrl = TextEditingController();
  final _bankAccountCtrl = TextEditingController();
  final _ifscCtrl = TextEditingController();
  final _upiCtrl = TextEditingController();

  // Step 3: Mandatory Documents
  static const List<String> _requiredDocs = [
    'Government ID (Aadhaar / Passport)',
    'PAN Card Copy',
    'Astrology Certificate / Degree',
    'Live Selfie / Profile Photo',
  ];
  final Map<String, UploadedDocument> _uploadedDocs = {};
  bool _consentChecked = false;

  @override
  void initState() {
    super.initState();
    _nameCtrl = TextEditingController(text: widget.prefillName);
    _emailCtrl = TextEditingController(text: widget.prefillEmail);
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    _phoneCtrl.dispose();
    _bioCtrl.dispose();
    _expCtrl.dispose();
    _rateCtrl.dispose();
    _aadhaarCtrl.dispose();
    _panCtrl.dispose();
    _bankHolderCtrl.dispose();
    _bankAccountCtrl.dispose();
    _ifscCtrl.dispose();
    _upiCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickRealDocument(String docType) async {
    try {
      final PlatformFile? file = await FilePicker.pickFile(
        type: FileType.custom,
        allowedExtensions: ['pdf', 'jpg', 'jpeg', 'png'],
      );
      if (file == null) return;
      final size = await file.length();
      if (!mounted) return;
      setState(() {
        _uploadedDocs[docType] = UploadedDocument(
          docType: docType,
          fileName: file.name,
          sizeBytes: size,
          localPath: file.path,
          uploadedAt: DateTime.now(),
        );
      });
    } catch (e) {
      if (!mounted) return;
      _showSnack('Could not open file picker: $e');
    }
  }

  void _attachDemoDocument(String docType) {
    final safeName = docType.toLowerCase().replaceAll(RegExp(r'[^a-z0-9]+'), '_');
    setState(() {
      _uploadedDocs[docType] = UploadedDocument(
        docType: docType,
        fileName: 'sample_${safeName}.pdf',
        sizeBytes: 248320,
        uploadedAt: DateTime.now(),
      );
    });
  }

  void _attachAllDemoDocs() {
    for (final d in _requiredDocs) {
      _attachDemoDocument(d);
    }
    setState(() => _consentChecked = true);
  }

  void _fillDemoProfileAndKyc() {
    setState(() {
      if (_nameCtrl.text.trim().isEmpty) _nameCtrl.text = 'Acharya Kunal Mishra';
      if (_emailCtrl.text.trim().isEmpty) _emailCtrl.text = 'kunal.astro@gmail.com';
      _phoneCtrl.text = '+91 98712 34098';
      _bioCtrl.text = 'Certified Vedic Astrologer & Vastu expert with 8 years consultation experience.';
      _expCtrl.text = '8';
      _rateCtrl.text = '18';
      _aadhaarCtrl.text = '519283746501';
      _panCtrl.text = 'BKMPM4821R';
      _bankHolderCtrl.text = _nameCtrl.text;
      _bankAccountCtrl.text = '50100294817263';
      _ifscCtrl.text = 'HDFC0001204';
      _upiCtrl.text = 'kunal.mishra@okhdfcbank';
    });
    _showSnack('Sample Astrologer KYC details filled for quick testing.');
  }

  bool _validateStep(int step) {
    if (step == 0) {
      if (_nameCtrl.text.trim().isEmpty ||
          _emailCtrl.text.trim().isEmpty ||
          _phoneCtrl.text.trim().isEmpty) {
        _showSnack('Please fill Full Name, Email, and Mobile Number.');
        return false;
      }
      if (_selectedSpecialties.isEmpty || _selectedLanguages.isEmpty) {
        _showSnack('Select at least one specialty and one language.');
        return false;
      }
      return true;
    }

    if (step == 1) {
      final aadhaarDigits = _aadhaarCtrl.text.replaceAll(RegExp(r'\D'), '');
      final pan = _panCtrl.text.trim().toUpperCase();
      final panRegex = RegExp(r'^[A-Z]{5}[0-9]{4}[A-Z]$');

      if (aadhaarDigits.length != 12) {
        _showSnack('Enter a valid 12-digit Aadhaar Number.');
        return false;
      }
      if (!panRegex.hasMatch(pan)) {
        _showSnack('Enter a valid PAN Number (e.g. ABCDE1234F).');
        return false;
      }
      if (_bankHolderCtrl.text.trim().isEmpty ||
          _bankAccountCtrl.text.trim().length < 8 ||
          _ifscCtrl.text.trim().length < 8) {
        _showSnack('Please enter valid Bank Account & IFSC details for payouts.');
        return false;
      }
      return true;
    }

    if (step == 2) {
      for (final req in _requiredDocs) {
        if (!_uploadedDocs.containsKey(req)) {
          _showSnack('Please upload: $req');
          return false;
        }
      }
      if (!_consentChecked) {
        _showSnack('Please confirm the KYC verification declaration.');
        return false;
      }
      return true;
    }
    return true;
  }

  void _submitApplication() {
    if (!_validateStep(0) || !_validateStep(1) || !_validateStep(2)) return;

    final app = AstrologerKycApplication(
      id: 'kyc_${DateTime.now().millisecondsSinceEpoch}',
      fullName: _nameCtrl.text.trim(),
      email: _emailCtrl.text.trim().toLowerCase(),
      phone: _phoneCtrl.text.trim(),
      bio: _bioCtrl.text.trim().isEmpty
          ? 'Verified Vedic Astrology consultant.'
          : _bioCtrl.text.trim(),
      specialties: _selectedSpecialties.toList(),
      languages: _selectedLanguages.toList(),
      experienceYears: int.tryParse(_expCtrl.text.trim()) ?? 3,
      requestedRatePerMin: double.tryParse(_rateCtrl.text.trim()) ?? 15.0,
      aadhaarNumber: _aadhaarCtrl.text.replaceAll(RegExp(r'\D'), ''),
      panNumber: _panCtrl.text.trim().toUpperCase(),
      bankHolderName: _bankHolderCtrl.text.trim(),
      bankAccountNumber: _bankAccountCtrl.text.trim(),
      ifscCode: _ifscCtrl.text.trim().toUpperCase(),
      upiId: _upiCtrl.text.trim(),
      documents: _uploadedDocs.values.toList(),
      status: KycStatus.pending,
      submittedAt: DateTime.now(),
    );

    AppStateScope.of(context).submitAstrologerKyc(app);
    Navigator.of(context).popUntil((route) => route.isFirst);
  }

  void _showSnack(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Astrologer Registration & KYC'),
        actions: [
          TextButton(
            onPressed: _fillDemoProfileAndKyc,
            child: const Text(
              'Auto-Fill Demo',
              style: TextStyle(color: Color(0xFFF4B400), fontSize: 12),
            ),
          ),
        ],
      ),
      body: Stepper(
        type: StepperType.horizontal,
        currentStep: _currentStep,
        onStepContinue: () {
          if (!_validateStep(_currentStep)) return;
          if (_currentStep < 2) {
            setState(() => _currentStep += 1);
          } else {
            _submitApplication();
          }
        },
        onStepCancel: () {
          if (_currentStep > 0) {
            setState(() => _currentStep -= 1);
          } else {
            Navigator.pop(context);
          }
        },
        controlsBuilder: (ctx, details) {
          return Padding(
            padding: const EdgeInsets.only(top: 18),
            child: Row(
              children: [
                Expanded(
                  child: FilledButton(
                    onPressed: details.onStepContinue,
                    style: FilledButton.styleFrom(
                      backgroundColor: const Color(0xFF1A1A2E),
                      foregroundColor: const Color(0xFFF4B400),
                      padding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                    child: Text(
                      _currentStep == 2 ? 'Submit KYC for Approval' : 'Save & Continue',
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
                if (_currentStep > 0) ...[
                  const SizedBox(width: 10),
                  OutlinedButton(
                    onPressed: details.onStepCancel,
                    child: const Text('Back'),
                  ),
                ],
              ],
            ),
          );
        },
        steps: [
          // STEP 1: PROFESSIONAL PROFILE
          Step(
            title: const Text('Profile', style: TextStyle(fontSize: 12)),
            isActive: _currentStep >= 0,
            state: _currentStep > 0 ? StepState.complete : StepState.indexed,
            content: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextField(
                  controller: _nameCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Full Name (as on ID) *',
                    border: OutlineInputBorder(),
                    isDense: true,
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _emailCtrl,
                  keyboardType: TextInputType.emailAddress,
                  decoration: const InputDecoration(
                    labelText: 'Email Address *',
                    border: OutlineInputBorder(),
                    isDense: true,
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _phoneCtrl,
                  keyboardType: TextInputType.phone,
                  decoration: const InputDecoration(
                    labelText: 'Mobile Number *',
                    border: OutlineInputBorder(),
                    isDense: true,
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _expCtrl,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          labelText: 'Experience (Yrs)',
                          border: OutlineInputBorder(),
                          isDense: true,
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: TextField(
                        controller: _rateCtrl,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          labelText: 'Expected ₹/min',
                          border: OutlineInputBorder(),
                          isDense: true,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _bioCtrl,
                  maxLines: 2,
                  decoration: const InputDecoration(
                    labelText: 'Short Bio & Astrology Lineage',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 14),
                const Text('Specialties *', style: TextStyle(fontWeight: FontWeight.bold)),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 6,
                  runSpacing: 4,
                  children: _allSpecialties.map((s) {
                    final selected = _selectedSpecialties.contains(s);
                    return FilterChip(
                      label: Text(s, style: const TextStyle(fontSize: 12)),
                      selected: selected,
                      selectedColor: const Color(0xFFF4B400),
                      onSelected: (v) {
                        setState(() {
                          if (v) {
                            _selectedSpecialties.add(s);
                          } else {
                            _selectedSpecialties.remove(s);
                          }
                        });
                      },
                    );
                  }).toList(),
                ),
                const SizedBox(height: 12),
                const Text('Languages *', style: TextStyle(fontWeight: FontWeight.bold)),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 6,
                  runSpacing: 4,
                  children: _allLanguages.map((l) {
                    final selected = _selectedLanguages.contains(l);
                    return FilterChip(
                      label: Text(l, style: const TextStyle(fontSize: 12)),
                      selected: selected,
                      selectedColor: const Color(0xFFF4B400),
                      onSelected: (v) {
                        setState(() {
                          if (v) {
                            _selectedLanguages.add(l);
                          } else {
                            _selectedLanguages.remove(l);
                          }
                        });
                      },
                    );
                  }).toList(),
                ),
              ],
            ),
          ),

          // STEP 2: IDENTITY & BANK KYC
          Step(
            title: const Text('KYC', style: TextStyle(fontSize: 12)),
            isActive: _currentStep >= 1,
            state: _currentStep > 1 ? StepState.complete : StepState.indexed,
            content: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Identity Verification (Required for Payouts & TDS)',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _aadhaarCtrl,
                  keyboardType: TextInputType.number,
                  maxLength: 12,
                  decoration: const InputDecoration(
                    labelText: '12-Digit Aadhaar Number *',
                    border: OutlineInputBorder(),
                    isDense: true,
                    counterText: '',
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _panCtrl,
                  textCapitalization: TextCapitalization.characters,
                  maxLength: 10,
                  decoration: const InputDecoration(
                    labelText: 'PAN Card Number (e.g. ABCDE1234F) *',
                    border: OutlineInputBorder(),
                    isDense: true,
                    counterText: '',
                  ),
                ),
                const SizedBox(height: 16),
                const Text(
                  'Bank & UPI Details for Weekly Settlements',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _bankHolderCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Account Holder Name *',
                    border: OutlineInputBorder(),
                    isDense: true,
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _bankAccountCtrl,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Bank Account Number *',
                    border: OutlineInputBorder(),
                    isDense: true,
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _ifscCtrl,
                  textCapitalization: TextCapitalization.characters,
                  decoration: const InputDecoration(
                    labelText: 'IFSC Code (e.g. SBIN0001420) *',
                    border: OutlineInputBorder(),
                    isDense: true,
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _upiCtrl,
                  decoration: const InputDecoration(
                    labelText: 'UPI ID (Optional, e.g. name@okaxis)',
                    border: OutlineInputBorder(),
                    isDense: true,
                  ),
                ),
              ],
            ),
          ),

          // STEP 3: DOCUMENT UPLOADS
          Step(
            title: const Text('Docs', style: TextStyle(fontSize: 12)),
            isActive: _currentStep >= 2,
            content: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Upload Verification Docs',
                      style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                    ),
                    TextButton.icon(
                      onPressed: _attachAllDemoDocs,
                      icon: const Icon(Icons.bolt, size: 16),
                      label: const Text('Attach Demo Docs', style: TextStyle(fontSize: 12)),
                    ),
                  ],
                ),
                Text(
                  'Accepted formats: PDF, JPG, PNG. Tap Upload to pick directly from your phone.',
                  style: TextStyle(fontSize: 11.5, color: Colors.grey.shade600),
                ),
                const SizedBox(height: 12),
                ..._requiredDocs.map((docType) {
                  final uploaded = _uploadedDocs[docType];
                  return Card(
                    margin: const EdgeInsets.only(bottom: 10),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                      side: BorderSide(
                        color: uploaded != null ? Colors.green : Colors.grey.shade300,
                      ),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Row(
                        children: [
                          Icon(
                            uploaded != null
                                ? Icons.check_circle
                                : Icons.upload_file_outlined,
                            color: uploaded != null ? Colors.green : const Color(0xFF1A1A2E),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  docType,
                                  style: const TextStyle(
                                      fontWeight: FontWeight.w600, fontSize: 13),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  uploaded != null
                                      ? '${uploaded.fileName} (${uploaded.readableSize})'
                                      : 'Not uploaded yet',
                                  style: TextStyle(
                                    fontSize: 11,
                                    color: uploaded != null
                                        ? Colors.green.shade700
                                        : Colors.grey.shade600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          OutlinedButton(
                            onPressed: () => _pickRealDocument(docType),
                            style: OutlinedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                            ),
                            child: Text(uploaded != null ? 'Change' : 'Upload'),
                          ),
                        ],
                      ),
                    ),
                  );
                }),
                const SizedBox(height: 6),
                CheckboxListTile(
                  value: _consentChecked,
                  onChanged: (v) => setState(() => _consentChecked = v ?? false),
                  contentPadding: EdgeInsets.zero,
                  controlAffinity: ListTileControlAffinity.leading,
                  title: const Text(
                    'I confirm all submitted ID, PAN, bank details & astrology certificates are authentic for Admin KYC verification.',
                    style: TextStyle(fontSize: 12),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
