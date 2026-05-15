class Abonnement {
  int? id;
  int idUtilisateur;
  int idOperateur;
  int idProduit;
  String dateSouscription;

  Abonnement({
    this.id,
    required this.idUtilisateur,
    required this.idOperateur,
    required this.idProduit,
    required this.dateSouscription,
  });

  Map<String, dynamic> enMap() => {
    'id': id,
    'idUtilisateur': idUtilisateur,
    'idOperateur': idOperateur,
    'idProduit': idProduit,
    'dateSouscription': dateSouscription,
  };

  factory Abonnement.depuisMap(Map<String, dynamic> m) => Abonnement(
    id: m['id'],
    idUtilisateur: m['idUtilisateur'],
    idOperateur: m['idOperateur'],
    idProduit: m['idProduit'],
    dateSouscription: m['dateSouscription'],
  );
}