// Test aksesibilitas (WCAG 2.1 AA) — mencegah regresi temuan audit.
import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:uts_pm2_aplikasi_profil_pribadi_mahasiswa/data/profile_data.dart';
import 'package:uts_pm2_aplikasi_profil_pribadi_mahasiswa/main.dart';
import 'package:uts_pm2_aplikasi_profil_pribadi_mahasiswa/widgets/gradient_widgets.dart';
import 'package:uts_pm2_aplikasi_profil_pribadi_mahasiswa/widgets/hobby_item.dart';
import 'package:uts_pm2_aplikasi_profil_pribadi_mahasiswa/widgets/ktm_card.dart';
import 'package:uts_pm2_aplikasi_profil_pribadi_mahasiswa/widgets/status_button.dart';

Future<void> _buka(
  WidgetTester tester, {
  double skalaTeks = 1,
  bool gelap = false,
}) async {
  tester.view.physicalSize = const Size(400, 2600);
  tester.view.devicePixelRatio = 1;
  tester.platformDispatcher.textScaleFactorTestValue = skalaTeks;
  addTearDown(tester.view.reset);
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
  await tester.pumpWidget(const MyApp());
  await tester.pumpAndSettle();
  if (gelap) {
    await tester.tap(find.byIcon(Icons.dark_mode_rounded));
    await tester.pumpAndSettle();
  }
}

SemanticsData _sem(WidgetTester tester, Finder f) =>
    tester.getSemantics(f.first).getSemanticsData();

void main() {
  for (final gelap in [false, true]) {
    final mode = gelap ? 'gelap' : 'terang';

    testWidgets('[$mode] 2.5.5 area sentuh ≥ 48 dp', (tester) async {
      final h = tester.ensureSemantics();
      await _buka(tester, gelap: gelap);
      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      h.dispose();
    });

    testWidgets('[$mode] 4.1.2 elemen yang bisa diketuk berlabel', (
      tester,
    ) async {
      final h = tester.ensureSemantics();
      await _buka(tester, gelap: gelap);
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      h.dispose();
    });

    testWidgets('[$mode] 1.4.3 kontras teks', (tester) async {
      final h = tester.ensureSemantics();
      await _buka(tester, gelap: gelap);
      await expectLater(tester, meetsGuideline(textContrastGuideline));
      h.dispose();
    });
  }

  testWidgets('1.4.4 teks 200% tidak membuat layout overflow', (tester) async {
    await _buka(tester, skalaTeks: 2.0);
    expect(tester.takeException(), isNull);
  });

  testWidgets('4.1.2 tombol custom punya aksi untuk pembaca layar', (
    tester,
  ) async {
    final h = tester.ensureSemantics();
    await _buka(tester);

    final status = _sem(tester, find.byType(StatusButton));
    expect(status.hasAction(SemanticsAction.tap), isTrue);
    expect(
      status.label,
      'Status Aktif',
      reason: 'tidak tergabung dengan angka statistik',
    );

    expect(
      _sem(
        tester,
        find.byType(GradientIconButton),
      ).hasAction(SemanticsAction.tap),
      isTrue,
    );

    final hobi = _sem(tester, find.byType(HobbyItem));
    expect(hobi.hasAction(SemanticsAction.longPress), isTrue);
    expect(hobi.hasAction(SemanticsAction.customAction), isTrue);
    h.dispose();
  });

  testWidgets('2.1.1 KTM bisa difokus dan dibalik dengan keyboard', (
    tester,
  ) async {
    await _buka(tester);
    // Tab pertama: tombol tema; Tab kedua: KTM.
    var ketemu = false;
    for (var i = 0; i < 4 && !ketemu; i++) {
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      final ctx = FocusManager.instance.primaryFocus?.context;
      ketemu = ctx?.findAncestorWidgetOfExactType<KtmCard>() != null;
    }
    expect(ketemu, isTrue, reason: 'KTM harus masuk urutan Tab');

    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();
    expect(
      find.text(profilAwal.bio),
      findsOneWidget,
      reason: 'Enter membalik kartu',
    );
  });

  testWidgets('2.1.1 hobi bisa dihapus dengan tombol Delete', (tester) async {
    await _buka(tester);
    final jumlahAwal = profilAwal.hobi.length;
    // Tab sampai fokus berada di item hobi pertama.
    for (var i = 0; i < 20; i++) {
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      final ctx = FocusManager.instance.primaryFocus?.context;
      if (ctx?.findAncestorWidgetOfExactType<HobbyItem>() != null) break;
    }
    await tester.sendKeyEvent(LogicalKeyboardKey.delete);
    await tester.pumpAndSettle();
    expect(find.byType(HobbyItem), findsNWidgets(jumlahAwal - 1));
  });
}
