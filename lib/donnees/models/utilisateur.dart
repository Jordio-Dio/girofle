
class Utilisateur {
  final int? id;
  final String nom;
  final String? prenom;
  final String telephone;
  final String motDePasse;

  Utilisateur({
    this.id,
    required this.nom,
    this.prenom,
    required this.telephone,
    required this.motDePasse,
  });

  Map<String, dynamic> enMap() {
    return {
      'id': id,
      'nom': nom,
      'prenom': prenom,
      'telephone': telephone,
      'motDepasse': motDePasse
    };
  }

  factory Utilisateur.depuisMap(Map<String, dynamic> map) {
    return Utilisateur(
        id: map['id'],
        nom: map['nom'],
        prenom: map['prenom'],
        telephone: map['telephone'],
        motDePasse: map['motDePasse']
    );
  }
}

