# Aplikasi Profil Pribadi Mahasiswa

Ujian Tengah Semester **Pemrograman Mobile 2** (3 SKS), kelas **TIF K 24A**,
Departemen Teknik Informatika, Universitas Teknologi Bandung.
Dosen: Erryck Norrys, S.Kom. Sifat ujian: take home.

| | |
|---|---|
| Nama | Hilvan Yadhisnata |
| Kelas | TIF K 24A |
| Framework | Flutter 3.44 (Dart 3.12) |
| Platform | Android, iOS, Web, Windows, macOS, Linux |

Aplikasi Flutter **satu halaman** (single page app) yang menampilkan data diri mahasiswa: foto,
nama, NIM, jurusan, kontak, hobi, dan skill. Data ditampilkan dalam Kartu Tanda Mahasiswa (KTM)
3D yang bisa dibalik dan dimiringkan. Tampilannya interaktif, punya mode terang dan gelap, dan
responsif (satu kolom di HP, dua kolom di layar lebar).

## Screenshot

<table>
  <tr>
    <th>HP, mode terang</th>
    <th>HP, mode gelap</th>
    <th>KTM dibalik (bio)</th>
  </tr>
  <tr>
    <td><img src="docs/screenshots/01_hp_terang.png" width="260" alt="Halaman profil penuh di HP, mode terang"></td>
    <td><img src="docs/screenshots/02_hp_gelap.png" width="260" alt="Halaman profil penuh di HP, mode gelap"></td>
    <td valign="top"><img src="docs/screenshots/03_ktm_belakang.png" width="260" alt="Sisi belakang KTM berisi bio"></td>
  </tr>
</table>

**Layar lebar (tablet/desktop), tata letak dua kolom:**

<img src="docs/screenshots/04_desktop.png" width="820" alt="Tata letak dua kolom di layar lebar">

## Fitur

- **KTM 3D interaktif.** Ketuk untuk membalik kartu (depan: foto, nama, NIM, jurusan; belakang:
  bio dan barcode), geser untuk memiringkan. Dibuat dengan `Transform` dan `Matrix4`, tanpa package.
- **Status akademik.** Pilih Aktif, Cuti, Lulus, atau Non-Aktif; badge berganti warna dan ikon.
- **Ringkasan angka.** Jumlah skill, jumlah hobi, dan rata-rata level skill, dihitung dari data.
- **Kontak.** Ketuk email untuk membuka aplikasi email, ketuk nomor untuk membuka WhatsApp
  (`url_launcher`), atau salin lewat tombol di kanan.
- **Hobi.** Tambah hobi lewat dialog (dengan validasi duplikat), ketuk untuk menghapus, lalu
  **Urungkan** dari SnackBar.
- **Skill.** Grid kartu dengan bar level dan predikat (Dasar, Menengah, Mahir), filter per
  kategori, dan tombol "Tampilkan semua".
- **Mode terang/gelap** lewat tombol di AppBar.
- **Responsif.** Di bawah lebar 900 px satu kolom; di atasnya KTM di kiri, konten di kanan.
- **Aksesibilitas.** Kontras WCAG 2.1 AA, teks tetap rapi sampai skala 200%, bisa dipakai dengan
  keyboard dan pembaca layar, animasi mati saat "Hapus animasi" aktif di sistem.

## Pemenuhan ketentuan UTS

### 1. Struktur proyek & arsitektur

