import 'package:font_awesome_flutter/font_awesome_flutter.dart';

import '../models/profile.dart';

/// Nama asli; NIM, email, telepon, dan bio adalah data contoh (dummy).
/// Ganti dengan data asli sebelum dipakai. Level skill adalah perkiraan.
/// Foto: gambar Sagittarius A* (3:4). Untuk memakai logo UTB,
/// ganti `foto` ke 'assets/images/logo_utb.png' dan tambahkan `fotoLogo: true`.
const Profile profilAwal = Profile(
  nama: 'Hilvan Yadhisnata',
  nim: '24552010001',
  jurusan: 'Teknik Informatika',
  email: 'hilvan.yadhisnata@example.com',
  telepon: '081234567890',
  foto: 'assets/images/profile.jpg',
  bio:
      'Mahasiswa Teknik Informatika Universitas Teknologi Bandung yang fokus '
      'pada pengembangan aplikasi mobile. Aktif di organisasi kampus dan '
      'tergabung dalam tim kecil '
      'yang membangun aplikasi Android dengan Kotlin.',
  status: StatusMahasiswa.aktif,
  skill: [
    Skill(
      nama: 'Kotlin (Android)',
      kategori: 'Mobile',
      level: 80,
      ikon: FontAwesomeIcons.android,
    ),
    Skill(
      nama: 'Dart (Flutter)',
      kategori: 'Mobile',
      level: 75,
      ikon: FontAwesomeIcons.flutter,
    ),
    Skill(
      nama: 'Java',
      kategori: 'Mobile',
      level: 70,
      ikon: FontAwesomeIcons.java,
    ),
    Skill(
      nama: 'HTML & CSS',
      kategori: 'Web',
      level: 75,
      ikon: FontAwesomeIcons.html5,
    ),
    Skill(
      nama: 'JavaScript',
      kategori: 'Web',
      level: 65,
      ikon: FontAwesomeIcons.js,
    ),
    Skill(
      nama: 'SQLite',
      kategori: 'Data',
      level: 70,
      ikon: FontAwesomeIcons.database,
    ),
    Skill(
      nama: 'Firebase Authentication',
      kategori: 'Data',
      level: 65,
      ikon: FontAwesomeIcons.fire,
    ),
    Skill(
      nama: 'Cisco Packet Tracer',
      kategori: 'Jaringan',
      level: 75,
      ikon: FontAwesomeIcons.networkWired,
    ),
    Skill(
      nama: 'MikroTik (Winbox)',
      kategori: 'Jaringan',
      level: 70,
      ikon: FontAwesomeIcons.ethernet,
    ),
    Skill(
      nama: 'IT Support (PC & Printer)',
      kategori: 'IT Support',
      level: 85,
      ikon: FontAwesomeIcons.screwdriverWrench,
    ),
    Skill(
      nama: 'Illustrator & Photoshop',
      kategori: 'Desain',
      level: 80,
      ikon: FontAwesomeIcons.penNib,
    ),
    Skill(
      nama: 'Premiere Pro & After Effects',
      kategori: 'Desain',
      level: 75,
      ikon: FontAwesomeIcons.film,
    ),
  ],
  hobi: [
    Hobi(nama: 'Ngoding', ikon: FontAwesomeIcons.terminal),
    Hobi(nama: 'Main Game', ikon: FontAwesomeIcons.gamepad),
    Hobi(nama: 'Futsal', ikon: FontAwesomeIcons.futbol),
  ],
);
