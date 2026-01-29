import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/tanaman.dart';
import '../models/biaya.dart';
import '../models/panen.dart';
import '../services/database_service.dart';

/// Halaman laporan: untung/rugi, total biaya, total pendapatan
class LaporanScreen extends StatefulWidget {
  const LaporanScreen({super.key});

  @override
  State<LaporanScreen> createState() => _LaporanScreenState();
}

class _LaporanScreenState extends State<LaporanScreen> {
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
        title: const Text('Laporan Untung/Rugi'),
        backgroundColor: Colors.red[700],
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
                  Icon(Icons.assessment, size: 80, color: Colors.grey[300]),
                  const SizedBox(height: 20),
                  const Text(
                    'Belum ada data tanaman',
                    style: TextStyle(fontSize: 18, color: Colors.grey),
                  ),
                  const SizedBox(height: 10),
                  const Text(
                    'Silakan catat tanaman terlebih dahulu',
                    style: TextStyle(fontSize: 14, color: Colors.grey),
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
              return _buildTamanCard(t);
            },
          );
        },
      ),
    );
  }

  Widget _buildTamanCard(Tanaman tanaman) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 8),
      child: Padding(
        padding: const EdgeInsets.all(15),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Text(
              tanaman.jenisTanaman,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 5),
            Text(
              'Tanam: ${tanaman.tanggalTanam.day}/${tanaman.tanggalTanam.month}/${tanaman.tanggalTanam.year}',
              style: const TextStyle(fontSize: 13, color: Colors.grey),
            ),
            const SizedBox(height: 20),

            // Detail laporan
            FutureBuilder<Map<String, dynamic>>(
              future: _dbService.hitungUntungRugi(tanaman.id!),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (snapshot.hasError) {
                  return Text('Error: ${snapshot.error}');
                }

                final data = snapshot.data ?? {};
                final totalBiaya =
                    (data['total_biaya'] as num?)?.toDouble() ?? 0.0;
                final totalPendapatan =
                    (data['total_pendapatan'] as num?)?.toDouble() ?? 0.0;
                final untungRugi =
                    (data['untung_rugi'] as num?)?.toDouble() ?? 0.0;
                final status = data['status'] as String? ?? 'NETRAL';

                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Total Biaya
                    _buildDetailRow(
                      'Total Biaya',
                      'Rp ${_formatCurrency(totalBiaya)}',
                      Colors.orange,
                    ),
                    const SizedBox(height: 12),

                    // Total Pendapatan
                    _buildDetailRow(
                      'Total Pendapatan',
                      'Rp ${_formatCurrency(totalPendapatan)}',
                      Colors.green,
                    ),
                    const SizedBox(height: 12),

                    // Divider
                    Container(height: 1, color: Colors.grey[300]),
                    const SizedBox(height: 12),

                    // Status & Hasil (Untung/Rugi)
                    Container(
                      padding: const EdgeInsets.all(15),
                      decoration: BoxDecoration(
                        color: _getStatusColor(status)[0],
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: _getStatusColor(status)[1],
                          width: 2,
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'STATUS: $status',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                              color: _getStatusColor(status)[1],
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Rp ${_formatCurrency(untungRugi.abs())}',
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              color: _getStatusColor(status)[1],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                );
              },
            ),

            const SizedBox(height: 15),

            // Detail links
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _buildDetailLink(
                  'Lihat Biaya',
                  Colors.orange,
                  () => _showBiayaDetail(tanaman.id!),
                ),
                _buildDetailLink(
                  'Lihat Panen',
                  Colors.purple,
                  () => _showPanenDetail(tanaman.id!),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailRow(String label, String value, Color color) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
        ),
        Text(
          value,
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
      ],
    );
  }

  Widget _buildDetailLink(String label, Color color, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 8),
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: color),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
      ),
    );
  }

  List<Color> _getStatusColor(String status) {
    if (status == 'UNTUNG') {
      return [Colors.green[50]!, Colors.green[700]!];
    } else if (status == 'RUGI') {
      return [Colors.red[50]!, Colors.red[700]!];
    } else {
      return [Colors.grey[50]!, Colors.grey[700]!];
    }
  }

  String _formatCurrency(double value) {
    final formatter = NumberFormat('#,##0', 'id_ID');
    return formatter.format(value.toInt());
  }

  void _showBiayaDetail(int tamanId) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Detail Biaya'),
        content: FutureBuilder<List<Biaya>>(
          future: _dbService.getBiayaByTamanId(tamanId),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const CircularProgressIndicator();
            }

            final biayaList = snapshot.data ?? [];
            if (biayaList.isEmpty) {
              return const Text('Belum ada data biaya');
            }

            double totalBiaya = 0;
            for (var b in biayaList) {
              totalBiaya += b.totalBiaya();
            }

            return SizedBox(
              width: double.maxFinite,
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    ...biayaList.map(
                      (b) => Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '${b.jenisBiaya.toUpperCase()} - ${b.deskripsi}',
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Text(
                              '${b.jumlah} ${b.satuan} x Rp ${_formatCurrency(b.harga)} = Rp ${_formatCurrency(b.totalBiaya())}',
                              style: const TextStyle(fontSize: 12),
                            ),
                          ],
                        ),
                      ),
                    ),
                    Container(
                      margin: const EdgeInsets.only(top: 10),
                      padding: const EdgeInsets.only(top: 10),
                      decoration: BoxDecoration(
                        border: Border(
                          top: BorderSide(color: Colors.grey[300]!),
                        ),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'Total Biaya',
                            style: TextStyle(fontWeight: FontWeight.bold),
                          ),
                          Text(
                            'Rp ${_formatCurrency(totalBiaya)}',
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              color: Colors.orange,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Tutup'),
          ),
        ],
      ),
    );
  }

  void _showPanenDetail(int tamanId) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Detail Panen'),
        content: FutureBuilder<List<Panen>>(
          future: _dbService.getPanenByTamanId(tamanId),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const CircularProgressIndicator();
            }

            final panenList = snapshot.data ?? [];
            if (panenList.isEmpty) {
              return const Text('Belum ada data panen');
            }

            double totalPendapatan = 0;
            for (var p in panenList) {
              totalPendapatan += p.totalPendapatan();
            }

            return SizedBox(
              width: double.maxFinite,
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    ...panenList.map(
                      (p) => Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '${p.tanggalPanen.day}/${p.tanggalPanen.month}/${p.tanggalPanen.year}',
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Text(
                              '${p.jumlahHasilKg} kg x Rp ${_formatCurrency(p.hargaPerKg)} = Rp ${_formatCurrency(p.totalPendapatan())}',
                              style: const TextStyle(fontSize: 12),
                            ),
                          ],
                        ),
                      ),
                    ),
                    Container(
                      margin: const EdgeInsets.only(top: 10),
                      padding: const EdgeInsets.only(top: 10),
                      decoration: BoxDecoration(
                        border: Border(
                          top: BorderSide(color: Colors.grey[300]!),
                        ),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'Total Pendapatan',
                            style: TextStyle(fontWeight: FontWeight.bold),
                          ),
                          Text(
                            'Rp ${_formatCurrency(totalPendapatan)}',
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              color: Colors.green,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Tutup'),
          ),
        ],
      ),
    );
  }
}
