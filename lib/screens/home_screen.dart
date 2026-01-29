import 'package:flutter/material.dart';
import 'input_tanaman_screen.dart';
import 'input_biaya_screen.dart';
import 'input_panen_screen.dart';
import 'laporan_screen.dart';
import 'daftar_tanaman_screen.dart';

/// Halaman Home dengan menu utama
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Petani Jaya'),
        centerTitle: true,
        elevation: 0,
        backgroundColor: Colors.green[700],
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Header Text
            const Text(
              'Catatan Pertanian Anda',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Colors.green,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 30),

            // Menu Button 1: Data Tanam
            _buildMenuButton(
              context,
              'Catat Tanaman',
              'Tambah data tanam baru\nTanggal, jenis, estimasi panen',
              Icons.agriculture,
              Colors.green,
              () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const InputTanamanScreen(),
                  ),
                );
              },
            ),
            const SizedBox(height: 15),

            // Menu Button 2: Daftar Tanaman
            _buildMenuButton(
              context,
              'Daftar Tanaman',
              'Lihat semua tanaman\nyang sudah dicatat',
              Icons.list,
              Colors.blue,
              () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const DaftarTanamanScreen(),
                  ),
                );
              },
            ),
            const SizedBox(height: 15),

            // Menu Button 3: Catat Biaya
            _buildMenuButton(
              context,
              'Catat Biaya',
              'Pupuk, pestisida, upah\ndan biaya lainnya',
              Icons.monetization_on,
              Colors.orange,
              () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const InputBiayaScreen(),
                  ),
                );
              },
            ),
            const SizedBox(height: 15),

            // Menu Button 4: Hasil Panen
            _buildMenuButton(
              context,
              'Catat Hasil Panen',
              'Jumlah hasil dan harga\njual hasil panen',
              Icons.shopping_cart,
              Colors.purple,
              () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const InputPanenScreen(),
                  ),
                );
              },
            ),
            const SizedBox(height: 15),

            // Menu Button 5: Laporan
            _buildMenuButton(
              context,
              'Laporan Untung / Rugi',
              'Lihat ringkasan biaya\npendapatan dan keuntungan',
              Icons.assessment,
              Colors.red,
              () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const LaporanScreen(),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  /// Widget untuk membuat tombol menu
  Widget _buildMenuButton(
    BuildContext context,
    String title,
    String subtitle,
    IconData icon,
    Color color,
    VoidCallback onPressed,
  ) {
    return ElevatedButton(
      onPressed: onPressed,
      style: ElevatedButton.styleFrom(
        backgroundColor: color,
        padding: const EdgeInsets.symmetric(vertical: 20),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        elevation: 5,
      ),
      child: Column(
        children: [
          Icon(icon, size: 40, color: Colors.white),
          const SizedBox(height: 10),
          Text(
            title,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 5),
          Text(
            subtitle,
            style: const TextStyle(fontSize: 12, color: Colors.white70),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
