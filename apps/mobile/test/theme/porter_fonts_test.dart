import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:porter/theme/porter_theme.dart';

void main() {
  // A family missing from pubspec.yaml is not an error: the text is silently
  // drawn in the system font.
  testWidgets('the fonts the theme names are bundled', (tester) async {
    final manifest =
        jsonDecode(await rootBundle.loadString('FontManifest.json')) as List;
    final families = [for (final font in manifest) (font as Map)['family']];

    expect(families, containsAll([PorterFonts.sans, PorterFonts.mono]));
    expect(porterTheme.textTheme.bodyMedium!.fontFamily, PorterFonts.sans);
  });
}
