class ContactGuardResult {
  final String sanitizedText;
  final bool wasMasked;
  final String? warningReason;

  const ContactGuardResult({
    required this.sanitizedText,
    required this.wasMasked,
    this.warningReason,
  });
}

/// Anti-Bypass Contact Guard:
/// Blocks & masks phone numbers, emails, social handles, multi-line split numbers
/// (e.g. "99\n55\n66\n44\n22"), cross-message split numbers ("99", "55", "66", "44", "22"),
/// and spelled-out number words ("nine nine five five six six four four two two",
/// Hindi/Hinglish number words, "double nine", etc.) for both Users & Astrologers.
class ContactGuard {
  static const String _maskToken = '██████ [Contact Hidden]';

  static const Map<String, String> _wordToDigits = {
    // English single digits
    'zero': '0', 'oh': '0', 'o': '0', 'nil': '0',
    'one': '1', 'won': '1',
    'two': '2', 'to': '2', 'too': '2',
    'three': '3', 'tree': '3',
    'four': '4', 'for': '4',
    'five': '5',
    'six': '6',
    'seven': '7',
    'eight': '8', 'ate': '8',
    'nine': '9', 'niner': '9',
    // English two-digit compounds commonly used to spell phone numbers
    'ten': '10', 'eleven': '11', 'twelve': '12', 'thirteen': '13',
    'fourteen': '14', 'fifteen': '15', 'sixteen': '16', 'seventeen': '17',
    'eighteen': '18', 'nineteen': '19',
    'twenty': '20', 'thirty': '30', 'forty': '40', 'fourty': '40',
    'fifty': '50', 'sixty': '60', 'seventy': '70', 'eighty': '80', 'ninety': '90',
    // Hindi / Hinglish digits
    'shunya': '0', 'sifar': '0',
    'ek': '1', 'aik': '1',
    'do': '2', 'doo': '2',
    'teen': '3', 'tin': '3',
    'char': '4', 'chaar': '4',
    'panch': '5', 'paanch': '5',
    'che': '6', 'chhe': '6', 'chhah': '6',
    'saat': '7', 'sat': '7',
    'aath': '8', 'aat': '8',
    'nau': '9', 'no': '9', 'nou': '9',
  };

  static const Set<String> _strictSingleDigitWords = {
    'zero', 'one', 'two', 'three', 'four', 'five', 'six', 'seven', 'eight', 'nine',
    'shunya', 'ek', 'do', 'teen', 'char', 'chaar', 'panch', 'paanch',
    'che', 'chhe', 'saat', 'aath', 'nau',
    'twenty', 'thirty', 'forty', 'fourty', 'fifty', 'sixty', 'seventy', 'eighty', 'ninety',
    'double', 'triple',
  };

  static const Map<String, String> _devanagariToAscii = {
    '०': '0', '१': '1', '२': '2', '३': '3', '४': '4',
    '५': '5', '६': '6', '७': '7', '८': '8', '९': '9',
  };

  static String _normalizeNumerals(String input) {
    var out = input;
    _devanagariToAscii.forEach((k, v) {
      out = out.replaceAll(k, v);
    });
    // Strip emoji keycap combining marks (e.g. 9️⃣ -> 9)
    out = out.replaceAll('\uFE0F', '').replaceAll('\u20E3', '');
    return out;
  }

  /// Ignore normal astrology birth dates / times / rupee prices when counting raw digits
  static String _stripBenignAstrologyValues(String input) {
    var s = input;
    // Dates like 14/05/1998, 22-09-1979, 30-June-1988
    s = s.replaceAll(
        RegExp(r'\b\d{1,2}[/-]\d{1,2}[/-]\d{2,4}\b'), ' ');
    s = s.replaceAll(
        RegExp(r'\b\d{1,2}[-\s]+(?:jan|feb|mar|apr|may|jun|jul|aug|sep|sept|oct|nov|dec)[a-z]*[-\s,]+\d{2,4}\b',
            caseSensitive: false),
        ' ');
    // Times like 07:15 AM, 10:30 PM
    s = s.replaceAll(
        RegExp(r'\b\d{1,2}:\d{2}\s*(?:am|pm)?\b', caseSensitive: false), ' ');
    // Prices like ₹699, Rs 899, INR 1500
    s = s.replaceAll(
        RegExp(r'(?:₹|rs\.?|inr)\s*\d{1,5}(?:\.\d{1,2})?', caseSensitive: false),
        ' ');
    return s;
  }

