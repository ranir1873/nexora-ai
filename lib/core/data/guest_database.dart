import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:sqflite/sqflite.dart';

/// Local SQLite database for guest data.
///
/// Guest-first: no account is needed, so ALL user data lives here on the
/// device (chats, projects, build jobs). Supabase is optional cloud storage
/// only and is never required to open or use the app.
class GuestDatabase {
  GuestDatabase._();

  static const String _fileName = 'nexora_guest.db';
  static const int _version = 1;

  static Database? _db;

  static Future<Database> instance() async {
    final existing = _db;
    if (existing != null && existing.isOpen) return existing;
    final dir = await getApplicationDocumentsDirectory();
    final dbPath = p.join(dir.path, _fileName);
    _db = await openDatabase(
      dbPath,
      version: _version,
      onCreate: _onCreate,
    );
    return _db!;
  }

  static Future<void> _onCreate(Database db, int version) async {
    // Chat history (guest-local). One row per message.
    await db.execute('''
      CREATE TABLE chats(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        guest_id TEXT NOT NULL,
        role TEXT NOT NULL,
        content TEXT NOT NULL,
        created_at INTEGER NOT NULL
      )
    ''');
    // Saved projects / creations.
    await db.execute('''
      CREATE TABLE projects(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        guest_id TEXT NOT NULL,
        title TEXT NOT NULL,
        kind TEXT NOT NULL,
        data TEXT NOT NULL,
        created_at INTEGER NOT NULL,
        updated_at INTEGER NOT NULL
      )
    ''');
    // Build Hub jobs (app builds requested by the guest).
    await db.execute('''
      CREATE TABLE build_jobs(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        guest_id TEXT NOT NULL,
        name TEXT NOT NULL,
        status TEXT NOT NULL,
        created_at INTEGER NOT NULL
      )
    ''');
  }

  /// Deletes all local guest data (used by Settings "Clear local data").
  static Future<void> clearAll() async {
    final db = await instance();
    await db.delete('chats');
    await db.delete('projects');
    await db.delete('build_jobs');
  }

  static Future<void> close() async {
    await _db?.close();
    _db = null;
  }
}
