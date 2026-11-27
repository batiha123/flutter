import 'dart:typed_data';
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

import '../models/club.dart';
import '../models/joueur.dart';

class DatabaseHelper {
  DatabaseHelper._();

  static final DatabaseHelper instance = DatabaseHelper._();
  Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;
    final folder = await getDatabasesPath();
    final path = join(folder, 'championship.db');
    _database = await openDatabase(
      path,
      version: 3,
      onUpgrade: (db, oldVersion, newVersion) async {
        if (oldVersion < 2) await db.execute('ALTER TABLE clubs ADD COLUMN badge BLOB');
      },
      onConfigure: (db) async {
        await db.execute('PRAGMA foreign_keys = ON');
      },
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE clubs (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            libelle TEXT NOT NULL UNIQUE,
            badge BLOB
          )
        ''');
        await db.execute('''
          CREATE TABLE joueurs (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            nom TEXT NOT NULL,
            prenom TEXT NOT NULL,
            dateNaiss TEXT NOT NULL,
            telephone TEXT NOT NULL,
            photo TEXT,
            clubId INTEGER NOT NULL,
            FOREIGN KEY (clubId) REFERENCES clubs (id) ON DELETE CASCADE
          )
        ''');
      },
    );
    return _database!;
  }

  // Clubs: create, read, update, delete.
  Future<int> insertClub(Club club) async {
    final db = await database;
    return db.insert('clubs', {'libelle': club.libelle, 'badge': club.badge});
  }

  Future<List<Club>> getClubs() async {
    final db = await database;
    final rows = await db.query('clubs', orderBy: 'libelle COLLATE NOCASE');
    return rows.map((row) => Club(
      id: row['id'] as int,
      libelle: row['libelle'] as String,
      badge: row['badge'] as Uint8List?,
    )).toList();
  }

  Future<int> updateClub(int id, Club club) async {
    final db = await database;
    return db.update(
      'clubs',
      {'libelle': club.libelle, 'badge': club.badge},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<int> deleteClub(int id) async {
    final db = await database;
    return db.delete('clubs', where: 'id = ?', whereArgs: [id]);
  }

  // Players: create, read all/by club, update, delete.
  Future<int> insertJoueur(Joueur joueur) async {
    final db = await database;
    return db.insert('joueurs', _joueurValues(joueur));
  }

  Future<List<Joueur>> getJoueurs({int? clubId}) async {
    final db = await database;
    final rows = await db.query(
      'joueurs',
      where: clubId == null ? null : 'clubId = ?',
      whereArgs: clubId == null ? null : [clubId],
      orderBy: 'nom COLLATE NOCASE, prenom COLLATE NOCASE',
    );
    return rows.map(_joueurFromRow).toList();
  }

  Future<int> updateJoueur(Joueur joueur) async {
    if (joueur.id == null) {
      throw ArgumentError('Cannot update a player without an id.');
    }
    final db = await database;
    return db.update(
      'joueurs',
      _joueurValues(joueur),
      where: 'id = ?',
      whereArgs: [joueur.id],
    );
  }

  Future<int> deleteJoueur(int id) async {
    final db = await database;
    return db.delete('joueurs', where: 'id = ?', whereArgs: [id]);
  }

  Map<String, Object?> _joueurValues(Joueur joueur) => {
        'nom': joueur.nom,
        'prenom': joueur.prenom,
        'dateNaiss': joueur.dateNaiss,
        'telephone': joueur.telephone,
        'photo': joueur.photo,
        'clubId': joueur.clubId,
      };

  Joueur _joueurFromRow(Map<String, Object?> row) => Joueur(
        id: row['id'] as int,
        nom: row['nom'] as String,
        prenom: row['prenom'] as String,
        dateNaiss: row['dateNaiss'] as String,
        telephone: row['telephone'] as String,
        photo: row['photo'] as String?,
        clubId: row['clubId'] as int,
      );
}
