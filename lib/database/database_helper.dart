import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/pet.dart';
import '../models/daily_record.dart';
import '../models/medical_record.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._internal();
  static Database? _database;

  DatabaseHelper._internal();

  Future<Database> get database async {
    _database ??= await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    String path = join(await getDatabasesPath(), 'wankolog.db');
    return await openDatabase(
      path,
      version: 1,
      onCreate: _createDatabase,
    );
  }

  Future<void> _createDatabase(Database db, int version) async {
    // Create pets table
    await db.execute('''
      CREATE TABLE pets (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        breed TEXT NOT NULL,
        birthday TEXT NOT NULL,
        weight REAL NOT NULL,
        gender TEXT NOT NULL,
        photo_path TEXT,
        notes TEXT,
        created_at TEXT NOT NULL,
        updated_at TEXT NOT NULL
      )
    ''');

    // Create daily_records table
    await db.execute('''
      CREATE TABLE daily_records (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        pet_id INTEGER NOT NULL,
        record_date TEXT NOT NULL,
        activity_type TEXT NOT NULL,
        notes TEXT,
        photo_path TEXT,
        additional_data TEXT,
        created_at TEXT NOT NULL,
        updated_at TEXT NOT NULL,
        FOREIGN KEY (pet_id) REFERENCES pets (id) ON DELETE CASCADE
      )
    ''');

    // Create medical_records table
    await db.execute('''
      CREATE TABLE medical_records (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        pet_id INTEGER NOT NULL,
        visit_date TEXT NOT NULL,
        record_type TEXT NOT NULL,
        veterinarian_name TEXT NOT NULL,
        clinic_name TEXT NOT NULL,
        diagnosis TEXT,
        treatment TEXT,
        prescription TEXT,
        cost REAL,
        next_visit_date TEXT,
        notes TEXT,
        created_at TEXT NOT NULL,
        updated_at TEXT NOT NULL,
        FOREIGN KEY (pet_id) REFERENCES pets (id) ON DELETE CASCADE
      )
    ''');

    // Create indexes for better performance
    await db.execute('''
      CREATE INDEX idx_daily_records_pet_id ON daily_records(pet_id)
    ''');
    await db.execute('''
      CREATE INDEX idx_daily_records_date ON daily_records(record_date)
    ''');
    await db.execute('''
      CREATE INDEX idx_medical_records_pet_id ON medical_records(pet_id)
    ''');
    await db.execute('''
      CREATE INDEX idx_medical_records_date ON medical_records(visit_date)
    ''');
  }

  // Pet CRUD operations
  Future<int> insertPet(Pet pet) async {
    final db = await database;
    return await db.insert('pets', pet.toMap());
  }

  Future<List<Pet>> getPets() async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query('pets');
    return List.generate(maps.length, (i) => Pet.fromMap(maps[i]));
  }

  Future<Pet?> getPetById(int id) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'pets',
      where: 'id = ?',
      whereArgs: [id],
    );
    if (maps.isNotEmpty) {
      return Pet.fromMap(maps.first);
    }
    return null;
  }

  Future<int> updatePet(Pet pet) async {
    final db = await database;
    return await db.update(
      'pets',
      pet.copyWith(updatedAt: DateTime.now()).toMap(),
      where: 'id = ?',
      whereArgs: [pet.id],
    );
  }

  Future<int> deletePet(int id) async {
    final db = await database;
    return await db.delete(
      'pets',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // Daily Record CRUD operations
  Future<int> insertDailyRecord(DailyRecord record) async {
    final db = await database;
    final map = record.toMap();
    if (map['additional_data'] != null) {
      map['additional_data'] = map['additional_data'].toString();
    }
    return await db.insert('daily_records', map);
  }

  Future<List<DailyRecord>> getDailyRecords({int? petId, DateTime? date}) async {
    final db = await database;
    String whereClause = '';
    List<dynamic> whereArgs = [];

    if (petId != null) {
      whereClause += 'pet_id = ?';
      whereArgs.add(petId);
    }

    if (date != null) {
      if (whereClause.isNotEmpty) whereClause += ' AND ';
      whereClause += 'DATE(record_date) = DATE(?)';
      whereArgs.add(date.toIso8601String());
    }

    final List<Map<String, dynamic>> maps = await db.query(
      'daily_records',
      where: whereClause.isNotEmpty ? whereClause : null,
      whereArgs: whereArgs.isNotEmpty ? whereArgs : null,
      orderBy: 'record_date DESC',
    );

    return List.generate(maps.length, (i) {
      final map = Map<String, dynamic>.from(maps[i]);
      if (map['additional_data'] != null && map['additional_data'].isNotEmpty) {
        // Parse JSON string back to Map if needed
        try {
          map['additional_data'] = <String, dynamic>{};
        } catch (e) {
          map['additional_data'] = null;
        }
      }
      return DailyRecord.fromMap(map);
    });
  }

  Future<int> updateDailyRecord(DailyRecord record) async {
    final db = await database;
    final map = record.copyWith(updatedAt: DateTime.now()).toMap();
    if (map['additional_data'] != null) {
      map['additional_data'] = map['additional_data'].toString();
    }
    return await db.update(
      'daily_records',
      map,
      where: 'id = ?',
      whereArgs: [record.id],
    );
  }

  Future<int> deleteDailyRecord(int id) async {
    final db = await database;
    return await db.delete(
      'daily_records',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // Medical Record CRUD operations
  Future<int> insertMedicalRecord(MedicalRecord record) async {
    final db = await database;
    return await db.insert('medical_records', record.toMap());
  }

  Future<List<MedicalRecord>> getMedicalRecords({int? petId}) async {
    final db = await database;
    String whereClause = '';
    List<dynamic> whereArgs = [];

    if (petId != null) {
      whereClause = 'pet_id = ?';
      whereArgs.add(petId);
    }

    final List<Map<String, dynamic>> maps = await db.query(
      'medical_records',
      where: whereClause.isNotEmpty ? whereClause : null,
      whereArgs: whereArgs.isNotEmpty ? whereArgs : null,
      orderBy: 'visit_date DESC',
    );

    return List.generate(maps.length, (i) => MedicalRecord.fromMap(maps[i]));
  }

  Future<int> updateMedicalRecord(MedicalRecord record) async {
    final db = await database;
    return await db.update(
      'medical_records',
      record.copyWith(updatedAt: DateTime.now()).toMap(),
      where: 'id = ?',
      whereArgs: [record.id],
    );
  }

  Future<int> deleteMedicalRecord(int id) async {
    final db = await database;
    return await db.delete(
      'medical_records',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // Utility methods
  Future<void> close() async {
    final db = await database;
    await db.close();
  }

  Future<void> deleteDatabase() async {
    String path = join(await getDatabasesPath(), 'wankolog.db');
    await databaseFactory.deleteDatabase(path);
    _database = null;
  }
}