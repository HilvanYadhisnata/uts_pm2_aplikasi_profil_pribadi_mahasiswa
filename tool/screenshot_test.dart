// Membuat screenshot README di docs/screenshots/.
// Jalankan: flutter test tool/screenshot_test.dart --update-goldens
// Sengaja di luar test/: render font berbeda antar-OS, jadi bukan test regresi.
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:uts_pm2_aplikasi_profil_pribadi_mahasiswa/main.dart';
import 'package:uts_pm2_aplikasi_profil_pribadi_mahasiswa/widgets/ktm_card.dart';

const _dpr = 2.0;
const _hp = Size(412, 915);

/// Muat font asli (Plus Jakarta Sans, Material Icons, Font Awesome); bawaan test memakai Ahem.
Future<void> _muatFont() async {
  final manifest =
      json.decode(await rootBundle.loadString('FontManifest.json')) as List;
  for (final f in manifest.cast<Map<String, dynamic>>()) {
    final loader = FontLoader(f['family'] as String);
    for (final a in (f['fonts'] as List).cast<Map<String, dynamic>>()) {
      loader.addFont(rootBundle.load(a['asset'] as String));
    }
    await loader.load();
  }
}

Future<void> _buka(WidgetTester tester, Size ukuran) async {
  tester.view.physicalSize = ukuran * _dpr;
  tester.view.devicePixelRatio = _dpr;
  await tester.pumpWidget(const SizedBox()); // buang state lama (mis. mode gelap)
  await tester.pumpWidget(const MyApp());
  await tester.runAsync(() async {
    for (final e in find.byType(Image).evaluate()) {
      await precacheImage((e.widget as Image).image, e);
    }
  });
  await tester.pumpAndSettle();
}

/// Perbesar layar setinggi seluruh konten supaya satu gambar memuat satu halaman penuh.
Future<void> _halamanPenuh(WidgetTester tester) async {
  tester.view.physicalSize = _hp * _dpr;
  await tester.pumpAndSettle();
  final pos = tester
      .state<ScrollableState>(find.byType(Scrollable).first)
      .position;
  tester.view.physicalSize =
      Size(_hp.width, _hp.height + pos.maxScrollExtent) * _dpr;
  await tester.pumpAndSettle();
}

Future<void> _simpan(String nama) => expectLater(
  find.byType(MaterialApp),
  matchesGoldenFile('../docs/screenshots/$nama.png'),
);

void main() {
  setUpAll(_muatFont);

  testWidgets('screenshot README', (tester) async {
    addTearDown(tester.view.reset);

    // 1. HP, mode terang, satu halaman penuh dengan semua skill.
    await _buka(tester, _hp);
    await tester.ensureVisible(find.textContaining('Tampilkan semua'));
    await tester.pumpAndSettle();
    await tester.tap(find.textContaining('Tampilkan semua'));
    await tester.pumpAndSettle();
    await _halamanPenuh(tester);
    await _simpan('01_hp_terang');

    // 2. Mode gelap (setState di MyApp).
    await tester.tap(find.byTooltip('Ganti ke mode gelap'));
    await tester.pumpAndSettle();
    await _halamanPenuh(tester);
    await _simpan('02_hp_gelap');

    // 3. KTM dibalik: sisi belakang berisi bio.
    await _buka(tester, _hp);
    await tester.tap(find.byType(KtmCard));
    await tester.pumpAndSettle();
    await _simpan('03_ktm_belakang');

    // 4. Layar lebar: tata letak dua kolom.
    await _buka(tester, const Size(1280, 800));
    await _simpan('04_desktop');
  });
}
