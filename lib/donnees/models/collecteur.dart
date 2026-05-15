class Collecteur {
  int? id;
  String nom;
  String cin;
  String adresse;
  double solde;

  Collecteur({
    this.id,
    required this.nom,
    required this.cin,
    required this.adresse,
    this.solde = 0,
  });

  Map<String, dynamic> enMap() {
    return {
      'id': id,
      'nom': nom,
      'cin': cin,
      'adresse': adresse,
      'solde': solde,
    };
  }

  static Collecteur depuisMap(Map<String, dynamic> map) {
    return Collecteur(
      id: map['id'],
      nom: map['nom'],
      cin: map['cin'],
      adresse: map['adresse'],
      solde: (map['solde'] as num?)?.toDouble() ?? 0.0,
    );
  }

}
