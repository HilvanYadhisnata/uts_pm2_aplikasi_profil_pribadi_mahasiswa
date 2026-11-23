# Aplikasi Profil Pribadi Mahasiswa

UTS Pemrograman Mobile 2, TIF K 24A. Aplikasi Flutter satu halaman yang menampilkan profil
mahasiswa dengan Kartu Tanda Mahasiswa (KTM) 3D interaktif.

- Analisis soal, PRD, pemetaan ketentuan, dan rencana pengerjaan: [docs/PRD.md](docs/PRD.md)
- Rencana desain dan riwayat revisi: [docs/DESIGN.md](docs/DESIGN.md)
- Rencana user research: [docs/USER_RESEARCH.md](docs/USER_RESEARCH.md)

## Struktur

```
lib/
├── main.dart                 # entry point, ThemeData global, toggle tema (setState), BlocProvider
├── cubit/profile_cubit.dart  # Cubit: status & hobi
├── data/profile_data.dart    # data profil
├── models/                   # Profile, Skill, Hobi, enum StatusMahasiswa
├── pages/profil_page.dart    # halaman utama (responsif)
├── theme/app_theme.dart      # palet "Kabut Laut", skala tipe, ThemeData light/dark
└── widgets/                  # KtmCard, InfoCard, SkillItem, HobbyItem, StatusButton, ...
assets/
├── fonts/                    # Plus Jakarta Sans (font lokal, OFL)
└── images/                   # logo_utb.png
```

## Menjalankan

```
flutter pub get
flutter run                                         # debug
flutter run --release --no-tree-shake-icons         # release (lihat catatan)
flutter test                                        # 18 test: unit, widget, aksesibilitas WCAG, regresi
```

Catatan: path proyek ini panjang, sehingga file font FontAwesome melewati batas 260 karakter
Windows saat build release. `--no-tree-shake-icons` menghindari masalah itu.

## Catatan privasi

Data di `lib/data/profile_data.dart` adalah data contoh (dummy). Ganti dengan data asli
sebelum dipakai; taruh pas foto di `assets/images/` lalu isi field `foto`.
