
class UtilisateurCollecteur {
  int? id;
  String dateAssociation;
  int idUtilisateur;
  int idCollecteur;

  UtilisateurCollecteur({
    this.id,
    required this.dateAssociation,
    required this.idUtilisateur,
    required this.idCollecteur,
  });

  Map<String, dynamic> enMap() {
    return {
      'id': id,
      'dateAssociation': dateAssociation,
      'idUtilisateur': idUtilisateur,
      'idCollecteur': idCollecteur,
    };
  }

  static UtilisateurCollecteur depuisMap(Map<String, dynamic> map) {
    return UtilisateurCollecteur(
      id: map['id'],
      dateAssociation: map['dateAssociation'],
      idUtilisateur: map['idUtilisateur'],
      idCollecteur: map['idCollecteur']
    );
  }
  
}
