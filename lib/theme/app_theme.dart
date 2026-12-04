import 'package:flutter/cupertino.dart' show CupertinoPageTransitionsBuilder;
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

@immutable
class FlundsPalette extends ThemeExtension<FlundsPalette> {
  const FlundsPalette({
    required this.isDark,
    required this.bg,
    required this.surface,
    required this.line,
    required this.text,
    required this.muted,
    required this.primary,
    required this.primarySoft,
    required this.onPrimary,
    required this.heroStart,
    required this.heroEnd,
    required this.accent,
    required this.accentSoft,
    required this.onAccent,
    required this.info,
    required this.infoSoft,
    required this.income,
    required this.incomeSoft,
    required this.expense,
    required this.expenseSoft,
    required this.warning,
    required this.warningSoft,
  });

  final bool isDark;
  final Color bg;
  final Color surface;
  final Color line;
  final Color text;
  final Color muted;
  final Color primary;
  final Color primarySoft;
  final Color onPrimary;
  final Color heroStart;
  final Color heroEnd;
  final Color accent;
  final Color accentSoft;
  final Color onAccent;
  final Color info;
  final Color infoSoft;
  final Color income;
  final Color incomeSoft;
  final Color expense;
  final Color expenseSoft;
  final Color warning;
  final Color warningSoft;

  static const light = FlundsPalette(
    isDark: false,
    bg: Color(0xFFF7F4EC),
    surface: Color(0xFFFFFFFF),
    line: Color(0xFFE9E3D5),
    text: Color(0xFF211D17),
    muted: Color(0xFF6F695D),
    primary: Color(0xFF1B5E4F),
    primarySoft: Color(0xFFDCEAE2),
    onPrimary: Color(0xFFFFFFFF),
    heroStart: Color(0xFF217A64),
    heroEnd: Color(0xFF0F3A31),
    accent: Color(0xFFB5512F),
    accentSoft: Color(0xFFF4E1D6),
    onAccent: Color(0xFFFFFFFF),
    info: Color(0xFF1B537F),
    infoSoft: Color(0xFFE4EDF7),
    income: Color(0xFF2A6F46),
    incomeSoft: Color(0xFFE1F0E6),
    expense: Color(0xFFB04027),
    expenseSoft: Color(0xFFF8E3DE),
    warning: Color(0xFF8F5E00),
    warningSoft: Color(0xFFFBEBD2),
  );

  static const dark = FlundsPalette(
    isDark: true,
    bg: Color(0xFF0E1411),
    surface: Color(0xFF161E1A),
    line: Color(0xFF26332C),
    text: Color(0xFFE9EFEA),
    muted: Color(0xFF97A59C),
    primary: Color(0xFF5CC2A2),
    primarySoft: Color(0xFF1B3A31),
    onPrimary: Color(0xFF06241B),
    heroStart: Color(0xFF1F6A58),
    heroEnd: Color(0xFF134236),
    accent: Color(0xFFE8916D),
    accentSoft: Color(0xFF3A261D),
    onAccent: Color(0xFF2B140B),
    info: Color(0xFF8FC3F0),
    infoSoft: Color(0xFF152A3D),
    income: Color(0xFF6FD49B),
    incomeSoft: Color(0xFF17301F),
    expense: Color(0xFFFF8E78),
    expenseSoft: Color(0xFF3B211B),
    warning: Color(0xFFE8B04A),
    warningSoft: Color(0xFF362B13),
  );

  Color tone(Color color) {
    if (!isDark) return color;
    final hsl = HSLColor.fromColor(color);
    return hsl.lightness >= 0.62 ? color : hsl.withLightness(0.62).toColor();
  }

  @override
  FlundsPalette copyWith() => this;

  @override
  FlundsPalette lerp(ThemeExtension<FlundsPalette>? other, double t) =>
      t < 0.5 || other is! FlundsPalette ? this : other;
}

