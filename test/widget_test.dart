import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:uts_pm2_aplikasi_profil_pribadi_mahasiswa/data/profile_data.dart';
import 'package:uts_pm2_aplikasi_profil_pribadi_mahasiswa/main.dart';
import 'package:uts_pm2_aplikasi_profil_pribadi_mahasiswa/models/profile.dart';
import 'package:uts_pm2_aplikasi_profil_pribadi_mahasiswa/widgets/ktm_card.dart';

void main() {
  group('Profile', () {
    test('fungsi tampil data', () {
      expect(profilAwal.inisial, isNotEmpty);
      expect(profilAwal.teleponFormat, '0812 3456 7890');
      expect(profilAwal.teleponWa, '6281234567890');
      expect(profilAwal.skillTerbaik!.nama, 'IT Support (PC & Printer)');
      expect(profilAwal.kategoriSkill.first, Profile.kategoriSemua);
      expect(
        profilAwal
            .skillBerdasarkanKategori('Web')
            .every((s) => s.kategori == 'Web'),
        isTrue,
      );
    });

    test('fungsi manipulasi data', () {
      final ditambah = profilAwal.tambahHobi(const Hobi(nama: 'Bersepeda'));
      expect(ditambah.hobi.length, profilAwal.hobi.length + 1);
      expect(
        ditambah.tambahHobi(const Hobi(nama: 'bersepeda')).hobi.length,
        ditambah.hobi.length,
        reason: 'duplikat diabaikan',
      );
      expect(profilAwal.hapusHobi(0).hobi.length, profilAwal.hobi.length - 1);
      expect(
        profilAwal.copyWith(status: StatusMahasiswa.cuti).status,
        StatusMahasiswa.cuti,
      );
    });
  });

  testWidgets('halaman profil tampil, tema dan status bisa diganti', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(400, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(const MyApp());
    await tester.pumpAndSettle();

    expect(find.text(profilAwal.nama), findsOneWidget);

    // KTM 3D: ketuk untuk membalik ke sisi belakang (bio), ketuk lagi untuk kembali.
    await tester.tap(find.byType(KtmCard));
    await tester.pumpAndSettle();
    expect(find.text(profilAwal.bio), findsOneWidget);
    expect(find.text(profilAwal.nama), findsNothing);
    await tester.tap(find.byType(KtmCard));
    await tester.pumpAndSettle();
    expect(find.text(profilAwal.nama), findsOneWidget);

    // Geser kartu (miring) lalu lepas: kembali datar tanpa error.
    await tester.drag(find.byType(KtmCard), const Offset(120, 0));
    await tester.pumpAndSettle();
    expect(find.text('Aktif'), findsOneWidget);

    // Toggle dark mode.
    await tester.tap(find.byIcon(Icons.dark_mode_rounded));
    await tester.pumpAndSettle();
    expect(find.byIcon(Icons.light_mode_rounded), findsOneWidget);

    // Ganti status lewat bottom sheet (Cubit).
    await tester.tap(find.text('Aktif'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cuti').last);
    await tester.pumpAndSettle();
    expect(find.text('Cuti'), findsOneWidget);

    final halaman = find.byType(Scrollable).first;

    // Hapus hobi dengan tekan lama, lalu urungkan.
    final jumlahAwal = profilAwal.hobi.length;
    await tester.scrollUntilVisible(
      find.text('Ngoding'),
      200,
      scrollable: halaman,
    );
    await tester.longPress(find.text('Ngoding'));
    await tester.pumpAndSettle();
    expect(find.text('Ngoding dihapus'), findsOneWidget);
    await tester.tap(find.text('Urungkan'));
    await tester.pumpAndSettle();
    expect(find.text('$jumlahAwal'), findsOneWidget);

    // Skill dibatasi 6 di layar sempit, lalu bisa ditampilkan semua.
    await tester.scrollUntilVisible(
      find.textContaining('Tampilkan semua'),
      300,
      scrollable: halaman,
    );
    expect(find.text('Tampilkan semua (12)'), findsOneWidget);
  });
}
