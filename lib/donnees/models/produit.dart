class Produit {
  int? id;
  String nom;
  double? prixAchat;
  double? prixVente;

  Produit({this.id, required this.nom, this.prixAchat, this.prixVente});

  Map<String, dynamic> enMap() => {
    'id': id,
    'nom': nom,
    'prixAchat': prixAchat,
    'prixVente': prixVente,
  };

  factory Produit.depuisMap(Map<String, dynamic> m) => Produit(
    id: m['id'],
    nom: m['nom'],
    prixAchat: (m['prixAchat'] as num?)?.toDouble() ?? 0,
    prixVente: (m['prixVente'] as num?)?.toDouble() ?? 0,
  );
}
