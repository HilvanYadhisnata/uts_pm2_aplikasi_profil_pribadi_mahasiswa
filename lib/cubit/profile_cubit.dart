import 'package:flutter_bloc/flutter_bloc.dart';

import '../models/profile.dart';

/// Cubit sederhana yang memegang data [Profile] sebagai state.
/// Setiap perubahan menghasilkan objek Profile baru (immutable).
class ProfileCubit extends Cubit<Profile> {
  ProfileCubit(super.initialState);

  void ubahStatus(StatusMahasiswa status) =>
      emit(state.copyWith(status: status));

  /// Mengembalikan true jika hobi berhasil ditambahkan.
  bool tambahHobi(String nama) {
    final sebelum = state.hobi.length;
    emit(state.tambahHobi(Hobi(nama: nama)));
    return state.hobi.length > sebelum;
  }

  /// Menghapus hobi berdasarkan **nama** dari state terbaru (bukan indeks dari
  /// build lama), sehingga pemicu ganda tidak menghapus hobi yang salah.
  ///
  /// Mengembalikan hobi yang dihapus beserta posisinya (untuk "Urungkan"),
  /// atau null jika hobi itu sudah tidak ada.
  ({Hobi hobi, int index})? hapusHobi(String nama) {
    final index = state.hobi.indexWhere((h) => h.nama == nama);
    if (index < 0) return null;
    final hobi = state.hobi[index];
    emit(state.hapusHobi(index));
    return (hobi: hobi, index: index);
  }

  /// Mengembalikan hobi yang baru dihapus ke posisi semula (aksi "Urungkan").
  /// Diabaikan jika hobi dengan nama sama sudah ada lagi.
  void pulihkanHobi(int index, Hobi hobi) {
    if (state.hobi.any((h) => h.nama == hobi.nama)) return;
    final daftar = [...state.hobi]
      ..insert(index.clamp(0, state.hobi.length), hobi);
    emit(state.copyWith(hobi: daftar));
  }
}
