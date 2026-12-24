// ignore_for_file: overridden_fields, annotate_overrides

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'package:shared_preferences/shared_preferences.dart';

const kThemeModeKey = '__theme_mode__';
SharedPreferences? _prefs;

abstract class FlutterFlowTheme {
  static Future initialize() async =>
      _prefs = await SharedPreferences.getInstance();
  static ThemeMode get themeMode {
    final darkMode = _prefs?.getBool(kThemeModeKey);
    return darkMode == null
        ? ThemeMode.system
        : darkMode
            ? ThemeMode.dark
            : ThemeMode.light;
  }

  static void saveThemeMode(ThemeMode mode) => mode == ThemeMode.system
      ? _prefs?.remove(kThemeModeKey)
      : _prefs?.setBool(kThemeModeKey, mode == ThemeMode.dark);

  static FlutterFlowTheme of(BuildContext context) {
    return Theme.of(context).brightness == Brightness.dark
        ? DarkModeTheme()
        : LightModeTheme();
  }

  @Deprecated('Use primary instead')
  Color get primaryColor => primary;
  @Deprecated('Use secondary instead')
  Color get secondaryColor => secondary;
  @Deprecated('Use tertiary instead')
  Color get tertiaryColor => tertiary;

  late Color primary;
  late Color secondary;
  late Color tertiary;
  late Color alternate;
  late Color primaryText;
  late Color secondaryText;
  late Color primaryBackground;
  late Color secondaryBackground;
  late Color accent1;
  late Color accent2;
  late Color accent3;
  late Color accent4;
  late Color success;
  late Color warning;
  late Color error;
  late Color info;

  @Deprecated('Use displaySmallFamily instead')
  String get title1Family => displaySmallFamily;
  @Deprecated('Use displaySmall instead')
  TextStyle get title1 => typography.displaySmall;
  @Deprecated('Use headlineMediumFamily instead')
  String get title2Family => typography.headlineMediumFamily;
  @Deprecated('Use headlineMedium instead')
  TextStyle get title2 => typography.headlineMedium;
  @Deprecated('Use headlineSmallFamily instead')
  String get title3Family => typography.headlineSmallFamily;
  @Deprecated('Use headlineSmall instead')
  TextStyle get title3 => typography.headlineSmall;
  @Deprecated('Use titleMediumFamily instead')
  String get subtitle1Family => typography.titleMediumFamily;
  @Deprecated('Use titleMedium instead')
  TextStyle get subtitle1 => typography.titleMedium;
  @Deprecated('Use titleSmallFamily instead')
  String get subtitle2Family => typography.titleSmallFamily;
  @Deprecated('Use titleSmall instead')
  TextStyle get subtitle2 => typography.titleSmall;
  @Deprecated('Use bodyMediumFamily instead')
  String get bodyText1Family => typography.bodyMediumFamily;
  @Deprecated('Use bodyMedium instead')
  TextStyle get bodyText1 => typography.bodyMedium;
  @Deprecated('Use bodySmallFamily instead')
  String get bodyText2Family => typography.bodySmallFamily;
  @Deprecated('Use bodySmall instead')
  TextStyle get bodyText2 => typography.bodySmall;

  String get displayLargeFamily => typography.displayLargeFamily;
  TextStyle get displayLarge => typography.displayLarge;
  String get displayMediumFamily => typography.displayMediumFamily;
  TextStyle get displayMedium => typography.displayMedium;
  String get displaySmallFamily => typography.displaySmallFamily;
  TextStyle get displaySmall => typography.displaySmall;
  String get headlineLargeFamily => typography.headlineLargeFamily;
  TextStyle get headlineLarge => typography.headlineLarge;
  String get headlineMediumFamily => typography.headlineMediumFamily;
  TextStyle get headlineMedium => typography.headlineMedium;
  String get headlineSmallFamily => typography.headlineSmallFamily;
  TextStyle get headlineSmall => typography.headlineSmall;
  String get titleLargeFamily => typography.titleLargeFamily;
  TextStyle get titleLarge => typography.titleLarge;
  String get titleMediumFamily => typography.titleMediumFamily;
  TextStyle get titleMedium => typography.titleMedium;
  String get titleSmallFamily => typography.titleSmallFamily;
  TextStyle get titleSmall => typography.titleSmall;
  String get labelLargeFamily => typography.labelLargeFamily;
  TextStyle get labelLarge => typography.labelLarge;
  String get labelMediumFamily => typography.labelMediumFamily;
  TextStyle get labelMedium => typography.labelMedium;
  String get labelSmallFamily => typography.labelSmallFamily;
  TextStyle get labelSmall => typography.labelSmall;
  String get bodyLargeFamily => typography.bodyLargeFamily;
  TextStyle get bodyLarge => typography.bodyLarge;
  String get bodyMediumFamily => typography.bodyMediumFamily;
  TextStyle get bodyMedium => typography.bodyMedium;
  String get bodySmallFamily => typography.bodySmallFamily;
  TextStyle get bodySmall => typography.bodySmall;

