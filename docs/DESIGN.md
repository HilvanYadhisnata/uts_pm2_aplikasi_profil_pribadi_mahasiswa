# Rencana Desain

## Arah Visual
"Kartu nama digital": bersih, banyak ruang kosong, satu warna utama yang tegas dan satu aksen hangat.
Sudut membulat 20 px, bayangan tipis, tanpa ornamen berlebihan.

## Palet

| Token | Light | Dark | Dipakai untuk |
|-------|-------|------|---------------|
| primary | `#1E3A8A` (navy) | `#93B4FF` | AppBar ikon, judul section, bar skill |
| secondary | `#F59E0B` (amber) | `#FBBF24` | isian: chip terpilih, tombol tambah |
| amber-ink | `#B45309` | `#FBBF24` | ikon amber di atas latar amber muda (kontras ≥ 3:1) |
| background | `#F5F6FA` | `#0F1420` | latar Scaffold |
| surface | `#FFFFFF` | `#1A2133` | Card |
| header gradient | `#1E3A8A → #3B5BDB` | `#16254F → #2A3F86` | cover di header |

Warna status: Aktif hijau `#16A34A`, Cuti amber `#D97706`, Lulus biru `#2563EB`, Non-Aktif merah `#DC2626`.

## Tipografi
Plus Jakarta Sans sebagai **font lokal** (`assets/fonts`, weight 400–800) untuk semua teks.
Nama 28/800, angka statistik 24/800, judul section 18/700, isi 15/500, label 13/600.

> Revisi setelah design critique: sebelumnya memakai `google_fonts`, tetapi `textTheme` dari package itu
> mengunci nama keluarga ke ketebalan Regular sehingga `fontWeight` di widget tidak berpengaruh di Android.

## Layout

```
HP (< 900 px)                       Desktop (>= 900 px)
┌──────────────────────┐            ┌────────────┬─────────────────────────┐
│ AppBar   [status][☾] │            │ AppBar                  [status][☾] │
│┌────────────────────┐│            ├────────────┼─────────────────────────┤
││ cover gradient     ││            │ Header     │ Kontak (list)           │
││      (foto)  ●Aktif││  Stack     │ (foto,     │ Skill  [chip filter]    │
│└────────────────────┘│            │  nama,     │ ┌───┬───┬───┐ Grid      │
│  Nama / NIM / Jurusan│            │  stats)    │ └───┴───┴───┘           │
│ [12 Skill][5 Hobi][80%]  Row      │            │ Hobi  → → →             │
│ Kontak                │ ListView  └────────────┴─────────────────────────┘
│  ▢ email      (copy)  │ Card+ListTile
│ Skill  [Semua][Mobile]│ ChoiceChip
│  ┌────┐┌────┐         │ GridView.builder (2–4 kolom)
│ Hobi  ◯ ◯ ◯ ◯ →  [+]  │ ListView.builder horizontal
└──────────────────────┘
```

## Komponen
- **ProfileHeader** — Stack: cover gradient + foto bulat bertepi putih + badge status di pojok foto.
- **StatItem** — angka besar + label, dipakai 3x dalam Row.
- **SectionTitle** — ikon + judul + aksi opsional di kanan.
- **InfoCard** — Card + ListTile: ikon dalam Container bulat, label, nilai, ikon salin.
- **SkillItem** — Card: ikon FontAwesome, nama, kategori, `LinearProgressIndicator` + persen.
- **HobbyItem** — Container bulat berwarna + ikon + label; tekan lama untuk hapus.

## Interaksi
- Ketuk kontak → salin ke clipboard + SnackBar.
- Ketuk badge/ikon status → bottom sheet pilih status.
- Tombol ☾/☀ → ganti tema dengan animasi bawaan `MaterialApp`.
- Tombol + di section hobi → dialog tambah hobi.

## Revisi Setelah Design Critique

