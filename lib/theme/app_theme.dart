import 'package:flutter/material.dart';

/// Palet "Kabut Laut": biru baja → teal dengan aksen aqua lembut.
/// Modern tapi kalem — saturasi rendah, gradien dua warna (lihat docs/DESIGN.md).
class AppColors {
  AppColors._();

  // Terang
  static const blue = Color(0xFF1D4E89);
  static const teal = Color(0xFF0F8B8D);
  static const aqua = Color(0xFF7FB7BE);

  /// Teal pekat: tepi KTM, kategori Web, penanda "Mahir" (6:1 di putih).
  static const tealInk = Color(0xFF0F6E73);

  // Gelap (lebih terang agar kontras di latar gelap)
  static const blueDark = Color(0xFF8DB8E8);
  static const tealDark = Color(0xFF5CC8C2);
  static const aquaDark = Color(0xFFA7D8DC);

  static const ink = Color(0xFF0F172A);
  static const background = Color(0xFFF4F6F8);
  static const backgroundDark = Color(0xFF0E1621);
  static const surface = Color(0xFFFFFFFF);
  static const surfaceDark = Color(0xFF16212E);

  static bool _gelap(Brightness b) => b == Brightness.dark;

  /// Gradien merek untuk aksen kecil (ikon section, tombol, bar, angka).
  static List<Color> brand(Brightness b) => _gelap(b)
      ? const [Color(0xFF4F86C6), Color(0xFF3FB5AE)]
      : const [blue, teal];

  /// Gradien KTM: pekat agar teks putih tetap kontras.
  static List<Color> header(Brightness b) => _gelap(b)
      ? const [Color(0xFF0F1F33), Color(0xFF1B416E), Color(0xFF0D5B60)]
      : const [Color(0xFF132A44), blue, tealInk];

  /// Cincin hobi: biru → teal → aqua.
  static List<Color> ring(Brightness b) => _gelap(b)
      ? const [blueDark, tealDark, aquaDark, blueDark]
      : const [blue, teal, aqua, blue];

  /// Warna kategori skill: enam rona redup (tanpa ungu), kontras ≥ 4.5:1
  /// di kartu terang dan gelap. Kategori lain → primary.
  static Color kategori(String nama, Brightness b) {
    final (terang, gelap) = switch (nama) {
      'Mobile' => (blue, blueDark),
      'Web' => (tealInk, tealDark),
      'Data' => (const Color(0xFF8A6A1F), const Color(0xFFE0C27A)),
      'Jaringan' => (const Color(0xFF3F7A4F), const Color(0xFF8FCB9E)),
      'IT Support' => (const Color(0xFF9A4F2E), const Color(0xFFE6A383)),
      'Desain' => (const Color(0xFF4A5D73), const Color(0xFFA9B8CA)),
      _ => (blue, blueDark),
    };
    return _gelap(b) ? gelap : terang;
  }

  /// Penanda level "Mahir": teal pekat (6:1 di kartu terang).
  static Color mahir(Brightness b) => _gelap(b) ? tealDark : tealInk;

  static LinearGradient brandGradient(Brightness b) => LinearGradient(
    colors: brand(b),
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
}

/// Radius bertingkat: makin besar elemennya, makin besar radiusnya.
class AppRadius {
  AppRadius._();

  static const double group = 20;
  static const double item = 16;
}

/// Durasi & kurva gerak. Nol saat "Hapus animasi" aktif di pengaturan HP.
class AppMotion {
  AppMotion._();

  static const Duration cepat = Duration(milliseconds: 200);
  static const Duration sedang = Duration(milliseconds: 300);
  static const Curve kurva = Curves.easeOutCubic;

  static Duration durasi(BuildContext context, Duration d) =>
      MediaQuery.disableAnimationsOf(context) ? Duration.zero : d;
}

/// ThemeData global untuk mode terang dan gelap.
class AppTheme {
  AppTheme._();

