import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

// ---- Renkler (logodan) -----------------------------------------------------

/// Ana renk: logodaki mavi. Tüm Material 3 paleti bundan türetilir.
const campusSeedColor = Color(0xFF2F5BFF);

/// Mavi geçişin koyu ucu (düğme, giriş ekranı, başlık alanları).
const campusBlueDeep = Color(0xFF1E3AB8);

/// Vurgu: logodaki konum iğnesinin kehribarı. Ana çağrı düğmeleri, okunmamış
/// işaretleri ve seçili öğeler için.
const campusAmber = Color(0xFFFFAB1F);

/// Çözüldü durumunun yeşili.
const campusGreen = Color(0xFF22C55E);

/// Mavi geçiş: soldan sağa açıktan koyuya.
const campusGradient = LinearGradient(
  begin: Alignment.topLeft,
  end: Alignment.bottomRight,
  colors: [campusSeedColor, campusBlueDeep],
);

/// Açık temada sayfa zemini, koyu temada sayfa ve kart zemini.
const _lightBackground = Color(0xFFF5F7FC);
const _darkBackground = Color(0xFF0B1020);
const _darkCard = Color(0xFF141B2E);

/// Koyu temada mavi, siyaha yakın zeminde okunsun diye bir ton açılır.
const _darkPrimary = Color(0xFF7C99FF);

/// Gölgenin rengi: gri yerine mavinin koyusu, daha sıcak durur.
const _shadowColor = Color(0xFF1E3AB8);

// ---- Ölçüler ---------------------------------------------------------------

/// Kart köşelerinin yuvarlaklığı.
const cardRadius = 24.0;

/// Düğme ve giriş kutusu köşelerinin yuvarlaklığı.
const controlRadius = 16.0;

/// Ana düğmenin yüksekliği.
const buttonHeight = 56.0;

/// Kartların ekran kenarından ve birbirinden boşluğu.
const _cardMargin = EdgeInsets.symmetric(horizontal: 16, vertical: 8);

/// Karttaki gölgenin yüksekliği (Material iki katmanlı gölge çizer).
const _cardElevation = 6.0;

// ---- Süreler ---------------------------------------------------------------

/// Liste öğesinin belirme süresi ve öğeler arası gecikme.
const enterDuration = Duration(milliseconds: 320);
const staggerStep = Duration(milliseconds: 35);

/// Dokunma geri bildirimi ve küçük durum değişiklikleri.
const quickDuration = Duration(milliseconds: 160);

/// Sekme ve filtre geçişleri.
const switchDuration = Duration(milliseconds: 260);

/// Ekran geçişleri: Android'de Material 3'ün kayarak solan geçişi.
const campusPageTransitions = PageTransitionsTheme(
  builders: {TargetPlatform.android: FadeForwardsPageTransitionsBuilder()},
);

/// Açık tema; telefon açık moddayken kullanılır.
ThemeData buildLightTheme() => _buildTheme(Brightness.light);

/// Koyu tema; telefon koyu moddayken kullanılır.
ThemeData buildDarkTheme() => _buildTheme(Brightness.dark);

/// Kartın dışındaki bölümler (örneğin form kartları) için yumuşak gölge.
List<BoxShadow> softShadows(BuildContext context) {
  final isDark = Theme.of(context).brightness == Brightness.dark;
  if (isDark) return const [];
  return [
    BoxShadow(
      color: _shadowColor.withValues(alpha: 0.10),
      blurRadius: 24,
      offset: const Offset(0, 10),
    ),
    BoxShadow(
      color: _shadowColor.withValues(alpha: 0.06),
      blurRadius: 4,
      offset: const Offset(0, 1),
    ),
  ];
}

