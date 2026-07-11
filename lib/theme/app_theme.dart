import 'package:flutter/material.dart';

/// Central palette + light/dark [ThemeData] for Arrow Trace.
///
/// Visual language: clean, light background, indigo accent (#5B5FEF), soft
/// rounded cards, navy maze lines with a bright accent trace overlay.
class AppColors {
  static const Color accent = Color(0xFF5B5FEF);
  static const Color accentDark = Color(0xFF4649D6);

  // Maze rendering
  static const Color mazeLine = Color(0xFF1E2340); // dark navy
  static const Color mazeLineDark = Color(0xFFB9BEE8);
  static const Color trace = accent;
  static const Color start = Color(0xFF34C759); // green start dot
  static const Color end = Color(0xFFFF9500); // orange finish flag

  // Light surfaces
  static const Color bgLight = Color(0xFFF6F7FB);
  static const Color cardLight = Colors.white;
  static const Color textLight = Color(0xFF1E2340);
  static const Color subtleLight = Color(0xFF8A90A6);

  // Dark surfaces
  static const Color bgDark = Color(0xFF14161F);
  static const Color cardDark = Color(0xFF1F2230);
  static const Color textDark = Color(0xFFF2F3F8);
  static const Color subtleDark = Color(0xFF9AA0B8);

  static const Color heart = Color(0xFFFF4D5E);
  static const Color streak = Color(0xFFFF7A00);

  /// Muted palette for the interlocking arrow-lines. Chosen so crossing lines
  /// stay distinguishable while keeping the calm lavender / navy identity.
  /// Assigned per line via `lineColors[line.id % lineColors.length]`.
  static const List<Color> lineColors = [
    Color(0xFF5B5FEF), // indigo accent
    Color(0xFF8A7CE0), // lavender
    Color(0xFF4DA6B0), // muted teal
    Color(0xFFE07A9B), // muted rose
    Color(0xFF6C7BD6), // periwinkle
    Color(0xFFB08AD6), // soft violet
    Color(0xFF5FA8D3), // dusty blue
    Color(0xFFD69A5F), // warm sand
  ];
}

class AppTheme {
  static ThemeData light() => _base(Brightness.light);
  static ThemeData dark() => _base(Brightness.dark);

  static ThemeData _base(Brightness brightness) {
    final isDark = brightness == Brightness.dark;
    final bg = isDark ? AppColors.bgDark : AppColors.bgLight;
    final card = isDark ? AppColors.cardDark : AppColors.cardLight;
    final text = isDark ? AppColors.textDark : AppColors.textLight;
    final subtle = isDark ? AppColors.subtleDark : AppColors.subtleLight;

    final scheme = ColorScheme.fromSeed(
      seedColor: AppColors.accent,
      brightness: brightness,
    ).copyWith(primary: AppColors.accent, surface: card);

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: scheme,
      scaffoldBackgroundColor: bg,
      fontFamily: 'Roboto',
      cardTheme: CardThemeData(
        color: card,
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: bg,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        iconTheme: IconThemeData(color: text),
        titleTextStyle: TextStyle(
          color: text,
          fontSize: 18,
          fontWeight: FontWeight.w700,
        ),
      ),
      textTheme: Typography.material2021(platform: TargetPlatform.android).black
          .apply(bodyColor: text, displayColor: text)
          .copyWith(bodyMedium: TextStyle(color: subtle)),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.selected) ? Colors.white : Colors.white,
        ),
        trackColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.selected)
              ? AppColors.accent
              : (isDark ? const Color(0xFF3A3E52) : const Color(0xFFD7D9E5)),
        ),
        trackOutlineColor: WidgetStateProperty.all(Colors.transparent),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.accent,
          foregroundColor: Colors.white,
          elevation: 0,
          padding: const EdgeInsets.symmetric(vertical: 18),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          textStyle: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
        ),
      ),
      extensions: [
        AppSurfaces(
          card: card,
          subtle: subtle,
          text: text,
          mazeLine: isDark ? AppColors.mazeLineDark : AppColors.mazeLine,
        ),
      ],
    );
  }
}

/// Theme extension so widgets can read semantic colors that vary by brightness
/// without branching on `Theme.of(context).brightness` everywhere.
class AppSurfaces extends ThemeExtension<AppSurfaces> {
  const AppSurfaces({
    required this.card,
    required this.subtle,
    required this.text,
    required this.mazeLine,
  });

  final Color card;
  final Color subtle;
  final Color text;
  final Color mazeLine;

  static AppSurfaces of(BuildContext context) =>
      Theme.of(context).extension<AppSurfaces>()!;

  @override
  AppSurfaces copyWith({
    Color? card,
    Color? subtle,
    Color? text,
    Color? mazeLine,
  }) => AppSurfaces(
    card: card ?? this.card,
    subtle: subtle ?? this.subtle,
    text: text ?? this.text,
    mazeLine: mazeLine ?? this.mazeLine,
  );

  @override
  AppSurfaces lerp(ThemeExtension<AppSurfaces>? other, double t) {
    if (other is! AppSurfaces) return this;
    return AppSurfaces(
      card: Color.lerp(card, other.card, t)!,
      subtle: Color.lerp(subtle, other.subtle, t)!,
      text: Color.lerp(text, other.text, t)!,
      mazeLine: Color.lerp(mazeLine, other.mazeLine, t)!,
    );
  }
}
