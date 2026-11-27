class Joueur {
  final int? id;
  final String nom;
  final String prenom;
  final String dateNaiss;
  final String telephone;
  final String? photo;
  final int clubId;

  int? get age {
    final birth = DateTime.tryParse(dateNaiss);
    final today = DateTime.now();
    if (birth == null || birth.isAfter(today)) return null;
    final beforeBirthday = today.month < birth.month ||
        (today.month == birth.month && today.day < birth.day);
    return today.year - birth.year - (beforeBirthday ? 1 : 0);
  }

  const Joueur({
    this.id,
    required this.nom,
    required this.prenom,
    required this.dateNaiss,
    required this.telephone,
    this.photo,
    required this.clubId,
  });
}
