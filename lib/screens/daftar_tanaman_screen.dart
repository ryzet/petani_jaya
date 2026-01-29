import 'package:flutter/material.dart';
import '../models/tanaman.dart';
import '../services/database_service.dart';
import 'input_tanaman_screen.dart';

/// Halaman daftar semua tanaman yang telah dicatat
class DaftarTanamanScreen extends StatefulWidget {
  const DaftarTanamanScreen({super.key});

  @override
  State<DaftarTanamanScreen> createState() => _DaftarTanamanScreenState();
}

class _DaftarTanamanScreenState extends State<DaftarTanamanScreen> {
  final DatabaseService _dbService = DatabaseService();
  late Future<List<Tanaman>> _tamanList;

  @override
  void initState() {
    super.initState();
    _refreshData();
  }

  void _refreshData() {
    setState(() {
      _tamanList = _dbService.getAllTanaman();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Daftar Tanaman'),
        backgroundColor: Colors.blue[700],
      ),
      body: FutureBuilder<List<Tanaman>>(
        future: _tamanList,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }

          final tanaman = snapshot.data ?? [];

          if (tanaman.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.agriculture, size: 80, color: Colors.grey[300]),
                  const SizedBox(height: 20),
                  const Text(
                    'Belum ada data tanaman',
                    style: TextStyle(fontSize: 18, color: Colors.grey),
                  ),
                  const SizedBox(height: 30),
                  ElevatedButton(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const InputTanamanScreen(),
                        ),
                      ).then((_) => _refreshData());
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 30,
                        vertical: 15,
                      ),
                    ),
                    child: const Text(
                      'Tambah Tanaman',
                      style: TextStyle(fontSize: 16, color: Colors.white),
                    ),
                  ),
                ],
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(10),
            itemCount: tanaman.length,
            itemBuilder: (context, index) {
              final t = tanaman[index];
              return Card(
                margin: const EdgeInsets.symmetric(vertical: 8),
                child: Padding(
                  padding: const EdgeInsets.all(15),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  t.jenisTanaman,
                                  style: const TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(height: 5),
                                Text(
                                  'Tanggal tanam: ${t.tanggalTanam.day}/${t.tanggalTanam.month}/${t.tanggalTanam.year}',
                                  style: const TextStyle(fontSize: 14),
                                ),
                              ],
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 5,
                            ),
                            decoration: BoxDecoration(
                              color: t.sudahPanen
                                  ? Colors.green[100]
                                  : Colors.orange[100],
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              t.sudahPanen ? 'Sudah Panen' : 'Belum Panen',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                                color: t.sudahPanen
                                    ? Colors.green[700]
                                    : Colors.orange[700],
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Text(
                        'Est. panen: ${t.estimasiPanen?.day}/${t.estimasiPanen?.month}/${t.estimasiPanen?.year} (${_hariDari(t.estimasiPanen)} hari lagi)',
                        style: const TextStyle(
                          fontSize: 13,
                          color: Colors.grey,
                        ),
                      ),
                      if (t.catatan.isNotEmpty) ...[
                        const SizedBox(height: 8),
                        Text(
                          'Catatan: ${t.catatan}',
                          style: const TextStyle(
                            fontSize: 13,
                            color: Colors.grey,
                          ),
                        ),
                      ],
                      const SizedBox(height: 15),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          ElevatedButton(
                            onPressed: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) =>
                                      InputTanamanScreen(tanaman: t),
                                ),
                              ).then((_) => _refreshData());
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.blue,
                            ),
                            child: const Text('Edit'),
                          ),
                          const SizedBox(width: 10),
                          ElevatedButton(
                            onPressed: () => _deleteTanaman(t.id!),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.red,
                            ),
                            child: const Text('Hapus'),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const InputTanamanScreen()),
          ).then((_) => _refreshData());
        },
        backgroundColor: Colors.green,
        child: const Icon(Icons.add),
      ),
    );
  }

  String _hariDari(DateTime? date) {
    if (date == null) return '?';
    final diff = date.difference(DateTime.now()).inDays;
    return diff > 0 ? diff.toString() : '0';
  }

  Future<void> _deleteTanaman(int id) async {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Hapus Tanaman?'),
        content: const Text('Apakah Anda yakin ingin menghapus tanaman ini?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(context);
              try {
                await _dbService.deleteTanaman(id);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Tanaman berhasil dihapus')),
                );
                _refreshData();
              } catch (e) {
                ScaffoldMessenger.of(
                  context,
                ).showSnackBar(SnackBar(content: Text('Error: $e')));
              }
            },
            child: const Text('Hapus', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }
}