| Ketentuan | Pemenuhan |
|---|---|
| Folder `lib/models`, `lib/widgets`, `lib/pages` | Ada, ditambah `cubit/`, `data/`, `theme/` (lihat [Struktur proyek](#struktur-proyek)) |
| `main.dart` sebagai entry point | [lib/main.dart](lib/main.dart) |
| `profil_page.dart` sebagai halaman utama | [lib/pages/profil_page.dart](lib/pages/profil_page.dart) |
| Widget custom InfoCard, SkillItem, HobbyItem | [info_card.dart](lib/widgets/info_card.dart), [skill_item.dart](lib/widgets/skill_item.dart), [hobby_item.dart](lib/widgets/hobby_item.dart) |
| Minimal 1 package eksternal | `font_awesome_flutter` (ikon), `flutter_bloc` (Cubit), `url_launcher` (buka email/WhatsApp) |

### 2. Logika & pemrograman Dart

| Ketentuan | Pemenuhan |
|---|---|
| Class `Profile`: nama, nim, jurusan, email, telepon, hobi (List), skill (List), status (enum) | [lib/models/profile.dart](lib/models/profile.dart) |
| Enum untuk status | `StatusMahasiswa` (aktif, cuti, lulus, nonAktif) di [status_mahasiswa.dart](lib/models/status_mahasiswa.dart). Enhanced enum: tiap nilai membawa label, warna, dan ikon |
| Fungsi untuk **menampilkan** data | `inisial`, `teleponFormat` (0812 3456 7890), `teleponWa`, `rataRataSkill`, `skillTerbaik`, `kategoriSkill`, `skillBerdasarkanKategori()`, `Skill.predikat` |
| Fungsi untuk **memanipulasi** data | `copyWith()`, `tambahHobi()` (menolak duplikat), `hapusHobi()` |
| Penggunaan List | `List<Hobi>`, `List<Skill>`, daftar kontak, daftar kategori |

### 3. Tampilan UI (widgets & layout)

| Widget | Dipakai di |
|---|---|
| `Stack` | Lapisan KTM ([ktm_card.dart](lib/widgets/ktm_card.dart)), latar aurora ([aurora_background.dart](lib/widgets/aurora_background.dart)), transisi grid skill |
| `Text`, `Image`, `Icon` | Seluruh halaman; `Image.asset` untuk foto dan logo UTB di KTM; `Icon` dan `FaIcon` |
| `Row` & `Column` | Isi KTM, header, kartu skill, tata letak dua kolom |
| `Container` | Badge, foto KTM, ikon kategori, dll. |
| `Card` / `ListTile` | `Card` untuk kontak, status, dan skill; `ListTile` di `InfoCard` dan dialog pilih status |
| `ListView.builder` | Daftar kontak dan daftar hobi ([profil_page.dart](lib/pages/profil_page.dart)) |
| `GridView.builder` | Grid skill ([profil_page.dart](lib/pages/profil_page.dart)) |
| Custom widget | `KtmCard`, `InfoCard`, `SkillItem`, `HobbyItem`, `StatusButton`, `StatItem`, `SectionTitle`, `ProfileHeader`, `AuroraBackground`, `FocusRing`, `GradientIconButton`, `GradientBar` |

### 4. Tema dan styling

| Ketentuan | Pemenuhan |
|---|---|
| `ThemeData` global di `MaterialApp` | `AppTheme.light` dan `AppTheme.dark` di [app_theme.dart](lib/theme/app_theme.dart), dipasang di `theme` / `darkTheme` |
| Palet warna konsisten | Palet "Kabut Laut": primary biru `#1D4E89`, secondary teal `#0F8B8D`, background `#F4F6F8` (gelap `#0E1621`) |
| Font custom | Font lokal **Plus Jakarta Sans** (`assets/fonts`, lisensi OFL) yang didaftarkan di `pubspec.yaml` |
| UI konsisten dan proporsional | Token jarak, radius, dan durasi animasi terpusat di `app_theme.dart` |

### 5. State management

| Ketentuan | Pemenuhan |
|---|---|
| `StatefulWidget` | `MyApp`, `ProfilPage`, `KtmCard`, `FocusRing` |
| **(Bonus)** `setState()` untuk mode gelap/terang | `_toggleTheme()` di [main.dart](lib/main.dart) mengganti `ThemeMode` |
| **(Bonus)** Cubit/Bloc sederhana | `ProfileCubit` di [profile_cubit.dart](lib/cubit/profile_cubit.dart): `ubahStatus()`, `tambahHobi()`, `hapusHobi()`, `pulihkanHobi()`; dipakai lewat `BlocProvider` dan `BlocBuilder` |

### 6. Optimasi & builder

| Ketentuan | Pemenuhan |
|---|---|
| `ListView.builder` | Kontak dan hobi |
| `GridView.builder` | Skill |
| Custom widget untuk menghindari kode duplikat | Satu `InfoCard` untuk semua kontak, satu `SkillItem` untuk semua skill, satu `HobbyItem` untuk semua hobi, `SectionTitle` untuk semua judul section |

## Struktur proyek

```
lib/
├── main.dart                   # entry point, ThemeData global, toggle tema (setState), BlocProvider
├── cubit/
│   └── profile_cubit.dart      # Cubit: status & hobi (+ urungkan hapus)
├── data/
│   └── profile_data.dart       # isi profil
├── models/
│   ├── profile.dart            # class Profile + fungsi tampil/manipulasi data
│   ├── skill.dart              # class Skill (level, predikat)
│   ├── hobi.dart               # class Hobi
│   └── status_mahasiswa.dart   # enum StatusMahasiswa
├── pages/
│   └── profil_page.dart        # halaman utama (responsif)
├── theme/
│   └── app_theme.dart          # palet, tipografi, ThemeData light/dark
└── widgets/                    # KtmCard, InfoCard, SkillItem, HobbyItem, StatusButton, ...
assets/
├── fonts/                      # Plus Jakarta Sans
└── images/                     # profile.jpg, logo_utb.png
test/                           # 19 test: unit, widget, aksesibilitas, regresi
tool/screenshot_test.dart       # pembuat screenshot README
docs/                           # PRD, desain, user research, screenshot
```

## Package

| Package | Fungsi |
|---|---|
| [font_awesome_flutter](https://pub.dev/packages/font_awesome_flutter) | Ikon skill, hobi, dan WhatsApp |
| [flutter_bloc](https://pub.dev/packages/flutter_bloc) | `Cubit`, `BlocProvider`, `BlocBuilder` |
| [url_launcher](https://pub.dev/packages/url_launcher) | Membuka email (`mailto:`) dan WhatsApp (`wa.me`) |

## Menjalankan

```
flutter pub get
flutter run                                         # debug
flutter run --release --no-tree-shake-icons         # release
flutter test                                        # 19 test
flutter test tool/screenshot_test.dart --update-goldens   # buat ulang screenshot di docs/screenshots
```

Catatan build release di Windows: path proyek ini panjang, sehingga file font FontAwesome
melewati batas 260 karakter saat tree-shaking ikon. `--no-tree-shake-icons` menghindari masalah itu.

## Pengujian

`flutter test` menjalankan 19 test:

- **Unit:** fungsi tampil dan manipulasi data di `Profile`, termasuk penolakan hobi duplikat.
- **Widget:** halaman tampil, KTM bisa dibalik, tema dan status bisa diganti, hobi bisa dihapus
  lalu diurungkan, tombol "Tampilkan semua" skill.
- **Aksesibilitas (WCAG 2.1):** kontras warna, area sentuh ≥ 48 dp, teks 200%, navigasi
  keyboard, label pembaca layar; di mode terang dan gelap.
- **Regresi:** bug yang pernah diperbaiki tidak muncul lagi.

## Dokumentasi lain

- Analisis soal, PRD, dan rencana pengerjaan: [docs/PRD.md](docs/PRD.md)
- Rencana desain dan riwayat revisi: [docs/DESIGN.md](docs/DESIGN.md)
- Rencana user research: [docs/USER_RESEARCH.md](docs/USER_RESEARCH.md)

## Catatan data

Nama di aplikasi asli. NIM, email, nomor telepon, dan bio di
[lib/data/profile_data.dart](lib/data/profile_data.dart) adalah **data contoh** karena repositori
ini publik. Foto profil adalah gambar ilustrasi Sagittarius A*, bukan pas foto.