  Typography get typography => ThemeTypography(this);
}

/// The colours of the app. Use these instead of writing colour values in pages.
abstract class CleroColors {
  static const background = Color(0xFFF5F4F9);
  static const surface = Color(0xFFFFFFFF);
  static const ink = Color(0xFF211738);
  static const slate = Color(0xFF635B77);
  static const nightViolet = Color(0xFF3A2170);
  static const violet = Color(0xFF6B3FBF);
  /// A highlighted button on [nightViolet].
  static const highlightOnViolet = Color(0x2EFFFFFF);
  static const violetTint = Color(0xFFEEE8FA);
  static const noticeTint = Color(0xFFE6DDF7);

  /// Secondary text and dividers on [nightViolet].
  static const lilacText = Color(0xFFD9CFF0);
  static const violetLine = Color(0xFF574089);

  /// Dividers and bar track on white.
  static const line = Color(0xFFECE9F3);
  static const switchOff = Color(0xFF8A839B);
  static const airportBorder = Color(0xFFD9D0EC);
  static const danger = Color(0xFFB83232);
  static const routeDash = Color(0xFFA99BCB);
  static const panelLine = Color(0xFFE0DBEC);
  static const panelDivider = Color(0xFFD9D3E6);

  static const statusRed = Color(0xFFD64545);
  static const statusOrange = Color(0xFFE08A1E);
  static const statusGreen = Color(0xFF2F8F6B);
  static const statusRedOnViolet = Color(0xFFFF6B6B);
  static const statusOrangeOnViolet = Color(0xFFFFB547);
  static const statusGreenOnViolet = Color(0xFF5FD3A0);
}

/// The text styles of the app. Montserrat for headings, Manrope for the rest.
/// Line heights are given in points, as in the design.
abstract class CleroText {
  static const _tabular = [FontFeature.tabularFigures()];

  static TextStyle _montserrat(double size, FontWeight weight,
          {double? line}) =>
      GoogleFonts.montserrat(
        color: CleroColors.ink,
        fontSize: size,
        fontWeight: weight,
        height: line == null ? null : line / size,
        letterSpacing: 0.0,
        fontFeatures: _tabular,
      );

  static TextStyle _manrope(double size, FontWeight weight, {double? line}) =>
      GoogleFonts.manrope(
        color: CleroColors.ink,
        fontSize: size,
        fontWeight: weight,
        height: line == null ? null : line / size,
        letterSpacing: 0.0,
        fontFeatures: _tabular,
      );

  static TextStyle get pageTitle => _montserrat(28, FontWeight.w700, line: 34);
  static TextStyle get wordmark =>
      _montserrat(22, FontWeight.w700).copyWith(color: CleroColors.violet);
  static TextStyle get sectionTitle => _montserrat(18, FontWeight.w600);
  static TextStyle get cardTitle => _montserrat(20, FontWeight.w600);
  static TextStyle get sheetTitle => _montserrat(22, FontWeight.w600, line: 28);
  static TextStyle get deadlineDate =>
      _montserrat(40, FontWeight.w700, line: 48);
  static TextStyle get rowTitle => _manrope(17, FontWeight.w700, line: 24);
  static TextStyle get body => _manrope(16, FontWeight.w500, line: 24);
  static TextStyle get bodySemiBold => _manrope(16, FontWeight.w600, line: 24);
  static TextStyle get bodyBold => _manrope(16, FontWeight.w700, line: 24);
  static TextStyle get button => _manrope(17, FontWeight.w700);
  static TextStyle get help => _manrope(15, FontWeight.w400, line: 22)
      .copyWith(color: CleroColors.slate);
  static TextStyle get caption =>
      _manrope(14, FontWeight.w400).copyWith(color: CleroColors.slate);
  static TextStyle get smallCaption => _manrope(13, FontWeight.w500, line: 18)
      .copyWith(color: CleroColors.slate);
  static TextStyle get tabLabel => _manrope(12, FontWeight.w600);
}