| Temuan | Perbaikan |
|--------|-----------|
| Semua teks tampil Regular | Font lokal dengan 5 ketebalan; skala tipe eksplisit di `AppTheme` |
| Hobi tenggelam di bawah | Urutan: Kontak → Hobi → Skill; skill dibatasi 6 + "Tampilkan semua" di HP |
| NIM/jurusan tampil berulang | Kontak hanya Email & Telepon dalam **satu** kartu bergaris pemisah |
| Status ganda & ambigu | Ikon status di AppBar dihapus; `StatusButton` 48 dp dengan ▾ di bawah nama |
| Hapus hobi tak terlihat | Keterangan "Tekan lama hobi untuk menghapus" + SnackBar "Urungkan" |
| Lingkaran cover keruh | Dua lingkaran putih transparan |
| Ikon amber kontras rendah | Warna `amberInk` `#B45309` |
| Persen + predikat + bar (berulang) | Kartu skill: ikon + nama, bar, predikat |
| Meta "A · B" | Dipecah menjadi baris sendiri |
| Radius seragam | Bertingkat: header 28, grup 20, item 16 |

## Revisi 2: KTM 3D Interaktif

**Konsep:** header diganti Kartu Tanda Mahasiswa (rasio kartu ID-1, 85,6 × 54 mm). Satu-satunya
elemen "berani" di halaman; bagian lain tetap tenang.

| Interaksi | Implementasi | Biaya |
|-----------|--------------|-------|
| Geser horizontal → kartu miring (rotasi Y, X dari posisi jari) | `Transform` + `Matrix4` dengan perspektif `setEntry(3, 2, 0.0011)` | Tanpa package |
| Lepas → memantul kembali datar | `AnimationController` + `Curves.elasticOut` | — |
| Ketuk → berbalik 180° ke sisi belakang (bio, strip magnetik, barcode dari NIM) | rotasi Y 0→π, sisi belakang dirotasi π agar tidak terbalik | `CustomPainter` untuk barcode |
| Kilau hologram bergeser mengikuti kemiringan | `LinearGradient` dengan `stops` dari sudut | — |
| Bayangan bergeser berlawanan arah | `BoxShadow.offset` dari sudut | — |
| Animasi masuk sekali saat dibuka | dilewati jika `MediaQuery.disableAnimations` | — |

Catatan UX:
- Hanya geser **horizontal** yang memiringkan kartu, jadi scroll vertikal halaman tetap berjalan.
- Kartu dibungkus `RepaintBoundary` agar animasi tidak memicu repaint seluruh halaman.
- `Semantics` kartu menyebut nama, NIM, dan cara membalik.
- Status akademik + ringkasan angka dipindah ke kartu di bawah KTM.

## Revisi 3: Palet "Aurora" (gradien futuristik)

Navy + amber diganti palet aurora agar tampilan tidak polos.

| Token | Terang | Gelap | Dipakai untuk |
|-------|--------|-------|---------------|
| indigo | `#4F46E5` | `#818CF8` | primary, teks penekanan, chip terpilih |
| violet | `#7C3AED` | `#A78BFA` | titik tengah gradien |
| cyan | `#06B6D4` | `#22D3EE` | ujung gradien, kilau hologram |
| fuchsia | `#D946EF` | `#F0ABFC` | aksen tipis (latar, cincin hobi, hologram) |
| background | `#F3F4FF` | `#0B1022` | dasar halaman |

Penempatan gradien (dibatasi):
- **Latar** — `AuroraBackground`: 4 cahaya radial statis (indigo, cyan, fuchsia, violet) dilukis sekali
  dengan `CustomPainter` + `RepaintBoundary`. Tanpa `BackdropFilter`/blur agar ringan.
- **KTM** — gradien indigo tua → indigo → cyan, kilau hologram cyan–fuchsia, tepi kaca tipis.
- **Aksen** — `GradientIconTile` (ikon section), `GradientIconButton` (tombol +), `GradientBar`
  (level skill), `GradientText` (angka statistik), cincin `SweepGradient` di item hobi.
