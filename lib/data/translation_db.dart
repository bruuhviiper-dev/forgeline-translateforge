import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'translation_record.dart';

class TranslationDb {
  static const _dbName    = 'translateforge.db';
  static const _dbVersion = 1;
  static const _table     = 'translations';

  static Database? _db;

  static Future<Database> _open() async {
    _db ??= await openDatabase(
      join(await getDatabasesPath(), _dbName),
      version: _dbVersion,
      onCreate: (db, _) => db.execute('''
        CREATE TABLE $_table (
          id          INTEGER PRIMARY KEY AUTOINCREMENT,
          source_text TEXT    NOT NULL,
          result_text TEXT    NOT NULL,
          source_lang TEXT    NOT NULL,
          target_lang TEXT    NOT NULL,
          created_at  INTEGER NOT NULL,
          is_favorite INTEGER NOT NULL DEFAULT 0
        )
      '''),
    );
    return _db!;
  }

  static Future<TranslationRecord> insert(TranslationRecord rec) async {
    final db = await _open();
    final id = await db.insert(_table, rec.toMap(),
        conflictAlgorithm: ConflictAlgorithm.replace);
    return TranslationRecord(
      id: id, sourceText: rec.sourceText, resultText: rec.resultText,
      sourceLang: rec.sourceLang, targetLang: rec.targetLang,
      createdAt: rec.createdAt, isFavorite: rec.isFavorite,
    );
  }

  static Future<List<TranslationRecord>> getAll({bool favoritesOnly = false}) async {
    final db = await _open();
    final rows = await db.query(
      _table,
      where:    favoritesOnly ? 'is_favorite = 1' : null,
      orderBy: 'created_at DESC',
      limit:   500,
    );
    return rows.map(TranslationRecord.fromMap).toList();
  }

  static Future<void> toggleFavorite(int id, bool value) async {
    final db = await _open();
    await db.update(_table, {'is_favorite': value ? 1 : 0},
        where: 'id = ?', whereArgs: [id]);
  }

  static Future<void> delete(int id) async {
    final db = await _open();
    await db.delete(_table, where: 'id = ?', whereArgs: [id]);
  }

  static Future<void> clearAll() async {
    final db = await _open();
    await db.delete(_table);
  }
}
