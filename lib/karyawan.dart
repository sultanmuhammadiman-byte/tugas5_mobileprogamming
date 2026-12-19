// Model data "Karyawan".
// Class ini mewakili satu baris data di tabel 'karyawan' pada database.
class Karyawan {
  final int? id; // id unik dari database (null saat data baru)
  final String nama; // nama karyawan
  final String jabatan; // jabatan (kolom baru)
  final String departemen; // departemen (kolom baru)
  final int gaji; // gaji pokok (kolom baru)
  final String telepon; // nomor telepon (kolom baru)

  Karyawan({
    this.id,
    required this.nama,
    required this.jabatan,
    required this.departemen,
    required this.gaji,
    required this.telepon,
  });

  // Objek -> Map (key harus sama dengan nama kolom tabel).
  Map<String, dynamic> toMap() => {
        'id': id,
        'nama': nama,
        'jabatan': jabatan,
        'departemen': departemen,
        'gaji': gaji,
        'telepon': telepon,
      };

  // Map hasil query -> objek Karyawan.
  factory Karyawan.fromMap(Map<String, dynamic> map) => Karyawan(
        id: map['id'] as int?,
        nama: map['nama'] as String,
        jabatan: map['jabatan'] as String,
        departemen: map['departemen'] as String,
        gaji: map['gaji'] as int,
        telepon: map['telepon'] as String,
      );
}