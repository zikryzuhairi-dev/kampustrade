import 'dart:math';

enum ScamRiskLevel { none, caution, high }

class ScamAlertResult {
  final ScamRiskLevel level;
  final String title;
  final String message;

  const ScamAlertResult({
    required this.level,
    required this.title,
    required this.message,
  });

  bool get isFlagged => level != ScamRiskLevel.none;

  static const ScamAlertResult safe = ScamAlertResult(
    level: ScamRiskLevel.none,
    title: '',
    message: '',
  );
}

/// On-device deterministic anti-scam rules for KampusTrade (zero external API).
/// // AI-assisted: Google Antigravity, see AI Log #6
class ScamShield {
  static final Random _secureRandom = Random.secure();

  static final RegExp _emailRegex = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');
  static final RegExp _matricRegex = RegExp(r'^[A-Za-z]{1,3}\d{4,7}$');

  // High-risk Malaysian campus scam phrases (upfront deposit / pre-payment)
  static final RegExp _depositPattern = RegExp(
    r'\b(deposit|depo|booking\s*fee|bayar\s*dulu|bank\s*in\s*dulu|transfer\s*dulu|pay\s*first|prepay|down\s*payment|downpayment|tng\s*dulu|duitnow\s*dulu|send\s*money\s*first|advance\s*payment)\b',
    caseSensitive: false,
  );

  // External links / phishing shorteners
  static final RegExp _urlPattern = RegExp(
    r'(https?://\S+|www\.\S+|\b(bit\.ly|tinyurl\.com|cutt\.ly|shorturl\.at)/\S*)',
    caseSensitive: false,
  );

  // Off-app chat migration attempts
  static final RegExp _offAppPattern = RegExp(
    r'\b(wa\.me|t\.me|whatsapp|telegram|pm\s*ws|ws\s*saya|chat\s*on\s*ws)\b',
    caseSensitive: false,
  );

  static const List<String> reportReasons = [
    'Asked for upfront deposit before meetup',
    'Suspected fake or counterfeit listing',
    'Suspicious external link or phishing',
    'No-show or ghosting at campus meetup',
    'Harassment or inappropriate content',
  ];

  static bool isValidEmailFormat(String email) {
    return _emailRegex.hasMatch(email.trim());
  }

  /// Checks Malaysian higher-education campus email domains (e.g. @ocean.umt.edu.my).
  static bool isCampusEmail(String email) {
    final normalized = email.trim().toLowerCase();
    return isValidEmailFormat(normalized) && normalized.endsWith('.edu.my');
  }

  /// Checks standard university Matric ID format (e.g. S76229, UK12345).
  static bool isValidMatricId(String matricId) {
    return _matricRegex.hasMatch(matricId.trim());
  }

  /// Generates a secure 4-digit campus meetup handover PIN (1000..9999).
  static String generateHandoverCode() {
    final code = 1000 + _secureRandom.nextInt(9000);
    return code.toString();
  }

  /// Scans a chat message locally for common university marketplace scam patterns.
  static ScamAlertResult analyzeMessage(String text) {
    final trimmed = text.trim();
    if (trimmed.isEmpty) return ScamAlertResult.safe;

    if (_depositPattern.hasMatch(trimmed)) {
      return const ScamAlertResult(
        level: ScamRiskLevel.high,
        title: 'Upfront Payment Alert',
        message:
            'Never pay deposits or transfer money before inspecting the item in person at a Campus Safe-Zone.',
      );
    }

    if (_urlPattern.hasMatch(trimmed)) {
      return const ScamAlertResult(
        level: ScamRiskLevel.high,
        title: 'External Link Warning',
        message:
            'Be cautious with external links. Never enter banking passwords or TAC/OTP codes on unknown sites.',
      );
    }

    if (_offAppPattern.hasMatch(trimmed)) {
      return const ScamAlertResult(
        level: ScamRiskLevel.caution,
        title: 'Keep Deals Inside KampusTrade',
        message:
            'Stay in KampusTrade chat and use the 4-digit Meetup PIN so your trade stays protected.',
      );
    }

    return ScamAlertResult.safe;
  }
}
