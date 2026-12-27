import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:porter/theme/porter_theme.dart';

/// The app keeps its own copy of the console's colours. This fails when one
/// side changes without the other.
void main() {
  final css = File('../web/src/app/globals.css').readAsStringSync();
  final dark = RegExp(r'\.dark \{(.*?)\}', dotAll: true).firstMatch(css)![1]!;

  const copied = {
    'background': PorterColors.background,
    'foreground': PorterColors.foreground,
    'card': PorterColors.card,
    'muted': PorterColors.muted,
    'muted-foreground': PorterColors.mutedForeground,
    'border': PorterColors.border,
    'input': PorterColors.input,
    'primary': PorterColors.primary,
    'destructive': PorterColors.destructive,
    'warning': PorterColors.warning,
    'success': PorterColors.success,
  };

  for (final MapEntry(key: name, value: color) in copied.entries) {
    test('$name is the console\'s', () {
      final hex = RegExp('--$name: #([0-9a-f]{6});').firstMatch(dark)?[1];

      expect(hex, isNotNull, reason: '--$name is not a hex colour in .dark');
      expect(color, Color(int.parse('ff$hex', radix: 16)));
    });
  }
}