- **Kartu isi** — surface 78–86% opak agar aurora sedikit tembus tanpa mengorbankan kontras teks.

Status akademik tetap memakai warna semantik (hijau/amber/biru/merah) agar maknanya tidak hilang.

## Revisi 4: Palet "Kabut Laut" (menggantikan Aurora)

Masukan: ungu terasa terlalu mencolok; diminta modern tapi kalem. Ungu dan fuchsia dihapus,
gradien dibuat dua warna saja, dan cahaya latar diredupkan ±50%.

| Token | Terang | Gelap | Dipakai untuk |
|-------|--------|-------|---------------|
| biru baja | `#1D4E89` | `#8DB8E8` | primary, teks penekanan, chip terpilih |
| teal | `#0F8B8D` | `#5CC8C2` | ujung gradien |
| aqua lembut | `#7FB7BE` | `#A7D8DC` | aksen tipis (latar, cincin hobi, kilau KTM) |
| background | `#F4F6F8` | `#0E1621` | dasar halaman |

- Gradien merek: biru baja → teal (dua warna).
- KTM: `#132A44` → `#1D4E89` → `#0F6E73`; kilau hologram putih + aqua.
- Komponen gradien (`GradientIconTile`, `GradientIconButton`, `GradientBar`, `GradientText`,
  cincin hobi) tidak berubah strukturnya — hanya token warnanya.

## Revisi 5: Aksesibilitas (WCAG 2.1 AA)

Hasil audit menemukan 9 masalah; semuanya diperbaiki dan dijaga oleh `test/accessibility_test.dart`.

| # | Temuan | WCAG | Perbaikan |
|---|--------|------|-----------|
| 1 | Teks status kontras 2,8–4,4:1 | 1.4.3 | `StatusMahasiswa.warnaTeks(brightness)` — teks gelap di mode terang, terang di mode gelap (5,4–8,5:1) |
| 2 | Teks 200% overflow (KTM, skill, hobi) | 1.4.4 | Tinggi KTM, grid skill, dan baris hobi mengikuti `MediaQuery.textScalerOf` |
| 3 | Label KTM 72% = 3,9:1 | 1.4.3 | Opasitas 85% (4,8:1) |
| 4 | KTM tidak bisa difokus keyboard | 2.1.1 | `FocusableActionDetector`: Tab untuk fokus, Enter/Spasi untuk membalik |
| 5 | Hapus hobi hanya tekan lama | 2.1.1 | `CallbackShortcuts`: Delete/Backspace saat hobi terfokus |
| 6 | Indikator fokus samar | 2.4.7 | `FocusRing`: cincin 3 px warna primary (7,7–8,8:1), hanya saat navigasi keyboard |
| 7 | Tombol status tanpa aksi pembaca layar | 4.1.2 | `Semantics(onTap:)` eksplisit |
| 8 | Tombol tambah hobi tanpa aksi | 4.1.2 | `Semantics` di lapisan terluar (di luar `Tooltip`) + `onTap` |
| 9 | Label status tergabung dengan angka statistik | 4.1.2 | `Semantics(container: true)` |

Item hobi juga mendapat aksi `onLongPress` dan aksi kustom "Hapus hobi" untuk TalkBack.

Catatan: scan otomatis `textContrastGuideline` lulus meski warna status gagal — kontras dihitung
ulang manual dengan rumus WCAG.

## Revisi 6: Design Critique (skor 26/40)

