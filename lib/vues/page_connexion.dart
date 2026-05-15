import 'package:diolin/services/base_de_donnees.dart';
import 'package:diolin/vues/page_exportation_bd.dart';
import 'package:flutter/material.dart';
import '../../controleurs/utilisateur_controleur.dart';
import '../../services/session_service.dart';
import 'page_dashboard.dart';
import 'page_inscription.dart';

class PageConnexion extends StatefulWidget {
  const PageConnexion({super.key});

  @override
  State<PageConnexion> createState() => _PageConnexionState();
}

class _PageConnexionState extends State<PageConnexion>
    with SingleTickerProviderStateMixin {
  final _controleur = UtilisateurControleur();
  final _telephoneCtrl = TextEditingController();
  final _motDePasseCtrl = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  bool _chargement = false;
  String _message = "";

  late AnimationController _animationController;
  late Animation<double> _animationOpacity;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );
    _animationOpacity =
        Tween<double>(begin: 0, end: 1).animate(_animationController);
  }

  void _seConnecter() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _chargement = true;
      _message = "";
    });

    _animationController.forward(from: 0);

    try {
      final db = await BaseDeDonnees.instance.base;

      print(" Base de donnee prete pour la connexion");

      final utilisateur = await _controleur.connecter(
        _telephoneCtrl.text.trim(),
        _motDePasseCtrl.text.trim(),
      );

      await Future.delayed(const Duration(milliseconds: 900));

      if (utilisateur != null) {
        await SessionService.sauvegarderSession(utilisateur);
        setState(() => _message = "Connexion réussie 🎉");
        await Future.delayed(const Duration(milliseconds: 800));

        if (mounted) {
          print("✅ Connexion réussie pour ID utilisateur : ${utilisateur.id}");
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (_) =>  PageDashboard(idUtilisateur: utilisateur.id!)),
          );
        }
      } else {
        // Erreur peut etre d'identifiants
        setState(() {
          _message = "Téléphone ou mot de passe incorrect.";
        });
      }

    } catch(e) {
      print("Erreur lors de la connexion: $e");
      setState(() {
        _message = "Erreur Interne : ${e.toString()}";
      });
    } finally {
      setState(() {
        _chargement = false;
      });
    }




  }

  @override
  Widget build(BuildContext context) {
    final bleuPrincipal = const Color(0xFF1565C0); // Bleu professionnel
    final bleuClair = const Color(0xFF42A5F5);

    return Scaffold(
      body: SizedBox.expand(
        child: Stack(
          children: [
            // --- Dégradé bleu vers blanc ---
            Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [Color(0xFF1565C0), Colors.white],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
            ),

            // --- Contenu principal ---
            SingleChildScrollView(
              child: Column(
                children: [
                  const SizedBox(height: 100),
                  const Icon(Icons.business_center,
                      color: Colors.white, size: 90),
                  const SizedBox(height: 15),
                  const Text(
                    "StockGirofle",
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                      letterSpacing: 1.1,
                    ),
                  ),
                  const SizedBox(height: 80),

                  // --- Conteneur blanc arrondi ---
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(
                        horizontal: 30, vertical: 40),
                    decoration: const BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.only(
                        topRight: Radius.circular(80),
                        bottomLeft: Radius.circular(80),
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black26,
                          blurRadius: 15,
                          offset: Offset(0, 5),
                        ),
                      ],
                    ),
                    child: Form(
                      key: _formKey,
                      child: Column(
                        children: [
                          TextFormField(
                            controller: _telephoneCtrl,
                            keyboardType: TextInputType.phone,
                            decoration: InputDecoration(
                              labelText: "Téléphone",
                              prefixIcon:
                              Icon(Icons.phone, color: bleuPrincipal),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            validator: (v) => v == null || v.isEmpty
                                ? "Veuillez entrer votre numéro"
                                : null,
                          ),
                          const SizedBox(height: 20),
                          TextFormField(
                            controller: _motDePasseCtrl,
                            obscureText: true,
                            decoration: InputDecoration(
                              labelText: "Mot de passe",
                              prefixIcon:
                              Icon(Icons.lock, color: bleuPrincipal),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            validator: (v) => v == null || v.isEmpty
                                ? "Veuillez entrer votre mot de passe"
                                : null,
                          ),
                          const SizedBox(height: 35),

                          // --- Bouton ou Loader ---
                          _chargement
                              ? FadeTransition(
                            opacity: _animationOpacity,
                            child: Column(
                              children: [
                                CircularProgressIndicator(
                                    color: bleuPrincipal),
                                const SizedBox(height: 12),
                                Text(
                                  "Connexion en cours...",
                                  style: TextStyle(
                                      color: bleuPrincipal,
                                      fontWeight: FontWeight.w500),
                                ),
                              ],
                            ),
                          )
                              : ElevatedButton(
                            onPressed: _seConnecter,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: bleuPrincipal,
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 60, vertical: 14),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                              shadowColor: bleuClair,
                              elevation: 8,
                            ),
                            child: const Text(
                              "Se connecter",
                              style: TextStyle(
                                fontSize: 17,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                          ),

                          const SizedBox(height: 25),
                          TextButton(
                            onPressed: () {
                              Navigator.pushReplacement(
                                context,
                                MaterialPageRoute(
                                    builder: (_) =>  PageInscription()),
                              );
                            },
                            child: Text(
                              "Pas encore de compte ? Créer un compte",
                              style: TextStyle(
                                color: bleuPrincipal,
                                fontWeight: FontWeight.w500,
                                decoration: TextDecoration.underline,
                              ),
                            ),
                          ),

                          /*
                          /// Exportation de la base de donnees
                          const SizedBox(height: 25),
                          TextButton(
                            onPressed: () {
                              Navigator.pushReplacement(
                                context,
                                MaterialPageRoute(
                                    builder: (_) =>  const ExportPage()),
                              );
                            },
                            child: Text(
                              "Exporter base de donnees",
                              style: TextStyle(
                                color: bleuPrincipal,
                                fontWeight: FontWeight.w500,
                                decoration: TextDecoration.underline,
                              ),
                            ),
                          ),*/

                          const SizedBox(height: 10),
                          if (_message.isNotEmpty)
                            Text(
                              _message,
                              style: TextStyle(
                                color: _message.contains("réussie")
                                    ? bleuPrincipal
                                    : Colors.red[700],
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    _telephoneCtrl.dispose();
    _motDePasseCtrl.dispose();
    _animationController.dispose();
    super.dispose();
  }
}