class LightModeTheme extends FlutterFlowTheme {
  late Color primary = CleroColors.violet;
  late Color secondary = CleroColors.nightViolet;
  late Color tertiary = CleroColors.statusOrange;
  late Color alternate = CleroColors.line;
  late Color primaryText = CleroColors.ink;
  late Color secondaryText = CleroColors.slate;
  late Color primaryBackground = CleroColors.background;
  late Color secondaryBackground = CleroColors.surface;
  late Color accent1 = CleroColors.violetTint;
  late Color accent2 = CleroColors.noticeTint;
  late Color accent3 = CleroColors.airportBorder;
  late Color accent4 = const Color(0xCCFFFFFF);
  late Color success = CleroColors.statusGreen;
  late Color warning = CleroColors.statusOrange;
  late Color error = CleroColors.danger;
  late Color info = CleroColors.surface;
}

abstract class Typography {
  String get displayLargeFamily;
  TextStyle get displayLarge;
  String get displayMediumFamily;
  TextStyle get displayMedium;
  String get displaySmallFamily;
  TextStyle get displaySmall;
  String get headlineLargeFamily;
  TextStyle get headlineLarge;
  String get headlineMediumFamily;
  TextStyle get headlineMedium;
  String get headlineSmallFamily;
  TextStyle get headlineSmall;
  String get titleLargeFamily;
  TextStyle get titleLarge;
  String get titleMediumFamily;
  TextStyle get titleMedium;
  String get titleSmallFamily;
  TextStyle get titleSmall;
  String get labelLargeFamily;
  TextStyle get labelLarge;
  String get labelMediumFamily;
  TextStyle get labelMedium;
  String get labelSmallFamily;
  TextStyle get labelSmall;
  String get bodyLargeFamily;
  TextStyle get bodyLarge;
  String get bodyMediumFamily;
  TextStyle get bodyMedium;
  String get bodySmallFamily;
  TextStyle get bodySmall;
}

class ThemeTypography extends Typography {
  ThemeTypography(this.theme);

  final FlutterFlowTheme theme;

  String get displayLargeFamily => 'Montserrat';
  TextStyle get displayLarge => GoogleFonts.getFont(
        'Montserrat',
        color: theme.primaryText,
        fontWeight: FontWeight.w600,
        fontSize: 64.0,
      );
  String get displayMediumFamily => 'Montserrat';
  TextStyle get displayMedium => GoogleFonts.getFont(
        'Montserrat',
        color: theme.primaryText,
        fontWeight: FontWeight.w600,
        fontSize: 44.0,
      );
  String get displaySmallFamily => 'Montserrat';
  TextStyle get displaySmall => GoogleFonts.getFont(
        'Montserrat',
        color: theme.primaryText,
        fontWeight: FontWeight.w600,
        fontSize: 36.0,
      );
  String get headlineLargeFamily => 'Montserrat';
  TextStyle get headlineLarge => GoogleFonts.getFont(
        'Montserrat',
        color: theme.primaryText,
        fontWeight: FontWeight.w600,
        fontSize: 32.0,
      );
  String get headlineMediumFamily => 'Montserrat';
  TextStyle get headlineMedium => GoogleFonts.getFont(
        'Montserrat',
        color: theme.primaryText,
        fontWeight: FontWeight.w600,
        fontSize: 28.0,
      );
  String get headlineSmallFamily => 'Montserrat';
  TextStyle get headlineSmall => GoogleFonts.getFont(
        'Montserrat',
        color: theme.primaryText,
        fontWeight: FontWeight.w600,
        fontSize: 24.0,
      );
  String get titleLargeFamily => 'Montserrat';
  TextStyle get titleLarge => GoogleFonts.getFont(
        'Montserrat',
        color: theme.primaryText,
        fontWeight: FontWeight.w600,
        fontSize: 20.0,
      );
  String get titleMediumFamily => 'Montserrat';
  TextStyle get titleMedium => GoogleFonts.getFont(
        'Montserrat',
        color: theme.info,
        fontWeight: FontWeight.w600,
        fontSize: 18.0,
      );
  String get titleSmallFamily => 'Manrope';
  TextStyle get titleSmall => GoogleFonts.getFont(
        'Manrope',
        color: theme.info,
        fontWeight: FontWeight.w700,
        fontSize: 16.0,
      );
  String get labelLargeFamily => 'Manrope';
  TextStyle get labelLarge => GoogleFonts.getFont(
        'Manrope',
        color: theme.secondaryText,
        fontWeight: FontWeight.normal,
        fontSize: 16.0,
      );
  String get labelMediumFamily => 'Manrope';
  TextStyle get labelMedium => GoogleFonts.getFont(
        'Manrope',
        color: theme.secondaryText,
        fontWeight: FontWeight.normal,
        fontSize: 14.0,
      );
  String get labelSmallFamily => 'Manrope';
  TextStyle get labelSmall => GoogleFonts.getFont(
        'Manrope',
        color: theme.secondaryText,
        fontWeight: FontWeight.normal,
        fontSize: 12.0,
      );
  String get bodyLargeFamily => 'Manrope';
  TextStyle get bodyLarge => GoogleFonts.getFont(
        'Manrope',
        color: theme.primaryText,
        fontWeight: FontWeight.normal,
        fontSize: 16.0,
      );
  String get bodyMediumFamily => 'Manrope';
  TextStyle get bodyMedium => GoogleFonts.getFont(
        'Manrope',
        color: theme.primaryText,
        fontWeight: FontWeight.normal,
        fontSize: 14.0,
      );
  String get bodySmallFamily => 'Manrope';
  TextStyle get bodySmall => GoogleFonts.getFont(
        'Manrope',
        color: theme.primaryText,
        fontWeight: FontWeight.normal,
        fontSize: 12.0,
      );
}

