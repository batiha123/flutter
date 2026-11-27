import 'dart:typed_data';

class Club {
  final int? id;
  final String libelle;

  final Uint8List? badge;

  const Club({this.id, this.badge, required this.libelle});
}
