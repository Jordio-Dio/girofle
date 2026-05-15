class Operateur {
  int? id;
  String nom;
  String? telephone;
  Operateur({this.id, required this.nom, this.telephone});

  Map<String, dynamic> enMap() => {
    'id': id,
    'nom': nom,
    'telephone': telephone,
  };

  static Operateur depuisMap(Map<String, dynamic> m) =>
      Operateur(id: m['id'], nom: m['nom'], telephone: m['telephone']);
}
