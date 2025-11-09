import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../services/m3u_parser.dart';

class FavoritesDB {
  static Database? _db;
  static Future init() async {
    final path = join(await getDatabasesPath(), 'favorites.db');
    _db = await openDatabase(path, version:1, onCreate: (db, v){
      db.execute('CREATE TABLE favs(id INTEGER PRIMARY KEY AUTOINCREMENT, title TEXT, url TEXT UNIQUE, group_title TEXT, logo TEXT)');
    });
  }

  static Future add(M3uEntry e) async {
    await _db!.insert('favs', {'title': e.title, 'url': e.url, 'group_title': e.group, 'logo': e.logo}, conflictAlgorithm: ConflictAlgorithm.replace);
  }

  static Future remove(String url) async {
    await _db!.delete('favs', where: 'url = ?', whereArgs: [url]);
  }

  static Future<bool> isFavorite(String url) async {
    final rows = await _db!.query('favs', where: 'url = ?', whereArgs: [url]);
    return rows.isNotEmpty;
  }

  static Future<List<Map<String,dynamic>>> all() async {
    final rows = await _db!.query('favs', orderBy: 'title');
    return rows;
  }
}
