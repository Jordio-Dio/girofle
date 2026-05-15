
import 'package:shared_preferences/shared_preferences.dart';
import '../donnees/models/utilisateur.dart';

class SessionService {
  static const _cleIdUtilisateur = 'idUtilisateur';
  static const _cleNomUtilisateur = 'nomUtilisateur';
  static const _cleTelephoneUtilisateur = 'telephoneUtilisateur';

  static Future<void> sauvegarderSession(Utilisateur utilisateur) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_cleIdUtilisateur, utilisateur.id!);
    await prefs.setString(_cleNomUtilisateur, utilisateur.nom);
    await prefs.setString(_cleTelephoneUtilisateur, utilisateur.telephone);

  }

  static Future<void> effacerSession() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
  }

  static Future<bool> estConnecte() async {
    final id = await obtenirIdUtilisateur();
    return id != null;
  }

  /// Récupère l'identifiant de l'utilisateur connecté
  static Future<int?> obtenirIdUtilisateur() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt('idUtilisateur');
  }

  static Future<String?> obtenirNomUtilisateur() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_cleNomUtilisateur);
  }

  static Future<Utilisateur?> utilisateurConnecte() async {
    final prefs = await SharedPreferences.getInstance();
    if (!prefs.containsKey(_cleIdUtilisateur))
      return null;
    return Utilisateur(
        id: prefs.getInt(_cleIdUtilisateur),
        nom: prefs.getString(_cleNomUtilisateur) ?? '',
        telephone: prefs.getString(_cleTelephoneUtilisateur) ?? '',
        motDePasse: '',
    );
  }

  static Future<void> deconnecter() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_cleIdUtilisateur);
    await prefs.remove(_cleNomUtilisateur);
    await prefs.remove(_cleTelephoneUtilisateur);
  }



}