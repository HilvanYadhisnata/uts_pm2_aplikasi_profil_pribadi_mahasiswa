import 'package:flutter/material.dart';

/// Status akademik mahasiswa (enhanced enum: setiap nilai membawa label, warna, dan ikon).
enum StatusMahasiswa {
  aktif(
    'Aktif',
    Color(0xFF16A34A),
    Icons.check_circle_rounded,
    teksTerang: Color(0xFF166534),
    teksGelap: Color(0xFF4ADE80),
  ),
  cuti(
    'Cuti',
    Color(0xFFD97706),
    Icons.pause_circle_rounded,
    teksTerang: Color(0xFF92400E),
    teksGelap: Color(0xFFFBBF24),
  ),
  lulus(
    'Lulus',
    Color(0xFF2563EB),
    Icons.school_rounded,
    teksTerang: Color(0xFF1D4ED8),
    teksGelap: Color(0xFF93C5FD),
  ),
  nonAktif(
    'Non-Aktif',
    Color(0xFFDC2626),
    Icons.cancel_rounded,
    teksTerang: Color(0xFFB91C1C),
    teksGelap: Color(0xFFFCA5A5),
  );

  const StatusMahasiswa(
    this.label,
    this.warna,
    this.ikon, {
    required this.teksTerang,
    required this.teksGelap,
  });

  final String label;

  /// Warna dasar status (untuk tint latar & garis tepi).
  final Color warna;
  final IconData ikon;

  /// Warna teks/ikon di atas tint, dipilih agar kontras ≥ 4.5:1 (WCAG AA).
  final Color teksTerang;
  final Color teksGelap;

  Color warnaTeks(Brightness b) =>
      b == Brightness.dark ? teksGelap : teksTerang;
}
