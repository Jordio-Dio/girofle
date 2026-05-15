import 'dart:io';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:path/path.dart' as path;
import 'package:sqflite/sqflite.dart';

class DatabaseExporter {
  // Méthode pour lister toutes les bases de données
  static Future<List<String>> listAllDatabases() async {
    final databasesPath = await getDatabasesPath();
    final dbDir = Directory(databasesPath);

    if (await dbDir.exists()) {
      final entities = dbDir.listSync();
      return entities.where((entity) {
        if (entity is File) {
          final ext = path.extension(entity.path).toLowerCase();
          return ext == '.db' || ext == '.sqlite';
        }
        return false;
      }).map((entity) => path.basename(entity.path)).toList();
    }

    return [];
  }

  // Méthode pour exporter toutes les bases de données
  static Future<void> exportAllDatabases() async {
    try {
      print("🔍 Recherche des bases de données...");

      // 1. Vérifier les permissions
      var status = await Permission.storage.status;
      if (!status.isGranted) {
        status = await Permission.storage.request();
        if (!status.isGranted) {
          throw Exception("Permission de stockage refusée");
        }
      }

      // 2. Obtenir le dossier des databases
      final databasesPath = await getDatabasesPath();
      final dbDir = Directory(databasesPath);

      // 3. Lister tous les fichiers .db et .sqlite
      if (await dbDir.exists()) {
        final entities = dbDir.listSync();
        final dbFiles = entities.where((entity) {
          if (entity is File) {
            final ext = path.extension(entity.path).toLowerCase();
            return ext == '.db' || ext == '.sqlite';
          }
          return false;
        }).cast<File>().toList();

        print("📊 ${dbFiles.length} base(s) de données trouvée(s)");

        if (dbFiles.isEmpty) {
          throw Exception("Aucune base de données trouvée dans: $databasesPath");
        }

        // 4. Exporter chaque base de données
        for (final dbFile in dbFiles) {
          await _exportSingleDatabase(dbFile);
        }
      } else {
        throw Exception("Dossier des bases de données non trouvé: $databasesPath");
      }
    } catch (e) {
      print("❌ Erreur lors de l'export: $e");
      rethrow;
    }
  }

  static Future<void> _exportSingleDatabase(File dbFile) async {
    final externalDir = await getExternalStorageDirectory();
    if (externalDir == null) {
      throw Exception("Impossible d'accéder au stockage externe");
    }

    // Créer le dossier de backup
    final backupDir = Directory(path.join(externalDir.path, 'AppBackup'));
    if (!await backupDir.exists()) {
      await backupDir.create(recursive: true);
    }

    // Nom du fichier avec timestamp
    final timestamp = DateTime.now().millisecondsSinceEpoch;
    final fileName = path.basename(dbFile.path);
    final backupPath = path.join(backupDir.path, '${fileName}_backup_$timestamp.db');

    // Copier la base de données
    await dbFile.copy(backupPath);

    print("✅ $fileName → $backupPath");
  }

  // Méthode simple pour exporter une DB spécifique
  static Future<void> exportDatabase(String dbName) async {
    try {
      final databasesPath = await getDatabasesPath();
      final dbPath = path.join(databasesPath, dbName);
      final dbFile = File(dbPath);

      if (!await dbFile.exists()) {
        throw Exception("Base de données '$dbName' non trouvée");
      }

      await _exportSingleDatabase(dbFile);
    } catch (e) {
      print("❌ Erreur export $dbName: $e");
      rethrow;
    }
  }
}