class Marche {
  int? id;
  int idUtilisateur;
  int? idOperateur;
  String? dateDebut;
  String? dateEcheance;
  String typeContrat; // "comptant" | "contrat"
  double montantAvance;

  Marche({
    this.id,
    required this.idUtilisateur,
    this.idOperateur,
    this.dateDebut,
    this.dateEcheance,
    this.typeContrat = "comptant",
    this.montantAvance = 0.0
  });

  Map<String, dynamic> enMap() => {
    'id': id,
    'idUtilisateur': idUtilisateur,
    'idOperateur': idOperateur,
    'dateDebut': dateDebut,
    'dateEcheance': dateEcheance,
    'typeContrat': typeContrat,
    'montantAvance': montantAvance,

  };

  factory Marche.depuisMap(Map<String, dynamic> m) => Marche(
    id: m['id'],
    idUtilisateur: m['idUtilisateur'],
    idOperateur: m['idOperateur'],
    dateDebut: m['dateDebut'],
    dateEcheance: m['dateEcheance'],
    typeContrat: m['typeContrat'] ?? 'comptant',
    montantAvance: (m['montantAvance'] as num?)?.toDouble() ?? 0.0,
  );
}
