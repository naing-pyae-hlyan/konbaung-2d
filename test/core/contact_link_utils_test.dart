import 'package:flutter_test/flutter_test.dart';
import 'package:shwebo2d_v2/core/utils/contact_link_utils.dart';
import 'package:shwebo2d_v2/features/auth/data/models/login_resp.dart';

void main() {
  const loginContactJson = {
    'phone': '09762364038',
    'viber': '+959762364038',
    'messenger': 'https://m.me/shwebo2d',
    'telegram': 'https://t.me/shwebo2d',
  };

  late Contact contact;

  setUp(() {
    contact = Contact.fromJson(loginContactJson);
  });

  test('Contact.fromJson parses login contact payload', () {
    expect(contact.phone, '09762364038');
    expect(contact.viber, '+959762364038');
    expect(contact.messenger, 'https://m.me/shwebo2d');
    expect(contact.telegram, 'https://t.me/shwebo2d');
  });

  test('phone dial uri normalizes local Myanmar number', () {
    expect(
      ContactLinkUtils.phoneDialUri(contact.phone).toString(),
      'tel:+959762364038',
    );
  });

  test('viber uris encode international number for deep link', () {
    final uris = ContactLinkUtils.viberUris(contact.viber);

    expect(uris, hasLength(3));
    expect(uris[0].toString(), 'viber://chat?number=%2B959762364038');
    expect(uris[1].toString(), 'viber://contact?number=%2B959762364038');
    expect(uris[2].toString(), 'https://vb.me/%2B959762364038');
  });

  test('messenger uri keeps m.me link from API', () {
    expect(
      ContactLinkUtils.messengerUri(contact.messenger).toString(),
      'https://m.me/shwebo2d',
    );
  });

  test('telegram uris resolve username from API link', () {
    expect(
      ContactLinkUtils.telegramUsername(contact.telegram),
      'shwebo2d',
    );
    expect(
      ContactLinkUtils.telegramWebUri(contact.telegram).toString(),
      'https://t.me/shwebo2d',
    );

    final nativeUris = ContactLinkUtils.telegramUris(
      contact.telegram,
      includeAppScheme: true,
    );
    expect(nativeUris, hasLength(2));
    expect(nativeUris[0].toString(), 'tg://resolve?domain=shwebo2d');
    expect(nativeUris[1].toString(), 'https://t.me/shwebo2d');

    final webUris = ContactLinkUtils.telegramUris(
      contact.telegram,
      includeAppScheme: false,
    );
    expect(webUris, hasLength(1));
    expect(webUris.single.toString(), 'https://t.me/shwebo2d');
  });
}
