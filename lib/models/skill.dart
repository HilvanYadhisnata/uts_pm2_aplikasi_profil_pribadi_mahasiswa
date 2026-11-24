import 'package:font_awesome_flutter/font_awesome_flutter.dart';

/// Satu keahlian mahasiswa beserta tingkat penguasaannya (0–100).
class Skill {
  const Skill({
    required this.nama,
    required this.kategori,
    required this.level,
    required this.ikon,
  }) : assert(level >= 0 && level <= 100);

  final String nama;
  final String kategori;
  final int level;
  final FaIconData ikon;

  /// Level dalam bentuk 0.0–1.0 untuk progress bar.
  double get persen => level / 100;

  /// Level tinggi (≥ 85): satu-satunya sumber aturan "Mahir".
  bool get mahir => level >= 85;

  /// Predikat teks berdasarkan level.
  String get predikat {
    if (mahir) return 'Mahir';
    if (level >= 70) return 'Menengah';
    return 'Dasar';
  }
}
