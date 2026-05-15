import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:path_provider/path_provider.dart'; // ← IMPORT MANQUANT
import '../services/database_exporter.dart'; // Assurez-vous que ce fichier existe

class ExportPage extends StatefulWidget {
  const ExportPage({Key? key}) : super(key: key);

  @override
  State<ExportPage> createState() => _ExportPageState();
}

class _ExportPageState extends State<ExportPage> {
  bool _isExporting = false;
  String _lastExportPath = '';
  List<String> _availableDatabases = [];

  @override
  void initState() {
    super.initState();
    _loadLastExport();
    _discoverDatabases();
  }

  void _loadLastExport() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _lastExportPath = prefs.getString('last_export_path') ?? '';
    });
  }

  void _saveLastExport(String path) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('last_export_path', path);
  }

  void _discoverDatabases() async {
    try {
      final databases = await DatabaseExporter.listAllDatabases();
      setState(() {
        _availableDatabases = databases;
      });
    } catch (e) {
      print("Erreur lors de la découverte: $e");
    }
  }

  Future<void> _exportDatabase() async {
    setState(() {
      _isExporting = true;
    });

    try {
      await DatabaseExporter.exportAllDatabases();

      // Obtenir le chemin du backup
      final externalDir = await getExternalStorageDirectory(); // ✅ Maintenant reconnu
      final backupPath = '${externalDir?.path}/AppBackup/';

      _saveLastExport(backupPath);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('✅ ${_availableDatabases.length} base(s) exportée(s)!'),
            action: SnackBarAction(
              label: 'OK',
              onPressed: () {},
            ),
          ),
        );

        // Re-découvrir les DB après export
        _discoverDatabases();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('❌ Erreur: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isExporting = false;
        });
      }
    }
  }

  // Méthode pour obtenir le chemin d'export (utilisée dans l'UI)
  Future<String> _getExportPath() async {
    final externalDir = await getExternalStorageDirectory();
    return '${externalDir?.path}/AppBackup/';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Export des données'),
        backgroundColor: Colors.blue,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Card(
              elevation: 4,
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  children: [
                    const Icon(Icons.backup, size: 64, color: Colors.blue),
                    const SizedBox(height: 16),
                    const Text(
                      'Export des bases de données',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),

                    if (_availableDatabases.isNotEmpty) ...[
                      Text(
                        '${_availableDatabases.length} base(s) trouvée(s)',
                        style: const TextStyle(color: Colors.green),
                      ),
                      const SizedBox(height: 8),
                    ],

                    const Text(
                      'Sauvegarde automatique de toutes les bases SQLite',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Colors.grey),
                    ),
                    const SizedBox(height: 16),

                    ElevatedButton.icon(
                      onPressed: _isExporting ? null : _exportDatabase,
                      icon: _isExporting
                          ? const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                          : const Icon(Icons.backup),
                      label: Text(_isExporting ? 'Export en cours...' : 'Exporter maintenant'),
                    ),
                  ],
                ),
              ),
            ),

            // Liste des bases de données détectées
            if (_availableDatabases.isNotEmpty) ...[
              const SizedBox(height: 20),
              const Text(
                'Bases de données détectées:',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              ..._availableDatabases.map((dbName) =>
                  Container(
                    margin: const EdgeInsets.only(bottom: 4),
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Colors.green[50],
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.storage, size: 16),
                        const SizedBox(width: 8),
                        Text(dbName),
                      ],
                    ),
                  )
              ).toList(),
            ],

            const SizedBox(height: 20),

            FutureBuilder<String>(
              future: _getExportPath(),
              builder: (context, snapshot) {
                return Card(
                  child: Padding(
                    padding: const EdgeInsets.all(12.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          '📍 Où trouver la sauvegarde:',
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 8),
                        const Text('• Allez dans Gestionnaire de fichiers'),
                        const Text('• Cherchez le dossier "AppBackup"'),
                        const SizedBox(height: 8),
                        if (snapshot.hasData)
                          Text(
                            'Chemin: ${snapshot.data}',
                            style: const TextStyle(
                              fontFamily: 'monospace',
                              fontSize: 12,
                              color: Colors.blue,
                            ),
                          ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}