/// The app has one look, also when the phone is set to dark mode.
class DarkModeTheme extends LightModeTheme {}

extension TextStyleHelper on TextStyle {
  TextStyle override({
    String? fontFamily,
    Color? color,
    double? fontSize,
    FontWeight? fontWeight,
    double? letterSpacing,
    FontStyle? fontStyle,
    bool useGoogleFonts = true,
    TextDecoration? decoration,
    double? lineHeight,
    List<Shadow>? shadows,
  }) =>
      useGoogleFonts
          ? GoogleFonts.getFont(
              fontFamily!,
              color: color ?? this.color,
              fontSize: fontSize ?? this.fontSize,
              letterSpacing: letterSpacing ?? this.letterSpacing,
              fontWeight: fontWeight ?? this.fontWeight,
              fontStyle: fontStyle ?? this.fontStyle,
              decoration: decoration,
              height: lineHeight,
              shadows: shadows,
            )
          : copyWith(
              fontFamily: fontFamily,
              color: color,
              fontSize: fontSize,
              letterSpacing: letterSpacing,
              fontWeight: fontWeight,
              fontStyle: fontStyle,
              decoration: decoration,
              height: lineHeight,
              shadows: shadows,
            );
}

/// The colours of what Flutter draws itself, such as messages at the bottom of
/// the screen and the text cursor.
ThemeData cleroThemeData(Brightness brightness) => ThemeData(
      brightness: brightness,
      useMaterial3: false,
      snackBarTheme: SnackBarThemeData(
        backgroundColor: CleroColors.nightViolet,
        contentTextStyle: CleroText.body.copyWith(color: Colors.white),
        actionTextColor: CleroColors.lilacText,
      ),
      textSelectionTheme: const TextSelectionThemeData(
        cursorColor: CleroColors.violet,
        selectionColor: CleroColors.airportBorder,
        selectionHandleColor: CleroColors.violet,
      ),
    );

/// Turns the black of the picture into [CleroColors.nightViolet] and keeps
/// its white plane.
final cleroVioletInsteadOfBlack = ColorFilter.matrix([
  for (final (index, value) in [
    CleroColors.nightViolet.r,
    CleroColors.nightViolet.g,
    CleroColors.nightViolet.b,
  ].indexed) ...[
    for (var i = 0; i < 4; i++) i == index ? 1.0 - value : 0.0,
    value * 255.0,
  ],
  0.0, 0.0, 0.0, 1.0, 0.0, //
]);