/// İki temada aynı bileşen görünümleri; yalnızca renkler değişir.
ThemeData _buildTheme(Brightness brightness) {
  final isDark = brightness == Brightness.dark;
  final background = isDark ? _darkBackground : _lightBackground;
  final cardColor = isDark ? _darkCard : Colors.white;
  final primary = isDark ? _darkPrimary : campusSeedColor;
  final colorScheme =
      ColorScheme.fromSeed(
        seedColor: campusSeedColor,
        brightness: brightness,
        dynamicSchemeVariant: DynamicSchemeVariant.fidelity,
      ).copyWith(
        primary: primary,
        onPrimary: isDark ? _darkBackground : Colors.white,
        surface: background,
        surfaceContainerLowest: cardColor,
        secondary: campusAmber,
        onSecondary: const Color(0xFF3A2600),
        secondaryContainer: campusAmber,
        onSecondaryContainer: const Color(0xFF3A2600),
        error: isDark ? const Color(0xFFFF8A8A) : const Color(0xFFD92D20),
      );
  final base = ThemeData(
    useMaterial3: true,
    colorScheme: colorScheme,
    scaffoldBackgroundColor: background,
  );
  final text = base.textTheme;
  final controlShape = RoundedRectangleBorder(
    borderRadius: BorderRadius.circular(controlRadius),
  );
  final buttonText = text.labelLarge?.copyWith(
    fontWeight: FontWeight.w700,
    fontSize: 16,
    letterSpacing: 0.2,
  );
  return base.copyWith(
    textTheme: text.copyWith(
      headlineLarge: text.headlineLarge?.copyWith(
        fontWeight: FontWeight.w800,
        letterSpacing: -0.5,
      ),
      headlineMedium: text.headlineMedium?.copyWith(
        fontWeight: FontWeight.w800,
        letterSpacing: -0.4,
      ),
      titleLarge: text.titleLarge?.copyWith(fontWeight: FontWeight.w800),
      titleMedium: text.titleMedium?.copyWith(fontWeight: FontWeight.w700),
    ),
    appBarTheme: AppBarTheme(
      centerTitle: false,
      elevation: 0,
      scrolledUnderElevation: 0,
      backgroundColor: background,
      surfaceTintColor: Colors.transparent,
      foregroundColor: colorScheme.onSurface,
      systemOverlayStyle: isDark
          ? SystemUiOverlayStyle.light
          : SystemUiOverlayStyle.dark,
      titleTextStyle: text.titleLarge?.copyWith(
        color: colorScheme.onSurface,
        fontWeight: FontWeight.w800,
      ),
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: Colors.transparent,
      elevation: 0,
      indicatorColor: primary,
      indicatorShape: const StadiumBorder(),
      iconTheme: WidgetStateProperty.resolveWith(
        (states) => IconThemeData(
          color: states.contains(WidgetState.selected)
              ? colorScheme.onPrimary
              : colorScheme.onSurfaceVariant,
        ),
      ),
      labelTextStyle: WidgetStateProperty.resolveWith(
        (states) => text.labelMedium?.copyWith(
          fontWeight: states.contains(WidgetState.selected)
              ? FontWeight.w800
              : FontWeight.w600,
          color: states.contains(WidgetState.selected)
              ? colorScheme.onSurface
              : colorScheme.onSurfaceVariant,
        ),
      ),
    ),
    cardTheme: CardThemeData(
      margin: _cardMargin,
      elevation: isDark ? 0 : _cardElevation,
      shadowColor: _shadowColor.withValues(alpha: 0.28),
      surfaceTintColor: Colors.transparent,
      color: cardColor,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(cardRadius),
        side: isDark
            ? BorderSide(
                color: colorScheme.outlineVariant.withValues(alpha: 0.4),
              )
            : BorderSide.none,
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: cardColor,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(controlRadius),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(controlRadius),
        borderSide: BorderSide(color: colorScheme.outlineVariant),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(controlRadius),
        borderSide: BorderSide(color: primary, width: 2),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: primary,
        foregroundColor: colorScheme.onPrimary,
        minimumSize: const Size(0, buttonHeight),
        shape: controlShape,
        textStyle: buttonText,
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        minimumSize: const Size(0, buttonHeight),
        shape: controlShape,
        textStyle: buttonText,
        side: BorderSide(color: colorScheme.outlineVariant, width: 1.5),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        minimumSize: const Size(0, 48),
        shape: controlShape,
        textStyle: buttonText,
      ),
    ),
    floatingActionButtonTheme: FloatingActionButtonThemeData(
      backgroundColor: campusAmber,
      foregroundColor: const Color(0xFF3A2600),
      elevation: 6,
      shape: controlShape,
    ),
    chipTheme: ChipThemeData(
      shape: const StadiumBorder(),
      side: BorderSide(color: colorScheme.outlineVariant),
      selectedColor: primary,
      labelStyle: text.labelLarge,
      secondaryLabelStyle: text.labelLarge?.copyWith(
        color: colorScheme.onPrimary,
      ),
      checkmarkColor: colorScheme.onPrimary,
    ),
    segmentedButtonTheme: SegmentedButtonThemeData(
      style: SegmentedButton.styleFrom(
        shape: const StadiumBorder(),
        side: BorderSide(color: colorScheme.outlineVariant),
        selectedBackgroundColor: primary,
        selectedForegroundColor: colorScheme.onPrimary,
      ),
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      shape: controlShape,
    ),
    pageTransitionsTheme: campusPageTransitions,
  );
}
