# Rencana User Research — Aplikasi Profil Pribadi Mahasiswa

## 1. Tujuan

Soal UTS meminta tampilan yang **menarik, interaktif, dan responsif**. Riset ini menguji apakah ketiga hal
itu benar-benar dirasakan pengguna, bukan hanya ada di kode.

Pertanyaan riset:
1. Apakah pengguna bisa menemukan informasi inti (nama, NIM, jurusan, kontak, skill, hobi) dalam < 10 detik?
2. Apakah fitur interaktif bisa **ditemukan sendiri** tanpa diberi tahu? (salin kontak, ganti status, filter skill, tambah/hapus hobi, mode gelap)
3. Apakah tampilan terasa rapi dan konsisten di HP maupun layar lebar, terang maupun gelap?

Di luar cakupan: kebutuhan bisnis, monetisasi, dan fitur multi halaman.

## 2. Metode

| Metode | Alasan | Peserta | Waktu |
|--------|--------|---------|-------|
| **Usability testing** (moderated, think-aloud) | Menguji flow & fitur yang sudah jadi | 5 orang | ±20 menit/orang |
| **Kuesioner singkat** setelah tes (SEQ + 5 butir skala 1–5) | Angka pendukung untuk laporan | 5 orang yang sama | 3 menit |

Lima peserta cukup untuk menemukan sebagian besar masalah usability yang besar. Survei besar
(100+ responden) atau A/B testing tidak sepadan untuk skala tugas UTS.

## 3. Peserta

- 5 mahasiswa (teman sekelas/angkatan lain), **minimal 2 orang yang bukan anak IT**, supaya tidak "terlalu paham" Flutter.
- Campuran: ≥ 1 pengguna yang biasa memakai mode gelap.
- Perangkat: HP Android peserta sendiri jika memungkinkan (APK `build/app/outputs/flutter-apk/app-release.apk`), plus 1 sesi di browser/desktop untuk mengecek layout lebar.

## 4. Jadwal (1 minggu)

| Hari | Kegiatan |
|------|----------|
| 1 | Finalisasi skrip, uji coba ke 1 teman (pilot) |
| 2–4 | 5 sesi tes |
| 5 | Affinity mapping & prioritas |
| 6 | Perbaikan aplikasi untuk temuan prioritas tinggi |
| 7 | Tulis ringkasan untuk laporan UTS |

## 5. Panduan Sesi (±20 menit)

**Pemanasan (2 menit)**
- "Yang dites aplikasinya, bukan kamu. Tidak ada jawaban salah."
- "Tolong ucapkan apa yang kamu pikirkan sambil mencoba."
- Minta izin mencatat (dan merekam layar, jika mau).

**Konteks (3 menit)**
- "Kalau mau tahu profil seseorang (teman, kandidat asisten lab), biasanya lihat di mana?"
- "Info apa yang paling pertama kamu cari?"

**Tugas (10 menit).** Jangan menyebut nama tombol/ikon. Catat: berhasil/tidak, waktu, jalan yang ditempuh, komentar.

| # | Tugas (dibacakan) | Fitur yang diuji | Sukses jika |
|---|-------------------|------------------|-------------|
| T1 | "Lihat layar ini 5 detik. Siapa orangnya dan kuliah apa?" | Header (Stack, nama, NIM, jurusan) | Menyebut nama & jurusan benar |
| T2 | "Kamu mau mengirim WA ke dia. Ambil nomornya." | InfoCard + salin | Menyalin nomor (SnackBar muncul) |
| T3 | "Apa skill web terbaiknya?" | Filter chip + Grid skill | Memilih chip *Web* → menyebut HTML & CSS |
| T4 | "Anggap dia sedang cuti semester. Ubah statusnya." | Badge status / bottom sheet (Cubit) | Status berubah jadi *Cuti* |
| T5 | "Tambahkan hobi *Bersepeda*." | Tombol + & dialog | Hobi muncul di daftar |
| T6 | "Hapus hobi *Futsal*." | Tekan lama HobbyItem | Hobi hilang |
| T7 | "Layarnya terlalu terang. Bisa diubah?" | Toggle tema (setState) | Mode gelap aktif |

**Reaksi (3 menit)**
- "Tiga kata untuk menggambarkan tampilannya?"
- "Bagian mana yang paling membingungkan?"
- "Ada info yang kamu harapkan ada tapi tidak ada?"

**Penutup (2 menit)**
- Isi kuesioner, ucapkan terima kasih.

## 6. Kuesioner Pasca-Tes (skala 1 = sangat tidak setuju, 5 = sangat setuju)

1. Informasi utama mudah ditemukan.
2. Tampilannya menarik.
3. Saya tahu bagian mana yang bisa diketuk/diubah.
4. Warna dan huruf terasa konsisten.
5. Saya nyaman menggunakannya di HP.

SEQ per tugas yang gagal/lama: "Seberapa mudah tugas ini?" (1–7).

## 7. Lembar Catatan per Peserta

```
Peserta: P_  | Jurusan: ____ | Perangkat: ____ | Mode gelap sehari-hari? Y/T
T1 ☐ ok ☐ gagal  waktu: __s  catatan:
T2 ☐ ok ☐ gagal  waktu: __s  catatan:
T3 ☐ ok ☐ gagal  waktu: __s  catatan:
T4 ☐ ok ☐ gagal  waktu: __s  catatan:
T5 ☐ ok ☐ gagal  waktu: __s  catatan:
T6 ☐ ok ☐ gagal  waktu: __s  catatan:
T7 ☐ ok ☐ gagal  waktu: __s  catatan:
Kutipan menarik:
```

## 8. Analisis

1. **Affinity mapping:** tulis setiap observasi di satu sticky note (atau baris spreadsheet), lalu kelompokkan ke tema: *Navigasi*, *Keterbacaan*, *Discoverability fitur*, *Visual*.
2. **Tingkat keparahan:** Tinggi (tugas gagal), Sedang (berhasil tapi bingung/lama > 30 detik), Rendah (kosmetik).
3. **Matriks impact/effort:** kerjakan yang dampaknya tinggi dan usahanya rendah sebelum pengumpulan.

## 9. Hipotesis Risiko (cek apakah terbukti)

| Fitur | Risiko | Perbaikan yang sudah disiapkan bila terbukti |
|-------|--------|----------------------------------------------|
| Hapus hobi (tekan lama) | Tidak ditemukan; tooltip hanya muncul saat hover/tekan lama | Tambah teks petunjuk kecil di bawah daftar hobi, atau tombol ✕ kecil |
| Ganti status | Badge tidak terlihat bisa diketuk | Tambah ikon ▾ kecil di badge |
| Salin kontak | Peserta berharap langsung membuka WA/email | Pertimbangkan `url_launcher` (tel:, mailto:) |
| Filter skill | Chip terlewat karena di atas grid | Cukup jelas; cek saja |
| Mode gelap | Ikon bulan dikira menu lain | Tooltip sudah ada; cek saja |

## 10. Output untuk Laporan UTS

- Tabel tingkat keberhasilan T1–T7 (n = 5)
- Rata-rata skor kuesioner per butir
- 3–5 temuan utama + kutipan peserta
- Daftar perbaikan yang dilakukan (before/after screenshot)
