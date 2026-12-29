import 'package:animations/animations.dart';
import 'package:flutter/cupertino.dart' show CupertinoPageTransitionsBuilder;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// App colours. Read them with `context.palette`.
@immutable
class Palette extends ThemeExtension<Palette> {
  const Palette({
    required this.ink,
    required this.muted,
    required this.paper,
    required this.surface,
    required this.line,
    required this.sun,
    required this.sunSoft,
    required this.onSun,
  });

  final Color ink;
  final Color muted;
  final Color paper;
  final Color surface;
  final Color line;
  final Color sun;
  final Color sunSoft;
  final Color onSun;

  static const light = Palette(
    ink: Color(0xFF10252B),
    muted: Color(0xFF5A6D72),
    paper: Color(0xFFF3F6F6),
    surface: Color(0xFFFFFFFF),
    line: Color(0xFFDFE7E7),
    sun: Color(0xFFFFB81F),
    sunSoft: Color(0xFFFFF0CC),
    onSun: Color(0xFF10252B),
  );

  static const dark = Palette(
    ink: Color(0xFFEAF1F0),
    muted: Color(0xFF93A7AA),
    paper: Color(0xFF0B181C),
    surface: Color(0xFF13252A),
    line: Color(0xFF233A40),
    sun: Color(0xFFFFC445),
    sunSoft: Color(0xFF3A3115),
    onSun: Color(0xFF10252B),
  );

  @override
  Palette copyWith() => this;

  @override
  Palette lerp(Palette? other, double t) {
    if (other == null) return this;
    Color mix(Color a, Color b) => Color.lerp(a, b, t)!;
    return Palette(
      ink: mix(ink, other.ink),
      muted: mix(muted, other.muted),
      paper: mix(paper, other.paper),
      surface: mix(surface, other.surface),
      line: mix(line, other.line),
      sun: mix(sun, other.sun),
      sunSoft: mix(sunSoft, other.sunSoft),
      onSun: mix(onSun, other.onSun),
    );
  }
}

extension PaletteContext on BuildContext {
  Palette get palette => Theme.of(this).extension<Palette>()!;
  TextTheme get type => Theme.of(this).textTheme;
}

const double kGutter = 20;
const double kCardRadius = 24;
const double kControlRadius = 16;

