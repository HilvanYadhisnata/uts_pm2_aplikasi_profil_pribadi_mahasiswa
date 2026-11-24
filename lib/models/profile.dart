import 'hobi.dart';
import 'skill.dart';
import 'status_mahasiswa.dart';

export 'hobi.dart';
export 'skill.dart';
export 'status_mahasiswa.dart';

/// Data diri mahasiswa. Immutable: perubahan dilakukan lewat [copyWith]
/// sehingga aman dipakai sebagai state Cubit.
class Profile {
  const Profile({
    required this.nama,
    required this.nim,
    required this.jurusan,
    required this.email,
    required this.telepon,
    required this.hobi,
    required this.skill,
    required this.status,
    this.foto,
    this.fotoLogo = false,
    this.bio = '',
  });

  final String nama;
  final String nim;
  final String jurusan;
  final String email;
  final String telepon;
  final List<Hobi> hobi;
  final List<Skill> skill;
  final StatusMahasiswa status;

  /// Path aset foto, mis. `assets/images/profile.jpg`. Null → tampilkan inisial.
  final String? foto;

  /// True jika [foto] berupa logo: ditampilkan utuh di atas latar putih.
  final bool fotoLogo;
  final String bio;

  /// Nama kategori khusus yang berarti "tanpa filter".
  static const String kategoriSemua = 'Semua';

  // ---------- Fungsi untuk menampilkan data ----------

  /// Inisial nama (maks. 2 huruf), dipakai saat foto tidak tersedia.
  String get inisial {
    final kata = nama.trim().split(RegExp(r'\s+')).where((k) => k.isNotEmpty);
    return kata.take(2).map((k) => k[0].toUpperCase()).join();
  }

  /// Nomor telepon dikelompokkan 4-4-sisa: 0812 3456 7890.
  String get teleponFormat {
    final digit = telepon.replaceAll(RegExp(r'\D'), '');
    if (digit.length <= 8) return digit;
    return '${digit.substring(0, 4)} ${digit.substring(4, 8)} ${digit.substring(8)}';
  }

  /// Nomor untuk tautan wa.me: 0812… → 62812… (tanpa tanda +).
  String get teleponWa {
    final digit = telepon.replaceAll(RegExp(r'\D'), '');
    return digit.startsWith('0') ? '62${digit.substring(1)}' : digit;
  }

  /// Rata-rata level seluruh skill (0 jika belum ada skill).
  double get rataRataSkill {
    if (skill.isEmpty) return 0;
    final total = skill.fold<int>(0, (sum, s) => sum + s.level);
    return total / skill.length;
  }

  /// Skill dengan level tertinggi, atau null jika kosong.
  Skill? get skillTerbaik {
    if (skill.isEmpty) return null;
    return skill.reduce((a, b) => a.level >= b.level ? a : b);
  }

  /// Daftar kategori unik dari skill, diawali [kategoriSemua].
  List<String> get kategoriSkill => [
    kategoriSemua,
    ...{for (final s in skill) s.kategori},
  ];

  /// Skill pada kategori tertentu, diurutkan dari level tertinggi.
  List<Skill> skillBerdasarkanKategori(String kategori) {
    final hasil = kategori == kategoriSemua
        ? List<Skill>.of(skill)
        : skill.where((s) => s.kategori == kategori).toList();
    hasil.sort((a, b) => b.level.compareTo(a.level));
    return hasil;
  }

  // ---------- Fungsi untuk memanipulasi data ----------

  Profile copyWith({
    StatusMahasiswa? status,
    List<Hobi>? hobi,
    List<Skill>? skill,
  }) {
    return Profile(
      nama: nama,
      nim: nim,
      jurusan: jurusan,
      email: email,
      telepon: telepon,
      foto: foto,
      fotoLogo: fotoLogo,
      bio: bio,
      hobi: hobi ?? this.hobi,
      skill: skill ?? this.skill,
      status: status ?? this.status,
    );
  }

  /// Mengembalikan profil baru dengan hobi tambahan (abaikan jika duplikat/kosong).
  Profile tambahHobi(Hobi baru) {
    final nama = baru.nama.trim();
    final sudahAda = hobi.any(
      (h) => h.nama.toLowerCase() == nama.toLowerCase(),
    );
    if (nama.isEmpty || sudahAda) return this;
    return copyWith(
      hobi: [
        ...hobi,
        Hobi(nama: nama, ikon: baru.ikon),
      ],
    );
  }

  /// Mengembalikan profil baru tanpa hobi pada [index].
  Profile hapusHobi(int index) {
    if (index < 0 || index >= hobi.length) return this;
    return copyWith(hobi: [...hobi]..removeAt(index));
  }
}
