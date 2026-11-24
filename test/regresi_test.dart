// Test regresi untuk bug yang ditemukan saat code review.
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:uts_pm2_aplikasi_profil_pribadi_mahasiswa/cubit/profile_cubit.dart';
import 'package:uts_pm2_aplikasi_profil_pribadi_mahasiswa/data/profile_data.dart';
import 'package:uts_pm2_aplikasi_profil_pribadi_mahasiswa/main.dart';
import 'package:uts_pm2_aplikasi_profil_pribadi_mahasiswa/models/profile.dart';
import 'package:uts_pm2_aplikasi_profil_pribadi_mahasiswa/widgets/hobby_item.dart';

Future<void> _buka(WidgetTester tester) async {
  tester.view.physicalSize = const Size(400, 2600);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(const MyApp());
  await tester.pumpAndSettle();
}

void main() {
  group('ProfileCubit', () {
    test('hapusHobi berdasarkan nama; pemicu kedua diabaikan', () {
      final cubit = ProfileCubit(profilAwal);
      final pertama = cubit.hapusHobi('Ngoding');
      expect(pertama?.hobi.nama, 'Ngoding');
      expect(pertama?.index, 0);
      expect(cubit.hapusHobi('Ngoding'), isNull);
      expect(cubit.state.hobi.length, profilAwal.hobi.length - 1);
      cubit.close();
    });

    test('pulihkanHobi tidak membuat duplikat', () {
      final cubit = ProfileCubit(profilAwal);
      final dihapus = cubit.hapusHobi('Futsal')!;
      cubit.pulihkanHobi(dihapus.index, dihapus.hobi);
      cubit.pulihkanHobi(dihapus.index, dihapus.hobi);
      expect(cubit.state.hobi.where((h) => h.nama == 'Futsal').length, 1);
      cubit.close();
    });
  });

  test('konstanta kategori dipakai konsisten', () {
    expect(profilAwal.kategoriSkill.first, Profile.kategoriSemua);
    expect(
      profilAwal.skillBerdasarkanKategori(Profile.kategoriSemua).length,
      profilAwal.skill.length,
    );
  });

  testWidgets(
    '#1 dialog tambah hobi tidak memakai controller yang sudah dibuang',
    (tester) async {
      await _buka(tester);
      await tester.tap(find.byTooltip('Tambah hobi'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), 'Bersepeda');
      await tester.tap(find.widgetWithText(FilledButton, 'Tambah'));
      // Pompa frame demi frame selama animasi tutup dialog.
      for (var i = 0; i < 30; i++) {
        await tester.pump(const Duration(milliseconds: 16));
      }
      expect(tester.takeException(), isNull);
      expect(find.text('Bersepeda'), findsOneWidget);
    },
  );

  testWidgets(
    '#2 dua pemicu hapus dalam satu frame hanya menghapus satu hobi',
    (tester) async {
      await _buka(tester);
      final cubit = BlocProvider.of<ProfileCubit>(
        tester.element(find.byType(HobbyItem).first),
      );
      final item = tester.widget<HobbyItem>(find.byType(HobbyItem).first);
      item.onHapus!();
      item.onHapus!(); // sebelum rebuild
      await tester.pump();

      expect(cubit.state.hobi.map((h) => h.nama), [
        'Main Game',
        'Futsal',
      ], reason: 'hanya Ngoding yang terhapus');
      expect(find.text('Ngoding dihapus'), findsOneWidget);

      await tester.pumpAndSettle(); // tunggu SnackBar selesai muncul
      await tester.tap(find.text('Urungkan'));
      await tester.pumpAndSettle();
      expect(cubit.state.hobi.map((h) => h.nama), [
        'Ngoding',
        'Main Game',
        'Futsal',
      ]);
    },
  );

  testWidgets('#3 dialog menolak nama hobi duplikat tanpa menutup', (
    tester,
  ) async {
    await _buka(tester);
    await tester.tap(find.byTooltip('Tambah hobi'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'futsal');
    await tester.pump();

    expect(find.text('futsal sudah ada di daftar hobi'), findsOneWidget);
    final tombol = tester.widget<FilledButton>(
      find.widgetWithText(FilledButton, 'Tambah'),
    );
    expect(tombol.onPressed, isNull);
  });
}