ThemeData buildTheme(Brightness brightness) {
  final p = brightness == Brightness.light ? Palette.light : Palette.dark;
  final scheme =
      ColorScheme.fromSeed(
        seedColor: const Color(0xFF1B6B75),
        brightness: brightness,
      ).copyWith(
        primary: p.ink,
        onPrimary: p.paper,
        secondary: p.sun,
        onSecondary: p.onSun,
        surface: p.paper,
        onSurface: p.ink,
        onSurfaceVariant: p.muted,
        outline: p.line,
        outlineVariant: p.line,
        error: brightness == Brightness.light
            ? const Color(0xFFB93A31)
            : const Color(0xFFFF8E84),
      );

  // Line heights leave room for Devanagari marks above and below.
  TextStyle style(double size, int weight, double height, {Color? color}) =>
      TextStyle(
        fontFamily: 'Anek',
        fontSize: size,
        height: height,
        color: color ?? p.ink,
        fontWeight: FontWeight.values[weight ~/ 100 - 1],
        fontVariations: [FontVariation('wght', weight.toDouble())],
      );

  final text = TextTheme(
    displayLarge: style(44, 600, 1.1),
    displayMedium: style(36, 600, 1.14),
    headlineLarge: style(30, 600, 1.2),
    headlineMedium: style(25, 600, 1.24),
    titleLarge: style(20, 600, 1.3),
    titleMedium: style(17, 600, 1.35),
    titleSmall: style(15, 600, 1.35),
    bodyLarge: style(17, 400, 1.5),
    bodyMedium: style(15.5, 400, 1.5),
    bodySmall: style(14, 400, 1.45, color: p.muted),
    labelLarge: style(16.5, 600, 1.2),
    labelMedium: style(14, 500, 1.25),
    labelSmall: style(13, 500, 1.25, color: p.muted),
  );

  final control = RoundedRectangleBorder(
    borderRadius: BorderRadius.circular(kControlRadius),
  );
  OutlineInputBorder border(Color color, [double width = 1]) =>
      OutlineInputBorder(
        borderRadius: BorderRadius.circular(kControlRadius),
        borderSide: BorderSide(color: color, width: width),
      );

  const pageTransition = SharedAxisPageTransitionsBuilder(
    transitionType: SharedAxisTransitionType.horizontal,
  );

  return ThemeData(
    brightness: brightness,
    colorScheme: scheme,
    scaffoldBackgroundColor: p.paper,
    canvasColor: p.paper,
    fontFamily: 'Anek',
    textTheme: text,
    extensions: [p],
    splashFactory: InkSparkle.splashFactory,
    pageTransitionsTheme: const PageTransitionsTheme(
      builders: {
        TargetPlatform.android: pageTransition,
        TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
      },
    ),
    appBarTheme: AppBarTheme(
      backgroundColor: p.paper,
      foregroundColor: p.ink,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: false,
      titleTextStyle: text.titleLarge,
      systemOverlayStyle: overlayFor(brightness),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: const Size(64, 56),
        padding: const EdgeInsets.symmetric(horizontal: 24),
        shape: control,
        textStyle: text.labelLarge,
        backgroundColor: p.ink,
        foregroundColor: p.paper,
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        minimumSize: const Size(64, 52),
        padding: const EdgeInsets.symmetric(horizontal: 20),
        shape: control,
        side: BorderSide(color: p.line),
        textStyle: text.labelLarge,
        foregroundColor: p.ink,
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        minimumSize: const Size(48, 48),
        textStyle: text.labelLarge,
        foregroundColor: p.ink,
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: p.surface,
      contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 18),
      border: border(p.line),
      enabledBorder: border(p.line),
      focusedBorder: border(p.ink, 1.6),
      errorBorder: border(scheme.error),
      focusedErrorBorder: border(scheme.error, 1.6),
      labelStyle: text.bodyMedium!.copyWith(color: p.muted),
      hintStyle: text.bodyMedium!.copyWith(color: p.muted),
    ),
    bottomSheetTheme: BottomSheetThemeData(
      backgroundColor: p.paper,
      showDragHandle: true,
      dragHandleColor: p.line,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: p.surface,
      titleTextStyle: text.titleLarge,
      contentTextStyle: text.bodyMedium,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: p.ink,
      contentTextStyle: text.bodyMedium!.copyWith(color: p.paper),
      shape: control,
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: p.surface,
      indicatorColor: p.sunSoft,
      elevation: 0,
      height: 72,
      labelTextStyle: WidgetStateProperty.resolveWith(
        (s) => text.labelSmall!.copyWith(
          color: s.contains(WidgetState.selected) ? p.ink : p.muted,
        ),
      ),
      iconTheme: WidgetStateProperty.resolveWith(
        (s) => IconThemeData(
          size: 25,
          color: s.contains(WidgetState.selected) ? p.ink : p.muted,
        ),
      ),
    ),
    dividerTheme: DividerThemeData(color: p.line, thickness: 1, space: 1),
  );
}

SystemUiOverlayStyle overlayFor(Brightness brightness) =>
    (brightness == Brightness.light
            ? SystemUiOverlayStyle.dark
            : SystemUiOverlayStyle.light)
        .copyWith(
          statusBarColor: Colors.transparent,
          systemNavigationBarColor: Colors.transparent,
        );

/// Parses `#RRGGBB` from Firestore; a typo falls back instead of crashing.
/// Dark mode lifts the colour so it stays readable.
Color hexColor(BuildContext context, String? hex) {
  final value = int.tryParse((hex ?? '').replaceFirst('#', ''), radix: 16);
  if (value == null || (hex ?? '').replaceFirst('#', '').length != 6) {
    return context.palette.muted;
  }
  final color = Color(0xFF000000 | value);
  return Theme.of(context).brightness == Brightness.dark
      ? Color.lerp(color, Colors.white, .42)!
      : color;
}