  /// Extract digits spoken as words (handles "nine nine five five..." and "double nine")
  static String _extractWordDigits(String input) {
    final tokens = input
        .toLowerCase()
        .replaceAll(RegExp(r'[^a-z0-9\s]'), ' ')
        .split(RegExp(r'\s+'))
        .where((t) => t.isNotEmpty)
        .toList();

    final buf = StringBuffer();
    int strictWordHits = 0;

    for (int i = 0; i < tokens.length; i++) {
      final tok = tokens[i];
      if ((tok == 'double' || tok == 'triple') && i + 1 < tokens.length) {
        final next = tokens[i + 1];
        final d = _tokenToDigit(next);
        if (d != null) {
          final count = tok == 'double' ? 2 : 3;
          for (int c = 0; c < count; c++) {
            buf.write(d);
          }
          strictWordHits += count;
          i++;
          continue;
        }
      }
      if (_strictSingleDigitWords.contains(tok)) {
        final d = _wordToDigits[tok];
        if (d != null) {
          buf.write(d);
          strictWordHits++;
        }
      } else if (RegExp(r'^\d+$').hasMatch(tok)) {
        buf.write(tok);
      }
    }

    // Only count if there are enough strict number words or mixed digits
    if (strictWordHits >= 4 && buf.length >= 6) {
      return buf.toString();
    }
    if (strictWordHits >= 6) {
      return buf.toString();
    }
    return '';
  }

  static String? _tokenToDigit(String tok) {
    if (RegExp(r'^\d+$').hasMatch(tok)) return tok;
    return _wordToDigits[tok];
  }

  /// Check if a message is purely a short numeric / spelled-digit fragment (e.g. "99", "55", "nine nine")
  static String _extractChunkDigitsIfSuspicious(String msg) {
    final norm = _normalizeNumerals(msg).trim();
    final cleaned = _stripBenignAstrologyValues(norm).trim();
    if (cleaned.isEmpty) return '';

    // Case A: Mostly digits & whitespace/punctuation (e.g. "99", "99 55", "9-9", "99\n55")
    final lettersOnly = cleaned.replaceAll(RegExp(r'[^a-zA-Z]'), '');
    final digitsOnly = cleaned.replaceAll(RegExp(r'\D'), '');
    if (digitsOnly.isNotEmpty && lettersOnly.length <= 3) {
      // Avoid flagging a lone 4-digit birth year like "1998" unless repeated
      if (digitsOnly.length == 4 &&
          (digitsOnly.startsWith('19') || digitsOnly.startsWith('20')) &&
          !cleaned.contains('\n') &&
          !cleaned.contains(' ')) {
        return '';
      }
      return digitsOnly;
    }

    // Case B: Short spelled-out number fragment like "nine nine" or "five five"
    final words = cleaned
        .toLowerCase()
        .replaceAll(RegExp(r'[^a-z0-9\s]'), ' ')
        .split(RegExp(r'\s+'))
        .where((w) => w.isNotEmpty)
        .toList();
    if (words.isNotEmpty && words.length <= 6) {
      int digitWordCount = 0;
      final buf = StringBuffer();
      for (int i = 0; i < words.length; i++) {
        final w = words[i];
        if ((w == 'double' || w == 'triple') && i + 1 < words.length) {
          final d = _tokenToDigit(words[i + 1]);
          if (d != null) {
            final rep = w == 'double' ? 2 : 3;
            for (int r = 0; r < rep; r++) {
              buf.write(d);
            }
            digitWordCount += 2;
            i++;
            continue;
          }
        }
        if (_strictSingleDigitWords.contains(w) || RegExp(r'^\d+$').hasMatch(w)) {
          final d = _tokenToDigit(w);
          if (d != null) {
            buf.write(d);
            digitWordCount++;
          }
        }
      }
      if (digitWordCount == words.length && buf.isNotEmpty) {
        return buf.toString();
      }
    }

    return '';
  }

