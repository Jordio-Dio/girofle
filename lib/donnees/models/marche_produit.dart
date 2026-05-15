class MarcheProduit {
  int? id;
  int? idMarche;
  int? idProduit;
  double? prixUnitaire;
  double? quantite;

  MarcheProduit({
    this.id,
    this.idMarche,
    required this.idProduit,
    required this.prixUnitaire,
    this.quantite,
  });

  Map<String, dynamic> enMap() => {
    'id': id,
    'idMarche': idMarche,
    'idProduit': idProduit,
    'quantite': quantite,
    'prixUnitaire': prixUnitaire,
  };

  factory MarcheProduit.depuisMap(Map<String, dynamic> m) => MarcheProduit(
    id: m['id'] as int?,
    idMarche: m['idMarche'] as int?,
    idProduit: m['idProduit'] as int?,
    prixUnitaire: (m['prixUnitaire'] as num?)?.toDouble(),
    quantite: (m['quantite'] as num?)?.toDouble(),
  );
}