extension FlundsShadow on FlundsPalette {
  /// Bayangan lembut untuk kartu; di mode gelap dimatikan karena tidak terlihat.
  List<BoxShadow> get softShadow => isDark
      ? const []
      : [
          BoxShadow(
            color: const Color(0xFF1B3A31).withValues(alpha: 0.07),
            blurRadius: 22,
            offset: const Offset(0, 8),
          ),
        ];
}

extension FlundsPaletteX on BuildContext {
  FlundsPalette get pal =>
      Theme.of(this).extension<FlundsPalette>() ?? FlundsPalette.light;
}

class FlundsTheme {
  FlundsTheme._();

  static final ThemeData light = _build(FlundsPalette.light, Brightness.light);
  static final ThemeData dark = _build(FlundsPalette.dark, Brightness.dark);

  static ThemeData _build(FlundsPalette p, Brightness brightness) {
    final scheme = ColorScheme.fromSeed(
      seedColor: FlundsPalette.light.primary,
      brightness: brightness,
    ).copyWith(
      primary: p.primary,
      onPrimary: p.onPrimary,
      primaryContainer: p.primarySoft,
      onPrimaryContainer: p.primary,
      secondary: p.accent,
      onSecondary: p.onAccent,
      secondaryContainer: p.primarySoft,
      onSecondaryContainer: p.primary,
      surface: p.surface,
      onSurface: p.text,
      onSurfaceVariant: p.muted,
      surfaceContainerHighest: p.line,
      outline: p.line,
      outlineVariant: p.line,
      error: p.expense,
    );

    final heading = GoogleFonts.sora();
    final body = GoogleFonts.plusJakartaSans();

    final textTheme = TextTheme(
      displaySmall: heading.copyWith(fontSize: 30, fontWeight: FontWeight.w700, color: p.text, letterSpacing: -0.5),
      headlineSmall: heading.copyWith(fontSize: 22, fontWeight: FontWeight.w700, color: p.text, letterSpacing: -0.3),
      titleLarge: heading.copyWith(fontSize: 18, fontWeight: FontWeight.w600, color: p.text),
      titleMedium: body.copyWith(fontSize: 15, fontWeight: FontWeight.w600, color: p.text),
      titleSmall: body.copyWith(fontSize: 13, fontWeight: FontWeight.w600, color: p.text),
      bodyLarge: body.copyWith(fontSize: 15, color: p.text, height: 1.4),
      bodyMedium: body.copyWith(fontSize: 13.5, color: p.text, height: 1.4),
      bodySmall: body.copyWith(fontSize: 12, color: p.muted, height: 1.35),
      labelLarge: body.copyWith(fontSize: 14, fontWeight: FontWeight.w600),
    );

    OutlineInputBorder border(Color color, [double width = 1]) => OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: color, width: width),
        );

    return ThemeData(
      useMaterial3: true,
      pageTransitionsTheme: PageTransitionsTheme(
        builders: <TargetPlatform, PageTransitionsBuilder>{
          TargetPlatform.android: const FadeForwardsPageTransitionsBuilder(),
          TargetPlatform.iOS: const CupertinoPageTransitionsBuilder(),
        },
      ),
      colorScheme: scheme,
      scaffoldBackgroundColor: p.bg,
      textTheme: textTheme,
      fontFamily: body.fontFamily,
      extensions: <ThemeExtension<dynamic>>[p],
      appBarTheme: AppBarTheme(
        backgroundColor: p.bg,
        foregroundColor: p.text,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: heading.copyWith(fontSize: 19, fontWeight: FontWeight.w700, color: p.text),
        iconTheme: IconThemeData(color: p.text),
      ),
      cardTheme: CardThemeData(
        color: p.surface,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(22),
          side: BorderSide(color: p.line),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: p.surface,
        selectedColor: p.primarySoft,
        checkmarkColor: p.primary,
        side: BorderSide(color: p.line),
        labelStyle: body.copyWith(fontSize: 12.5, fontWeight: FontWeight.w600, color: p.text),
        shape: const StadiumBorder(),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: p.surface,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        border: border(p.line),
        enabledBorder: border(p.line),
        focusedBorder: border(p.primary, 1.6),
        errorBorder: border(p.expense, 1.4),
        focusedErrorBorder: border(p.expense, 1.6),
        labelStyle: body.copyWith(color: p.muted, fontSize: 13.5),
        hintStyle: body.copyWith(color: p.muted, fontSize: 13.5),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: p.primary,
          foregroundColor: p.onPrimary,
          disabledBackgroundColor: p.primary.withValues(alpha: 0.4),
          disabledForegroundColor: p.onPrimary.withValues(alpha: 0.7),
          elevation: 0,
          minimumSize: const Size.fromHeight(52),
          textStyle: body.copyWith(fontSize: 14.5, fontWeight: FontWeight.w700),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: p.text,
          side: BorderSide(color: p.line),
          minimumSize: const Size.fromHeight(48),
          textStyle: body.copyWith(fontSize: 14, fontWeight: FontWeight.w600),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: p.primary,
          textStyle: body.copyWith(fontSize: 13.5, fontWeight: FontWeight.w600),
        ),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: p.accent,
        foregroundColor: p.onAccent,
        elevation: 3,
        highlightElevation: 5,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        extendedTextStyle: body.copyWith(fontSize: 14, fontWeight: FontWeight.w700),
      ),
      segmentedButtonTheme: SegmentedButtonThemeData(
        style: ButtonStyle(
          backgroundColor: WidgetStateProperty.resolveWith(
            (states) => states.contains(WidgetState.selected) ? p.primarySoft : Colors.transparent,
          ),
          foregroundColor: WidgetStateProperty.resolveWith(
            (states) => states.contains(WidgetState.selected) ? p.primary : p.text,
          ),
          side: WidgetStatePropertyAll(BorderSide(color: p.line)),
        ),
      ),
      tabBarTheme: TabBarThemeData(
        labelColor: p.primary,
        unselectedLabelColor: p.muted,
        indicatorColor: p.primary,
        dividerColor: p.line,
        labelStyle: body.copyWith(fontSize: 14, fontWeight: FontWeight.w700),
        unselectedLabelStyle: body.copyWith(fontSize: 14, fontWeight: FontWeight.w600),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: p.surface,
        surfaceTintColor: Colors.transparent,
        indicatorColor: p.primarySoft,
        indicatorShape: const StadiumBorder(),
        elevation: 0,
        height: 70,
        labelTextStyle: WidgetStateProperty.resolveWith(
          (states) => body.copyWith(
            fontSize: 11.5,
            fontWeight: FontWeight.w600,
            color: states.contains(WidgetState.selected) ? p.primary : p.muted,
          ),
        ),
        iconTheme: WidgetStateProperty.resolveWith(
          (states) => IconThemeData(
            size: 24,
            color: states.contains(WidgetState.selected) ? p.primary : p.muted,
          ),
        ),
      ),
      navigationRailTheme: NavigationRailThemeData(
        backgroundColor: p.surface,
        indicatorColor: p.primarySoft,
        selectedIconTheme: IconThemeData(color: p.primary),
        unselectedIconTheme: IconThemeData(color: p.muted),
        selectedLabelTextStyle: body.copyWith(color: p.primary, fontSize: 12, fontWeight: FontWeight.w700),
        unselectedLabelTextStyle: body.copyWith(color: p.muted, fontSize: 12),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: p.surface,
        surfaceTintColor: Colors.transparent,
        dragHandleColor: p.line,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: p.surface,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      ),
      dividerTheme: DividerThemeData(color: p.line, thickness: 1, space: 1),
      progressIndicatorTheme: ProgressIndicatorThemeData(
        color: p.primary,
        linearTrackColor: p.line,
      ),
      sliderTheme: SliderThemeData(
        activeTrackColor: p.primary,
        inactiveTrackColor: p.line,
        thumbColor: p.primary,
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected) ? p.primary : p.muted,
        ),
        trackColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected) ? p.primarySoft : p.line,
        ),
        trackOutlineColor: const WidgetStatePropertyAll(Colors.transparent),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: p.text,
        actionTextColor: p.primarySoft,
        contentTextStyle: body.copyWith(color: p.bg, fontSize: 13.5),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }
}