  /// Main entry point to sanitize any outgoing message in Chat / Assistant / Live
  static ContactGuardResult sanitize(
    String rawText, {
    List<String> recentOwnMessages = const [],
  }) {
    final normalized = _normalizeNumerals(rawText);
    var sanitized = normalized;
    final List<String> reasons = [];

    // 1. Standard & obfuscated email addresses
    final emailRegex = RegExp(
      r'[a-zA-Z0-9._%+-]+\s*(?:@|\[\s*at\s*\]|\(\s*at\s*\)|\sat\s)\s*[a-zA-Z0-9.-]+\s*(?:\.|\[\s*dot\s*\]|\(\s*dot\s*\)|\sdot\s)\s*[a-zA-Z]{2,}',
      caseSensitive: false,
    );
    if (emailRegex.hasMatch(sanitized)) {
      sanitized = sanitized.replaceAll(emailRegex, _maskToken);
      reasons.add('email address');
    }

    // Catch standalone email provider mentions with handle clues (e.g. "pramod101083 gmail")
    final emailHintRegex = RegExp(
      r'\b[a-zA-Z0-9._%+-]{3,}\s+(?:gmail|yahoo|outlook|hotmail|icloud|protonmail)(?:\s*\.?\s*(?:com|in|co))?\b',
      caseSensitive: false,
    );
    if (emailHintRegex.hasMatch(sanitized)) {
      sanitized = sanitized.replaceAll(emailHintRegex, _maskToken);
      if (!reasons.contains('email address')) reasons.add('email address');
    }

    // 2. Social media / off-platform bypass URLs & keywords
    final socialRegex = RegExp(
      r'\b(?:wa\.me/\S+|t\.me/\S+|instagram\.com/\S+|facebook\.com/\S+|youtube\.com/\S+|youtu\.be/\S+|whatsapp\s*(?:me|no|number|par|pe)?|telegram\s*(?:id|me)?|insta\s*(?:id|handle|pe|par)?|dm\s+me\s+on|call\s+me\s+(?:at|on))\b',
      caseSensitive: false,
    );
    if (socialRegex.hasMatch(sanitized)) {
      sanitized = sanitized.replaceAll(socialRegex, _maskToken);
      reasons.add('external contact / social handle');
    }

    // 3. Direct or spaced/multi-line phone numbers inside THIS single message
    // e.g. "9876543210", "+91 98765-43210", "99\n55\n66\n44\n22", "9 8 7 6 5 4 3 2 1 0"
    final benignStripped = _stripBenignAstrologyValues(sanitized);
    final allDigitsInMsg = benignStripped.replaceAll(RegExp(r'\D'), '');
    if (allDigitsInMsg.length >= 7) {
      // Mask any digit-heavy spans (including multi-line digit blocks)
      final multiLinePhoneRegex = RegExp(r'(?:\+?\d[\d\s\-\.\(\)\/\n]{5,}\d)');
      if (multiLinePhoneRegex.hasMatch(sanitized)) {
        sanitized = sanitized.replaceAll(multiLinePhoneRegex, _maskToken);
      } else {
        sanitized = _maskToken;
      }
      reasons.add('phone number');
    }

    // 4. Spelled-out number words in THIS single message
    // e.g. "nine nine five five six six four four two two"
    final wordDigits = _extractWordDigits(benignStripped);
    if (wordDigits.length >= 6) {
      sanitized = _maskToken;
      if (!reasons.contains('phone number')) reasons.add('spelled-out phone number');
    }

    // 5. Cross-message split phone number detection!
    // e.g., Message 1: "99", Message 2: "55", Message 3: "66", Message 4: "44", Message 5: "22"
    if (reasons.isEmpty) {
      final currentChunk = _extractChunkDigitsIfSuspicious(sanitized);
      if (currentChunk.isNotEmpty) {
        final recentWindow = recentOwnMessages.length > 6
            ? recentOwnMessages.sublist(recentOwnMessages.length - 6)
            : recentOwnMessages;
        final rollingBuf = StringBuffer();
        int suspiciousMsgCount = 0;
        for (final prev in recentWindow) {
          final prevChunk = _extractChunkDigitsIfSuspicious(prev);
          if (prevChunk.isNotEmpty) {
            rollingBuf.write(prevChunk);
            suspiciousMsgCount++;
          }
        }
        rollingBuf.write(currentChunk);
        suspiciousMsgCount++;

        // If 3+ consecutive/recent numeric chunks accumulate >= 6 digits, mask it!
        if (suspiciousMsgCount >= 3 && rollingBuf.length >= 6) {
          sanitized = _maskToken;
          reasons.add('split phone number across messages');
        }
      }
    }

    if (reasons.isEmpty) {
      return ContactGuardResult(
        sanitizedText: rawText,
        wasMasked: false,
      );
    }

    return ContactGuardResult(
      sanitizedText: sanitized,
      wasMasked: true,
      warningReason:
          'Blocked ${reasons.join(" & ")}: Sharing personal contact details is prohibited on Astro With You.',
    );
  }
}
