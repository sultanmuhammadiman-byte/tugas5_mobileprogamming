import 'package:flutter/material.dart';
import 'database.dart';
import 'karyawan.dart';

class CRUD extends StatefulWidget {
  const CRUD({super.key});

  @override
  State<CRUD> createState() => _CRUDState();
}

class _CRUDState extends State<CRUD> {
  final _formKey = GlobalKey<FormState>();
  final _namaC = TextEditingController();
  final _jabatanC = TextEditingController();
  final _gajiC = TextEditingController();
  final _teleponC = TextEditingController();
  final _cariC = TextEditingController();

  final _daftarDepartemen = [
    'IT',
    'HRD',
    'Keuangan',
    'Pemasaran',
    'Operasional',
  ];
  String? _departemen;

  List<Karyawan> _items = [];
  Karyawan? _editing; // null = mode tambah, isi = mode edit

  @override
  void initState() {
    super.initState();
    _loadItems();
  }

  @override
  void dispose() {
    _namaC.dispose();
    _jabatanC.dispose();
    _gajiC.dispose();
    _teleponC.dispose();
    _cariC.dispose();
    super.dispose();
  }

  Future<void> _loadItems() async {
    final data = await DatabaseHelper.instance.readAll(
      keyword: _cariC.text.trim(),
    );
    if (!mounted) return;
    setState(() => _items = data);
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    final k = Karyawan(
      id: _editing?.id,
      nama: _namaC.text.trim(),
      jabatan: _jabatanC.text.trim(),
      departemen: _departemen!,
      gaji: int.parse(_gajiC.text.trim()),
      telepon: _teleponC.text.trim(),
    );

    try {
      if (_editing == null) {
        await DatabaseHelper.instance.create(k);
        _pesan('Data karyawan berhasil ditambahkan');
      } else {
        await DatabaseHelper.instance.update(k);
        _pesan('Data karyawan berhasil diubah');
      }
      _resetForm();
      await _loadItems();
    } catch (e) {
      _pesan('Gagal menyimpan data: $e');
    }
  }

  void _edit(Karyawan k) {
    setState(() {
      _editing = k;
      _namaC.text = k.nama;
      _jabatanC.text = k.jabatan;
      _gajiC.text = k.gaji.toString();
      _teleponC.text = k.telepon;
      _departemen = k.departemen;
    });
  }

  Future<void> _hapus(Karyawan k) async {
    final yakin = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hapus data?'),
        content: Text('Data "${k.nama}" akan dihapus permanen.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
    if (yakin != true) return;

    try {
      await DatabaseHelper.instance.delete(k.id!);
      if (_editing?.id == k.id) _resetForm();
      _pesan('Data karyawan berhasil dihapus');
      await _loadItems();
    } catch (e) {
      _pesan('Gagal menghapus data: $e');
    }
  }

  void _resetForm() {
    _formKey.currentState?.reset();
    _namaC.clear();
    _jabatanC.clear();
    _gajiC.clear();
    _teleponC.clear();
    setState(() {
      _editing = null;
      _departemen = null;
    });
  }

  void _pesan(String teks) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(teks)));
  }

  String _rupiah(int angka) {
    final s = angka.toString();
    final hasil = s.replaceAllMapped(
      RegExp(r'\B(?=(\d{3})+(?!\d))'),
      (m) => '.',
    );
    return 'Rp $hasil';
  }

  @override
  Widget build(BuildContext context) {
    final modeEdit = _editing != null;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Data Karyawan'),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Form(
            key: _formKey,
            child: Column(
              children: [
                TextFormField(
                  controller: _namaC,
                  decoration: const InputDecoration(
                    labelText: 'Nama',
                    border: OutlineInputBorder(),
                  ),
                  validator: (v) => (v == null || v.trim().isEmpty)
                      ? 'Nama wajib diisi'
                      : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _jabatanC,
                  decoration: const InputDecoration(
                    labelText: 'Jabatan',
                    border: OutlineInputBorder(),
                  ),
                  validator: (v) => (v == null || v.trim().isEmpty)
                      ? 'Jabatan wajib diisi'
                      : null,
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  initialValue: _departemen,
                  decoration: const InputDecoration(
                    labelText: 'Departemen',
                    border: OutlineInputBorder(),
                  ),
                  items: _daftarDepartemen
                      .map((d) => DropdownMenuItem(value: d, child: Text(d)))
                      .toList(),
                  onChanged: (v) => setState(() => _departemen = v),
                  validator: (v) => v == null ? 'Pilih departemen' : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _gajiC,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Gaji (Rp)',
                    border: OutlineInputBorder(),
                  ),
                  validator: (v) {
                    final n = int.tryParse((v ?? '').trim());
                    if (n == null) return 'Gaji harus berupa angka';
                    if (n <= 0) return 'Gaji harus lebih dari 0';
                    return null;
                  },
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _teleponC,
                  keyboardType: TextInputType.phone,
                  decoration: const InputDecoration(
                    labelText: 'No. Telepon',
                    border: OutlineInputBorder(),
                  ),
                  validator: (v) {
                    final t = (v ?? '').trim();
                    if (t.isEmpty) return 'Telepon wajib diisi';
                    if (!RegExp(r'^\d{9,15}$').hasMatch(t)) {
                      return 'Telepon 9-15 digit angka';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: _save,
                        icon: Icon(modeEdit ? Icons.save : Icons.add),
                        label: Text(modeEdit ? 'Update' : 'Tambah'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.blue,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                        ),
                      ),
                    ),
                    if (modeEdit) ...[
                      const SizedBox(width: 8),
                      OutlinedButton(
                        onPressed: _resetForm,
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(
                            vertical: 14,
                            horizontal: 20,
                          ),
                        ),
                        child: const Text('Batal'),
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          TextField(
            controller: _cariC,
            decoration: const InputDecoration(
              labelText: 'Cari nama karyawan',
              prefixIcon: Icon(Icons.search),
              border: OutlineInputBorder(),
            ),
            onChanged: (_) => _loadItems(),
          ),
          const SizedBox(height: 12),
          if (_items.isEmpty)
            const Padding(
              padding: EdgeInsets.all(24),
              child: Center(child: Text('Belum ada data karyawan')),
            ),
          ..._items.map(
            (k) => Card(
              child: ListTile(
                leading: CircleAvatar(
                  child: Text(
                    k.nama.isNotEmpty ? k.nama[0].toUpperCase() : '?',
                  ),
                ),
                title: Text(k.nama),
                subtitle: Text(
                  '${k.jabatan} • ${k.departemen}\n${_rupiah(k.gaji)} • ${k.telepon}',
                ),
                isThreeLine: true,
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      icon: const Icon(Icons.edit, color: Colors.blue),
                      onPressed: () => _edit(k),
                    ),
                    IconButton(
                      icon: const Icon(Icons.delete, color: Colors.red),
                      onPressed: () => _hapus(k),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
