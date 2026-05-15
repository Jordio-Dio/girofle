class Achat {
  int? id;
  int idUtilisateur;
  int idCollecteur;
  int idProduit;
  double quantite;
  double prixUnitaire;
  double montantAvance;
  double montantTotal;
  String date;
  String statut;

  Achat({
    this.id,
    required this.idUtilisateur,
    required this.idCollecteur,
    required this.idProduit,
    required this.quantite,
    required this.prixUnitaire,
    required this.montantAvance,
    required this.montantTotal,
    required this.date,
    this.statut = "ouvert",
  });

  Map<String, dynamic> enMap() {
    return {
      "id": id,
      "idUtilisateur": idUtilisateur,
      "idCollecteur": idCollecteur,
      "idProduit": idProduit,
      "quantite": quantite,
      "prixUnitaire": prixUnitaire,
      "montantAvance": montantAvance,
      "montantTotal": montantTotal,
      "date": date,
      "statut": statut,
    };
  }

  factory Achat.depuisMap(Map<String, dynamic> m) => Achat(
    id: m["id"],
    idUtilisateur: m["idUtilisateur"],
    idCollecteur: m["idCollecteur"],
    idProduit: m["idProduit"],
    quantite: m["quantite"],
    prixUnitaire: m["prixUnitaire"],
    montantAvance: m["montantAvance"],
    montantTotal: m["montantTotal"],
    date: m["date"],
    statut: m["statut"],
  );
}
