import 'dart:io';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:permission_handler/permission_handler.dart';
import '../models/models.dart';
import '../state/app_state.dart';
import 'video_kyc_screen.dart';

class AstrologerKycScreen extends StatefulWidget {
  final String prefillName;
  final String prefillEmail;
  final bool isGoogleVerified;

  const AstrologerKycScreen({
    super.key,
    this.prefillName = '',
    this.prefillEmail = '',
    this.isGoogleVerified = false,
  });

  @override
  State<AstrologerKycScreen> createState() => _AstrologerKycScreenState();
}

class _AstrologerKycScreenState extends State<AstrologerKycScreen> {
  int _currentStep = 0;
  final ImagePicker _imagePicker = ImagePicker();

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
  final _govtIdCtrl = TextEditingController();
  final _panCtrl = TextEditingController();
  final _bankHolderCtrl = TextEditingController();
  final _bankAccountCtrl = TextEditingController();
  final _ifscCtrl = TextEditingController();
  final _upiCtrl = TextEditingController();

  // Step 3A: Separate Profile Picture (Upload) & Live Photo (Camera Capture)
  UploadedDocument? _profilePhoto;
  UploadedDocument? _livePhoto;
  VideoKycRecord? _videoKyc;

  // Step 3B: Identity & Qualification Documents
  static const List<String> _requiredDocs = [
    'Government Photo ID (Passport / DL / Voter ID)',
    'PAN Card Copy',
    'Astrology Certificate / Degree',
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
    _govtIdCtrl.dispose();
    _panCtrl.dispose();
    _bankHolderCtrl.dispose();
    _bankAccountCtrl.dispose();
    _ifscCtrl.dispose();
    _upiCtrl.dispose();
    super.dispose();
  }

