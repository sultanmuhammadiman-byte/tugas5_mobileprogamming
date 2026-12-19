import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

import 'karyawan.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._();
  DatabaseHelper._();

  Database? _db; // menyimpan koneksi database

  Future<Database> get db async {
    return _db ??= await openDatabase(
      join(await getDatabasesPath(), 'karyawan.db'),
      version: 1,
      onCreate: (db, version) => db.execute(
        'CREATE TABLE karyawan ('
        'id INTEGER PRIMARY KEY AUTOINCREMENT, '
        'nama TEXT, '
        'jabatan TEXT, '
        'departemen TEXT, '
        'gaji INTEGER, '
        'telepon TEXT)',
      ),
    );
  }

  Future<void> create(Karyawan k) async =>
      (await db).insert('karyawan', k.toMap());

  Future<List<Karyawan>> readAll({String keyword = ''}) async {
    final rows = await (await db).query(
      'karyawan',
      where: keyword.isEmpty ? null : 'nama LIKE ?',
      whereArgs: keyword.isEmpty ? null : ['%$keyword%'], // query berparameter
      orderBy: 'id DESC',
    );
    return rows.map(Karyawan.fromMap).toList();
  }

  Future<void> update(Karyawan k) async => (await db).update(
    'karyawan',
    k.toMap(),
    where: 'id = ?',
    whereArgs: [k.id],
  );

  Future<void> delete(int id) async =>
      (await db).delete('karyawan', where: 'id = ?', whereArgs: [id]);
}
