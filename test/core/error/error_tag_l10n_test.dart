import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:reforge/core/l10n/app_localizations.dart';
import 'package:reforge/core/l10n/error_tag_l10n.dart';
import 'package:reforge/core/utils/error/error_tag.dart';

void main() {
  test('every ErrorTag resolves to a message in every locale', () {
    for (final locale in const [Locale('en'), Locale('es')]) {
      final l10n = lookupAppLocalizations(locale);

      for (final tag in ErrorTag.values) {
        expect(
          l10n.messageFor(tag),
          isNotEmpty,
          reason: 'missing ${locale.languageCode} message for ${tag.name}',
        );
      }
    }
  });
}
