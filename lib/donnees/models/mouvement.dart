class Mouvement {
  int? id;
  int? idProduit;
  int? idUtilisateur;
  int? idCollecteur;
  int? idMarche;
  String type; // "achat","avance","vente","avanceCollecteur","remboursement(collecteur rembourse une avance)"
  double montant;
  String date;
  double? soldeApres;

  Mouvement({
    this.id,
    this.idProduit,
    this.idUtilisateur,
    this.idCollecteur,
    this.idMarche,
    required this.type,
    required this.montant,
    required this.date,
    this.soldeApres,
  });

  Map<String, dynamic> enMap() => {
    'id': id,
    'idUtilisateur': idUtilisateur,
    'idCollecteur': idCollecteur,
    'idProduit': idProduit,
    'idMarche': idMarche,
    'type': type,
    'montant': montant,
    'date': date,
    'soldeApres': soldeApres,
  };

  factory Mouvement.depuisMap(Map<String, dynamic> m) => Mouvement(
    id: m['id'] as int?,
    idUtilisateur: m['idUtilisateur'] as int,
    idCollecteur: m['idCollecteur']  as int?,
    idProduit: m['idProduit'] as int?,
    idMarche: m['idMarche'] as int?,
    type: m['type'] as String,
    montant: (m['montant'] as num).toDouble(),
    date: m['date'] as String,
    soldeApres: (m['soldeApres'] as num?)?.toDouble(),
  );

}
