import 'package:font_awesome_flutter/font_awesome_flutter.dart';

/// Satu hobi mahasiswa.
class Hobi {
  const Hobi({required this.nama, this.ikon = FontAwesomeIcons.solidHeart});

  final String nama;
  final FaIconData ikon;
}