  static const String fontFamily = 'PlusJakartaSans';

  static ThemeData get light => _build(
    ColorScheme.fromSeed(
      seedColor: AppColors.blue,
      primary: AppColors.blue,
      secondary: AppColors.teal,
      tertiary: AppColors.aqua,
      surface: AppColors.surface,
      onSurface: AppColors.ink,
    ),
    AppColors.background,
  );

  static ThemeData get dark => _build(
    ColorScheme.fromSeed(
      seedColor: AppColors.blue,
      brightness: Brightness.dark,
      primary: AppColors.blueDark,
      secondary: AppColors.tealDark,
      tertiary: AppColors.aquaDark,
      surface: AppColors.surfaceDark,
    ),
    AppColors.backgroundDark,
  );

  /// Skala tipe: nama 28/800 · section 18/700 · isi 15/500 · label 13/600.
  static TextTheme _textTheme(ColorScheme scheme) {
    TextStyle s(
      double size,
      FontWeight weight, {
      double height = 1.3,
      Color? color,
    }) => TextStyle(
      fontFamily: fontFamily,
      fontSize: size,
      fontWeight: weight,
      height: height,
      // Ruang baris dibagi rata atas-bawah; Plus Jakarta Sans berat di atas,
      // jadi pembagian proporsional bawaan membuat teks tampak turun.
      leadingDistribution: TextLeadingDistribution.even,
      color: color ?? scheme.onSurface,
    );

    final muted = scheme.onSurfaceVariant;
    return TextTheme(
      headlineMedium: s(28, FontWeight.w800, height: 1.15),
      headlineSmall: s(24, FontWeight.w800, height: 1.2),
      titleLarge: s(18, FontWeight.w800),
      titleMedium: s(18, FontWeight.w700),
      titleSmall: s(15, FontWeight.w700),
      bodyLarge: s(15, FontWeight.w600),
      bodyMedium: s(15, FontWeight.w500, height: 1.55),
      bodySmall: s(13, FontWeight.w500, color: muted),
      labelLarge: s(14, FontWeight.w600),
      labelMedium: s(13, FontWeight.w600, color: muted),
      labelSmall: s(12, FontWeight.w600, color: muted),
    );
  }

  static ThemeData _build(ColorScheme scheme, Color background) {
    final textTheme = _textTheme(scheme);
    final gelap = scheme.brightness == Brightness.dark;
    final base = ThemeData(
      colorScheme: scheme,
      useMaterial3: true,
      fontFamily: fontFamily,
    );

    // Kartu agak transparan agar aurora di latar sedikit tembus.
    final kartu = scheme.surface.withValues(alpha: gelap ? 0.78 : 0.86);
    final garis = gelap
        ? Colors.white.withValues(alpha: 0.08)
        : AppColors.blue.withValues(alpha: 0.10);

    return base.copyWith(
      scaffoldBackgroundColor: background,
      textTheme: textTheme,
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.transparent,
        foregroundColor: scheme.onSurface,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: textTheme.titleLarge,
      ),
      cardTheme: CardThemeData(
        color: kartu,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.group),
          side: BorderSide(color: garis),
        ),
      ),
      chipTheme: base.chipTheme.copyWith(
        backgroundColor: kartu,
        labelStyle: textTheme.labelLarge,
        secondaryLabelStyle: textTheme.labelLarge?.copyWith(
          color: scheme.onPrimary,
          fontWeight: FontWeight.w700,
        ),
        shape: const StadiumBorder(),
        side: BorderSide(color: garis),
        selectedColor: scheme.primary,
        checkmarkColor: scheme.onPrimary,
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        contentTextStyle: textTheme.bodyMedium?.copyWith(
          color: scheme.onInverseSurface,
        ),
      ),
      dividerTheme: DividerThemeData(color: garis, space: 1, thickness: 1),
    );
  }
}
