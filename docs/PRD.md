# PRD — Aplikasi Profil Pribadi Mahasiswa

**Mata kuliah:** Pemrograman Mobile 2 (UTS, take home) · **Kelas:** TIF K 24A
**Platform:** Flutter (Android, Web, Desktop) · **Tipe:** Single Page App

## 1. Analisis Soal

Soal meminta aplikasi profil pribadi mahasiswa satu halaman yang menampilkan foto, nama, NIM,
jurusan, kontak, hobi, dan skill, dengan tampilan menarik, interaktif, dan responsif.
Penilaian dibagi enam ketentuan; tabel berikut memetakan setiap butir ke implementasinya.

| # | Ketentuan | Implementasi |
|---|-----------|--------------|
| 1 | Folder `models/`, `widgets/`, `pages/` | `lib/models`, `lib/widgets`, `lib/pages` (+ `lib/cubit`, `lib/theme`, `lib/data`) |
| 1 | `main.dart` entry point | `lib/main.dart`: `main()` + `MyApp` (MaterialApp, tema, BlocProvider) |
| 1 | `profil_page.dart` | `lib/pages/profil_page.dart` |
| 1 | Custom widget InfoCard/SkillItem/HobbyItem | `info_card.dart`, `skill_item.dart`, `hobby_item.dart` + `ktm_card.dart`, `profile_header.dart`, `status_button.dart`, `section_title.dart`, `stat_item.dart`, `gradient_widgets.dart`, `aurora_background.dart` |
| 1 | 1 package eksternal | `font_awesome_flutter`, `flutter_bloc` (font custom memakai font lokal) |
| 2 | Class `Profile` (nama, nim, jurusan, email, telepon, hobi List, skill List, status enum) | `lib/models/profile.dart` |
| 2 | Enum status | `enum StatusMahasiswa { aktif, cuti, lulus, nonAktif }` (enhanced enum: label, warna, ikon) |
| 2 | Fungsi tampil/manipulasi data | `rataRataSkill`, `skillTerbaik`, `skillBerdasarkanKategori`, `inisial`, `teleponFormat`, `copyWith`, `tambahHobi`, `hapusHobi` (+ `ProfileCubit.pulihkanHobi` untuk Urungkan) |
| 2 | List | `List<Hobi>`, `List<Skill>`, list kontak |
| 3 | Stack, Text, Image, Icon, Row, Column, Container, Card/ListTile, ListView.builder, GridView.builder, Custom Widget | KTM 3D (Stack + Image + Transform/Matrix4), kontak (ListView.builder + Card/ListTile), skill (GridView.builder), hobi (ListView.builder horizontal) |
| 4 | ThemeData global, palet konsisten, font custom | `lib/theme/app_theme.dart`: `ColorScheme` light & dark dengan palet gradien "Kabut Laut" (biru baja–teal), font lokal Plus Jakarta Sans (`assets/fonts`) |
| 5 | StatefulWidget | `MyApp` (tema), `ProfilPage` (filter & tampilkan semua skill), `KtmCard` (miring & balik kartu) |
| 5 | **Bonus** setState untuk dark/light | Tombol tema di AppBar → `setState` di `MyApp` |
| 5 | **Bonus** Cubit sederhana | `ProfileCubit` mengelola status mahasiswa dan daftar hobi |
| 6 | ListView.builder, GridView.builder, custom widget anti duplikat | Seluruh list dibangun dengan builder; item berulang memakai widget custom |

## 2. Tujuan Produk

Menampilkan identitas mahasiswa sebagai "kartu nama digital" yang rapi, mudah dibaca, dan
bisa sedikit diubah langsung dari aplikasi.

## 3. Fitur

**Wajib**
- F1. Header profil: **KTM 3D interaktif** (geser untuk miring, ketuk untuk membalik) berisi foto, nama, NIM, jurusan; sisi belakang berisi bio dan barcode NIM.
- F2. Ringkasan angka: jumlah skill, jumlah hobi, rata-rata level skill.
- F3. Kontak: email dan telepon dalam InfoCard; ketuk untuk menyalin ke clipboard (SnackBar).
- F4. Skill: grid kartu dengan ikon, nama, bar level, dan predikat; filter kategori lewat ChoiceChip; 6 teratas + "Tampilkan semua" di HP.
- F5. Hobi: daftar horizontal berisi HobbyItem.
- F6. Responsif: 1 kolom di HP, 2 kolom (profil di kiri, konten di kanan) di layar ≥ 900 px; jumlah kolom grid skill mengikuti lebar.

**Bonus / interaktif**
- F7. Toggle light/dark mode (setState).
- F8. Ganti status mahasiswa via bottom sheet (Cubit).
- F9. Tambah hobi via dialog dan hapus hobi dengan tekan lama + Urungkan (Cubit).

## 4. Non-Goals
Tidak ada backend, login, multi halaman, atau penyimpanan permanen. Data awal ada di `lib/data/profile_data.dart`.

## 5. Kriteria Selesai
- `flutter analyze` tanpa error/warning.
- `flutter test` lulus (smoke test halaman profil, toggle tema, ganti status).
- Tampilan benar di lebar HP (~390 px) dan desktop (~1280 px), light dan dark.

## 6. Rencana Pengerjaan

| Tahap | Pekerjaan | Output |
|-------|-----------|--------|
| 1 | Analisis soal & PRD | `docs/PRD.md` |
| 2 | Rencana desain (palet, tipografi, layout, komponen) | `docs/DESIGN.md` |
| 3 | Setup: package, struktur folder, aset foto | `pubspec.yaml`, `assets/images/` |
| 4 | Model & data: `Profile`, `Skill`, `Hobi`, enum status, data dummy | `lib/models`, `lib/data` |
| 5 | Tema global light/dark | `lib/theme/app_theme.dart` |
| 6 | State: `ProfileCubit` + setState tema | `lib/cubit`, `lib/main.dart` |
| 7 | Widget custom | `lib/widgets/*` |
| 8 | Halaman profil responsif | `lib/pages/profil_page.dart` |
| 9 | Test, analyze, cek visual | `test/widget_test.dart` |
