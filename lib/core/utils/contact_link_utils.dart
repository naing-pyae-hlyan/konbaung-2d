/// Builds platform launch URIs from login `contact` payload values.
class ContactLinkUtils {
  ContactLinkUtils._();

  static String normalizePhone(String? raw) {
    if (raw == null || raw.trim().isEmpty) return '';

    var value = raw.trim().replaceAll(RegExp(r'[\s\-()]'), '');
    if (value.startsWith('+')) return value;

    if (value.startsWith('00')) {
      return '+${value.substring(2)}';
    }
    if (value.startsWith('09')) {
      return '+95${value.substring(1)}';
    }
    if (value.startsWith('959')) {
      return '+$value';
    }
    if (value.startsWith('95')) {
      return '+$value';
    }

    return value;
  }

  static String? telegramUsername(String? raw) {
    if (raw == null || raw.trim().isEmpty) return null;

    final value = raw.trim();
    final uri = Uri.tryParse(value);
    if (uri != null &&
        uri.hasAuthority &&
        uri.host.contains('t.me') &&
        uri.pathSegments.isNotEmpty) {
      return uri.pathSegments.first.replaceAll('@', '');
    }

    final withoutScheme = value
        .replaceFirst(RegExp(r'^https?://'), '')
        .replaceFirst(RegExp(r'^t\.me/'), '')
        .replaceFirst('@', '');

    if (withoutScheme.contains('/')) return null;
    return withoutScheme.isEmpty ? null : withoutScheme;
  }

  static Uri phoneDialUri(String? phone) {
    return Uri.parse('tel:${normalizePhone(phone)}');
  }

  static List<Uri> viberUris(String? viber) {
    final normalized = normalizePhone(viber);
    if (normalized.isEmpty) return [];

    final encodedNumber = Uri.encodeComponent(normalized.replaceAll("+", ""));
    return [
      Uri.parse('https://viber.me/$encodedNumber'),
      // Uri.parse('viber://chat?number=$encodedNumber'),
      // Uri.parse('viber://contact?number=$encodedNumber'),
    ];
  }

  static Uri messengerUri(String? messenger) {
    final value = messenger?.trim() ?? '';
    if (value.isEmpty) return Uri();

    if (value.startsWith('http://') || value.startsWith('https://')) {
      return Uri.parse(value);
    }
    if (value.startsWith('m.me/')) {
      return Uri.parse('https://$value');
    }
    if (value.contains('facebook.com') || value.contains('messenger.com')) {
      return Uri.parse(
        'https://${value.replaceFirst(RegExp(r'^https?://'), '')}',
      );
    }
    return Uri.parse('https://m.me/${value.replaceFirst('@', '')}');
  }

  static Uri telegramWebUri(String? telegram) {
    final username = telegramUsername(telegram);
    if (username != null) {
      return Uri.parse('https://t.me/$username');
    }

    final value = telegram?.trim() ?? '';
    if (value.startsWith('http://') || value.startsWith('https://')) {
      return Uri.parse(value);
    }
    if (value.startsWith('t.me/')) {
      return Uri.parse('https://$value');
    }
    return Uri.parse('https://t.me/${value.replaceFirst('@', '')}');
  }

  static List<Uri> telegramUris(
    String? telegram, {
    required bool includeAppScheme,
  }) {
    final webUri = telegramWebUri(telegram);
    final username = telegramUsername(telegram);

    return [
      if (includeAppScheme && username != null)
        Uri.parse('tg://resolve?domain=$username'),
      webUri,
    ];
  }
}