  /// Upload Profile Picture from Phone Gallery (Public Display Photo)
  Future<void> _uploadProfilePicture() async {
    try {
      final XFile? picked = await _imagePicker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 1080,
        imageQuality: 85,
      );
      if (picked == null) return;
      final size = await picked.length();
      if (!mounted) return;
      setState(() {
        _profilePhoto = UploadedDocument(
          docType: 'Profile Picture (Uploaded)',
          fileName: picked.name,
          sizeBytes: size,
          localPath: picked.path,
          uploadedAt: DateTime.now(),
          isLiveCaptured: false,
        );
      });
    } catch (e) {
      if (!mounted) return;
      _showSnack('Could not pick profile image: $e');
    }
  }

  /// Capture Live KYC Photo directly from Front Camera (Gallery disabled)
  Future<void> _captureLiveKycPhoto() async {
    try {
      if (!kIsWeb) {
        final camStatus = await Permission.camera.request();
        if (camStatus.isPermanentlyDenied) {
          if (!mounted) return;
          _showPermissionSettingsDialog(
            'Camera Permission Required',
            'Please allow Camera access in App Settings to capture your live KYC verification photo.',
          );
          return;
        }
        if (!camStatus.isGranted) {
          if (!mounted) return;
          _showSnack('Camera permission is required to capture your live photo.');
          return;
        }
      }

      final XFile? captured = await _imagePicker.pickImage(
        source: ImageSource.camera,
        preferredCameraDevice: CameraDevice.front,
        maxWidth: 1080,
        imageQuality: 85,
      );
      if (captured == null) return;
      final size = await captured.length();
      if (!mounted) return;
      setState(() {
        _livePhoto = UploadedDocument(
          docType: 'Live Verification Photo (Captured)',
          fileName: 'live_kyc_${DateTime.now().millisecondsSinceEpoch}.jpg',
          sizeBytes: size,
          localPath: captured.path,
          uploadedAt: DateTime.now(),
          isLiveCaptured: true,
        );
      });
    } catch (e) {
      if (!mounted) return;
      _showSnack('Could not open camera: $e');
    }
  }


  /// Automated Guided Video KYC (Blink + Head Turn + Spoken OTP + ID Hold)
  Future<void> _startVideoKyc() async {
    final result = await Navigator.push<VideoKycRecord>(
      context,
      MaterialPageRoute(
        builder: (_) => VideoKycRecorderScreen(applicantName: _nameCtrl.text.trim()),
      ),
    );
    if (result == null || !mounted) return;
    setState(() {
      _videoKyc = result;
      // Also auto-fill live photo from Video KYC frame if not captured yet
      if (_livePhoto == null && result.frameSnapshotPath != null) {
        _livePhoto = UploadedDocument(
          docType: 'Live Verification Photo (Video KYC Frame)',
          fileName: 'video_kyc_frame_${result.spokenOtpCode}.jpg',
          sizeBytes: 245000,
          localPath: result.frameSnapshotPath,
          uploadedAt: result.recordedAt,
          isLiveCaptured: true,
        );
      }
    });
    _showSnack('Automated Video KYC completed (Liveness ${result.livenessScore}%).');
  }

  Future<void> _pickRealDocument(String docType) async {
    try {
      final PlatformFile? file = await FilePicker.pickFile(
        type: FileType.custom,
        allowedExtensions: ['pdf', 'jpg', 'jpeg', 'png'],
      );
      if (file == null) return;
      final int size = file.lengthSync() ?? (await file.length()) ?? 0;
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

  void _attachDemoDocsOnly() {
    setState(() {
      for (final d in _requiredDocs) {
        final safeName = d.toLowerCase().replaceAll(RegExp(r'[^a-z0-9]+'), '_');
        _uploadedDocs[d] = UploadedDocument(
          docType: d,
          fileName: 'sample_$safeName.pdf',
          sizeBytes: 248320,
          uploadedAt: DateTime.now(),
        );
      }
      _profilePhoto ??= UploadedDocument(
        docType: 'Profile Picture (Uploaded)',
        fileName: 'sample_profile_photo.jpg',
        sizeBytes: 192400,
        uploadedAt: DateTime.now(),
        isLiveCaptured: false,
      );
      _livePhoto ??= UploadedDocument(
        docType: 'Live Verification Photo (Captured)',
        fileName: 'sample_live_capture.jpg',
        sizeBytes: 274100,
        uploadedAt: DateTime.now(),
        isLiveCaptured: true,
      );
      _videoKyc ??= VideoKycRecord(
        spokenOtpCode: '7391',
        durationSeconds: 10,
        livenessScore: 98,
        completedChecks: const [
          'Face Centered & Eye Blink Liveness Verified',
          'Left & Right Head Turn Verified',
          'Govt ID Held Near Face + Spoken OTP (7391)',
        ],
        recordedAt: DateTime.now(),
      );
      _consentChecked = true;
    });
  }

  void _fillDemoProfileAndKyc() {
    setState(() {
      if (_nameCtrl.text.trim().isEmpty) _nameCtrl.text = 'Acharya Kunal Mishra';
      if (_emailCtrl.text.trim().isEmpty) _emailCtrl.text = 'kunal.astro@gmail.com';
      _phoneCtrl.text = '+91 98712 34098';
      _bioCtrl.text = 'Certified Vedic Astrologer & Vastu expert with 8 years consultation experience.';
      _expCtrl.text = '8';
      _rateCtrl.text = '18';
      _govtIdCtrl.text = 'DL-042022004821';
      _panCtrl.text = 'BKMPM4821R';
      _bankHolderCtrl.text = _nameCtrl.text;
      _bankAccountCtrl.text = '50100294817263';
      _ifscCtrl.text = 'HDFC0001204';
      _upiCtrl.text = 'kunal.mishra@okhdfcbank';
    });
    _showSnack('Sample Astrologer KYC details filled for quick testing.');
  }

  void _showPermissionSettingsDialog(String title, String message) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          FilledButton(
            onPressed: () {
              Navigator.pop(ctx);
              openAppSettings();
            },
            child: const Text('Open Settings'),
          ),
        ],
      ),
    );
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
      final govtId = _govtIdCtrl.text.trim();
      final pan = _panCtrl.text.trim().toUpperCase();
      final panRegex = RegExp(r'^[A-Z]{5}[0-9]{4}[A-Z]$');

      if (govtId.length < 6) {
        _showSnack('Enter a valid Government Photo ID Number.');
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
      if (_profilePhoto == null) {
        _showSnack('Please upload your Profile Picture from Gallery.');
        return false;
      }
      if (_livePhoto == null) {
        _showSnack('Please capture your Live Verification Photo using the Camera.');
        return false;
      }
      if (_videoKyc == null) {
        _showSnack('Please complete the Automated Video KYC verification.');
        return false;
      }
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
      govtIdNumber: _govtIdCtrl.text.trim().toUpperCase(),
      panNumber: _panCtrl.text.trim().toUpperCase(),
      bankHolderName: _bankHolderCtrl.text.trim(),
      bankAccountNumber: _bankAccountCtrl.text.trim(),
      ifscCode: _ifscCtrl.text.trim().toUpperCase(),
      upiId: _upiCtrl.text.trim(),
      profilePhoto: _profilePhoto,
      livePhoto: _livePhoto,
      videoKyc: _videoKyc,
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

  Widget _buildPhotoPreview(UploadedDocument? doc, {required bool isCircle, required IconData fallbackIcon}) {
    final path = doc?.localPath;
    if (!kIsWeb && path != null && File(path).existsSync()) {
      final img = Image.file(
        File(path),
        width: 58,
        height: 58,
        fit: BoxFit.cover,
      );
      return isCircle
          ? ClipOval(child: img)
          : ClipRRect(borderRadius: BorderRadius.circular(10), child: img);
    }
    return Container(
      width: 58,
      height: 58,
      decoration: BoxDecoration(
        color: doc != null ? Colors.green.shade50 : Colors.grey.shade100,
        shape: isCircle ? BoxShape.circle : BoxShape.rectangle,
        borderRadius: isCircle ? null : BorderRadius.circular(10),
        border: Border.all(
          color: doc != null ? Colors.green : Colors.grey.shade300,
        ),
      ),
      child: Icon(
        doc != null ? Icons.check_circle : fallbackIcon,
        color: doc != null ? Colors.green : const Color(0xFF0F172A),
        size: 28,
      ),
    );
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
              style: TextStyle(color: Color(0xFFE5B23E), fontSize: 12),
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
                      backgroundColor: const Color(0xFF0F172A),
                      foregroundColor: const Color(0xFFE5B23E),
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
                  readOnly: widget.isGoogleVerified,
                  keyboardType: TextInputType.emailAddress,
                  decoration: InputDecoration(
                    labelText: widget.isGoogleVerified
                        ? 'Verified Gmail Address (Google Auth) *'
                        : 'Email Address *',
                    suffixIcon: widget.isGoogleVerified
                        ? const Icon(Icons.verified, color: Colors.green)
                        : null,
                    border: const OutlineInputBorder(),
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
                    return FilterChip(
                      label: Text(s, style: const TextStyle(fontSize: 12)),
                      selected: _selectedSpecialties.contains(s),
                      selectedColor: const Color(0xFFE5B23E),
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
                    return FilterChip(
                      label: Text(l, style: const TextStyle(fontSize: 12)),
                      selected: _selectedLanguages.contains(l),
                      selectedColor: const Color(0xFFE5B23E),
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
                  controller: _govtIdCtrl,
                  textCapitalization: TextCapitalization.characters,
                  decoration: const InputDecoration(
                    labelText: 'Government Photo ID Number (Passport / DL / Voter ID) *',
                    border: OutlineInputBorder(),
                    isDense: true,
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

          // STEP 3: SEPARATE PROFILE PICTURE (UPLOAD) + LIVE PHOTO (CAPTURE) + DOCS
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
                      '1. Photos (Required)',
                      style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                    ),
                    TextButton.icon(
                      onPressed: _attachDemoDocsOnly,
                      icon: const Icon(Icons.bolt, size: 16),
                      label: const Text('Demo Fill All', style: TextStyle(fontSize: 12)),
                    ),
                  ],
                ),

                // A. PROFILE PICTURE — UPLOAD FROM GALLERY
                Card(
                  margin: const EdgeInsets.only(bottom: 10),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                    side: BorderSide(
                      color: _profilePhoto != null ? Colors.green : Colors.grey.shade300,
                    ),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Row(
                      children: [
                        _buildPhotoPreview(
                          _profilePhoto,
                          isCircle: true,
                          fallbackIcon: Icons.account_circle_outlined,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Profile Picture (Upload) *',
                                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13.5),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                _profilePhoto != null
                                    ? '${_profilePhoto!.fileName} (${_profilePhoto!.readableSize})'
                                    : 'Upload a clear display photo from Gallery (shown to users).',
                                style: TextStyle(
                                  fontSize: 11,
                                  color: _profilePhoto != null
                                      ? Colors.green.shade700
                                      : Colors.grey.shade600,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 6),
                        OutlinedButton.icon(
                          onPressed: _uploadProfilePicture,
                          icon: const Icon(Icons.photo_library_outlined, size: 16),
                          label: Text(_profilePhoto != null ? 'Change' : 'Upload'),
                          style: OutlinedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                // B. LIVE VERIFICATION PHOTO — CAMERA CAPTURE ONLY
                Card(
                  margin: const EdgeInsets.only(bottom: 16),
                  color: const Color(0xFFFFFDF5),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                    side: BorderSide(
                      color: _livePhoto != null ? Colors.green : const Color(0xFFE5B23E),
                      width: 1.4,
                    ),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Row(
                      children: [
                        _buildPhotoPreview(
                          _livePhoto,
                          isCircle: false,
                          fallbackIcon: Icons.camera_front_outlined,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  const Expanded(
                                    child: Text(
                                      'Live KYC Photo (Capture) *',
                                      style: TextStyle(
                                          fontWeight: FontWeight.bold, fontSize: 13.5),
                                    ),
                                  ),
                                  if (_livePhoto != null)
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 6, vertical: 2),
                                      decoration: BoxDecoration(
                                        color: Colors.green,
                                        borderRadius: BorderRadius.circular(6),
                                      ),
                                      child: const Text(
                                        'LIVE',
                                        style: TextStyle(
                                            color: Colors.white,
                                            fontSize: 9,
                                            fontWeight: FontWeight.bold),
                                      ),
                                    ),
                                ],
                              ),
                              const SizedBox(height: 2),
                              Text(
                                _livePhoto != null
                                    ? 'Captured live at ${DateFormat('hh:mm:ss a').format(_livePhoto!.uploadedAt)} (${_livePhoto!.readableSize})'
                                    : 'Must be captured live using your front camera (gallery upload disabled).',
                                style: TextStyle(
                                  fontSize: 11,
                                  color: _livePhoto != null
                                      ? Colors.green.shade800
                                      : Colors.grey.shade700,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 6),
                        FilledButton.icon(
                          onPressed: _captureLiveKycPhoto,
                          icon: const Icon(Icons.camera_alt, size: 16),
                          label: Text(_livePhoto != null ? 'Retake' : 'Capture'),
                          style: FilledButton.styleFrom(
                            backgroundColor: const Color(0xFF0F172A),
                            foregroundColor: const Color(0xFFE5B23E),
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),


                // C. AUTOMATED VIDEO KYC (GUIDED LIVENESS + SPOKEN OTP)
                Card(
                  margin: const EdgeInsets.only(bottom: 16),
                  color: const Color(0xFFF0F9FF),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                    side: BorderSide(
                      color: _videoKyc != null ? Colors.green : const Color(0xFF0F172A),
                      width: 1.4,
                    ),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Row(
                      children: [
                        Container(
                          width: 58,
                          height: 58,
                          decoration: BoxDecoration(
                            color: _videoKyc != null
                                ? Colors.green.shade50
                                : const Color(0xFF0F172A),
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(
                              color: _videoKyc != null
                                  ? Colors.green
                                  : const Color(0xFFE5B23E),
                            ),
                          ),
                          child: Icon(
                            _videoKyc != null
                                ? Icons.verified_rounded
                                : Icons.video_camera_front_rounded,
                            color: _videoKyc != null
                                ? Colors.green
                                : const Color(0xFFF4C44E),
                            size: 28,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Automated Video KYC (10s) *',
                                style: TextStyle(
                                    fontWeight: FontWeight.bold, fontSize: 13.5),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                _videoKyc != null
                                    ? 'Passed • Liveness ${_videoKyc!.livenessScore}% • Code ${_videoKyc!.spokenOtpCode} (${_videoKyc!.durationSeconds}s)'
                                    : 'Guided blink, head-turn & spoken OTP liveness check with your Govt ID.',
                                style: TextStyle(
                                  fontSize: 11,
                                  color: _videoKyc != null
                                      ? Colors.green.shade800
                                      : Colors.grey.shade700,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 6),
                        FilledButton.icon(
                          onPressed: _startVideoKyc,
                          icon: const Icon(Icons.videocam, size: 16),
                          label: Text(_videoKyc != null ? 'Redo' : 'Start'),
                          style: FilledButton.styleFrom(
                            backgroundColor: const Color(0xFF0F172A),
                            foregroundColor: const Color(0xFFF4C44E),
                            padding: const EdgeInsets.symmetric(
                                horizontal: 10, vertical: 8),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                const Text(
                  '2. Identity & Qualification Documents',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                ),
                const SizedBox(height: 4),
                Text(
                  'Accepted formats: PDF, JPG, PNG.',
                  style: TextStyle(fontSize: 11.5, color: Colors.grey.shade600),
                ),
                const SizedBox(height: 10),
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
                            color: uploaded != null ? Colors.green : const Color(0xFF0F172A),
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
                    'I confirm my Profile Picture, Live Captured Photo, ID, PAN & certificates are authentic for Admin KYC verification.',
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
