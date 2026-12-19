import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

import 'karyawan.dart';

// Class pembantu untuk semua operasi database (CRUD).
class DatabaseHelper {
  // Singleton: hanya ada satu objek DatabaseHelper.
  static final DatabaseHelper instance = DatabaseHelper._();
  DatabaseHelper._();

  Database? _db; // menyimpan koneksi database

  // Membuka (atau membuat) database karyawan.db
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

  // CREATE: menambah data baru.
  Future<void> create(Karyawan k) async =>
      (await db).insert('karyawan', k.toMap());

  // READ: mengambil semua data (opsional: cari berdasarkan nama).
  Future<List<Karyawan>> readAll({String keyword = ''}) async {
    final rows = await (await db).query(
      'karyawan',
      where: keyword.isEmpty ? null : 'nama LIKE ?',
      whereArgs: keyword.isEmpty ? null : ['%$keyword%'], // query berparameter
      orderBy: 'id DESC',
    );
    return rows.map(Karyawan.fromMap).toList();
  }

  // UPDATE: mengubah data berdasarkan id.
  Future<void> update(Karyawan k) async => (await db).update(
        'karyawan',
        k.toMap(),
        where: 'id = ?',
        whereArgs: [k.id],
      );

  // DELETE: menghapus data berdasarkan id.
  Future<void> delete(int id) async =>
      (await db).delete('karyawan', where: 'id = ?', whereArgs: [id]);
}