| Temuan | Perbaikan |
|--------|-----------|
| Kontak hanya bisa disalin (tugas T2 "kirim WA" butuh salin → pindah aplikasi) | Ketuk baris membuka email (`mailto:`) / WhatsApp (`wa.me`) lewat `url_launcher`; tombol salin 48 dp tetap ada; jika aplikasi tidak ada, otomatis disalin |
| Desktop: konten melayang di tengah, KTM kecil | `Align(topCenter)`, kolom KTM 380 → 440 px, lebar maks 1180 px |
| Kartu statistik mengulang info & angka gradien | Ringkasan sebaris tenang ("12 skill · 3 hobi · 74% rata-rata level"), tanpa `GradientText` |
| Skill: predikat sama semua, nama terpotong, 4 kolom sempit | Angka level di samping predikat, nama sampai 3 baris, grid maks 250 px per kolom, tepi chip memudar sebagai tanda bisa digeser |
| Tambah hobi divalidasi setelah dialog tertutup | Validasi langsung di dialog (`errorText` duplikat, tombol Tambah nonaktif saat kosong) |
| Hapus hobi hanya tekan lama | Ketuk hobi → menu "Hapus …" (tekan lama, Delete, dan aksi TalkBack tetap ada) |
| Tombol + terpisah jauh dari daftar | Item "Tambah" di ujung daftar hobi |

## Revisi 7: Gerak (motion)

Token di `AppMotion` (`lib/theme/app_theme.dart`): cepat 200 ms, sedang 300 ms, kurva `easeOutCubic`.
Semua durasi menjadi nol saat "Hapus animasi" aktif di HP (`MediaQuery.disableAnimations`).

| Perubahan | Gerak |
|-----------|-------|
| Ganti kategori skill | Fade-through Material: grid lama hilang 90 ms, grid baru masuk mulai 30% dari 300 ms; tinggi grid + tombol "Tampilkan semua" berubah sekali dengan `Easing.standard` |
| Hobi baru / dipulihkan | Memudar + membesar 0,9 → 1 dalam 260 ms |
| Ganti status | Warna badge berpindah 300 ms, label crossfade 200 ms |

Diverifikasi dengan rekaman layar di HP (normal & animasi dimatikan) dan reviewer gerak independen.

## Revisi 8: Judul section lebih tegas

`SectionTitle` tanpa kotak ikon: judul `headlineSmall` (24/800), keterangan di bawahnya, lalu garis 2 px bergradien merek (biru baja → teal) yang memudar ke kanan, mengikuti tepi KTM. `GradientIconTile` dihapus karena tidak dipakai lagi.

## Revisi 9: Warna kategori & level skill

`AppColors.kategori()`: enam rona redup tanpa ungu, kontras ≥ 4.5:1 di kartu terang dan gelap. Dipakai di kotak ikon kartu skill dan titik di chip filter.

| Kategori | Terang | Gelap |
|----------|--------|-------|
| Mobile | `#1D4E89` | `#8DB8E8` |
| Web | `#0F6E73` | `#5CC8C2` |
| Data | `#8A6A1F` | `#E0C27A` |
| Jaringan | `#3F7A4F` | `#8FCB9E` |
| IT Support | `#9A4F2E` | `#E6A383` |
| Desain | `#4A5D73` | `#A9B8CA` |

Skill "Mahir" mendapat tepi dan label teal (`AppColors.mahir()`, 6:1). Makna tetap juga tertulis (nama kategori, kata "Mahir"), jadi tidak bergantung pada warna saja.

## Revisi 10: Lebih tenang

| Temuan | Perbaikan |
|--------|-----------|
| Judul section (Revisi 8) terasa kasar | 24/800 → 20/700; garis 2 px → 1 px, opasitas 60%→0, memudar di 75% lebar |
| Ringkasan angka di bawah status tidak rapi (garis pemisah, jarak tidak rata) | Garis pemisah dihapus; tiga kolom sama lebar: angka (digit tabular) di atas label kecil, rata tengah |
| Teks kontak turun dari tengah | Label + nilai satu kolom di `ListTile.title`; `leadingDistribution: even` di seluruh skala tipe; nilai kontak memakai digit tabular |
