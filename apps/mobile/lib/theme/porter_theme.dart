import 'package:material_ui/material_ui.dart';

/// The web console's colours, copied from `apps/web/src/app/globals.css`.
///
/// Grey for everything that is not asking for attention, colour only where
/// something is.
abstract final class PorterColors {
  static const background = Color(0xFF101216);
  static const foreground = Color(0xFFE7E9EE);
  static const card = Color(0xFF181B21);
  static const muted = Color(0xFF1E222A);
  static const mutedForeground = Color(0xFF9AA1AD);

  /// Dividers only: too faint for the edge of a field.
  static const border = Color(0xFF252932);

  /// Field edges, 3:1 against the page and a card (WCAG 1.4.11).
  static const input = Color(0xFF616978);

  /// The one main action and focus.
  static const primary = Color(0xFFFF8A3D);

  /// Late, or gone wrong.
  static const destructive = Color(0xFFFF6B5B);

  /// Waiting.
  static const warning = Color(0xFFFFB020);

  /// Done.
  static const success = Color(0xFF4CC38A);
}

/// The console's fonts, bundled with the app (see `pubspec.yaml`).
abstract final class PorterFonts {
  static const sans = 'Inter';

  /// Times, counters and codes: every digit has the same width, so columns
  /// line up.
  static const mono = 'JetBrains Mono';
}

const _radius = BorderRadius.all(Radius.circular(8));

/// Material's names for the colours above. Widgets ask the theme for a role
/// ("the error colour") and never name a colour themselves.
const _colors = ColorScheme.dark(
  surface: PorterColors.background,
  onSurface: PorterColors.foreground,
  onSurfaceVariant: PorterColors.mutedForeground,
  surfaceContainerLow: PorterColors.card,
  surfaceContainer: PorterColors.card,
  surfaceContainerHigh: PorterColors.card,
  surfaceContainerHighest: PorterColors.muted,
  primary: PorterColors.primary,
  onPrimary: PorterColors.background,
  secondary: PorterColors.muted,
  onSecondary: PorterColors.foreground,
  error: PorterColors.destructive,
  onError: PorterColors.background,
  outline: PorterColors.input,
  outlineVariant: PorterColors.border,
);

/// The app's one theme, dark like the console.
final porterTheme = ThemeData(
  colorScheme: _colors,
  fontFamily: PorterFonts.sans,
  // Material tints the bar once content scrolls under it. The console's bar
  // stays flat.
  appBarTheme: const AppBarTheme(scrolledUnderElevation: 0),
  inputDecorationTheme: const InputDecorationTheme(
    border: OutlineInputBorder(borderRadius: _radius),
  ),
  filledButtonTheme: FilledButtonThemeData(
    style: FilledButton.styleFrom(
      shape: const RoundedRectangleBorder(borderRadius: _radius),
    ),
  ),
);
