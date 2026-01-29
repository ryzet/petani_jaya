import 'package:flutter/material.dart';
import '../models/tanaman.dart';
import '../services/database_service.dart';

/// Form input data tanaman baru
class InputTanamanScreen extends StatefulWidget {
  final Tanaman? tanaman;

  const InputTanamanScreen({super.key, this.tanaman});

  @override
  State<InputTanamanScreen> createState() => _InputTanamanScreenState();
}

class _InputTanamanScreenState extends State<InputTanamanScreen> {
  late TextEditingController _jenisTanamanController;
  late TextEditingController _catatanController;
  late DateTime _selectedDate;
  final DatabaseService _dbService = DatabaseService();

  @override
  void initState() {
    super.initState();
    _jenisTanamanController = TextEditingController(
      text: widget.tanaman?.jenisTanaman ?? '',
    );
    _catatanController = TextEditingController(
      text: widget.tanaman?.catatan ?? '',
    );
    _selectedDate = widget.tanaman?.tanggalTanam ?? DateTime.now();
  }

  @override
  void dispose() {
    _jenisTanamanController.dispose();
    _catatanController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.tanaman == null ? 'Catat Tanaman Baru' : 'Edit Tanaman',
        ),
        backgroundColor: Colors.green[700],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Input Jenis Tanaman
            const Text(
              'Jenis Tanaman',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _jenisTanamanController,
              decoration: InputDecoration(
                hintText: 'Contoh: padi, jagung, cabai, tomat',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 15,
                ),
              ),
              style: const TextStyle(fontSize: 16),
            ),
            const SizedBox(height: 20),

            // Pilih Tanggal Tanam
            const Text(
              'Tanggal Tanam',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            GestureDetector(
              onTap: () => _selectDate(context),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 15,
                ),
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.grey),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  '${_selectedDate.day}/${_selectedDate.month}/${_selectedDate.year}',
                  style: const TextStyle(fontSize: 16),
                ),
              ),
            ),
            const SizedBox(height: 20),

            // Info Estimasi Panen
            Container(
              padding: const EdgeInsets.all(15),
              decoration: BoxDecoration(
                color: Colors.blue[50],
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.blue),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Estimasi Tanggal Panen:',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: Colors.blue,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    _getEstimasiPanen(),
                    style: const TextStyle(fontSize: 14, color: Colors.blue),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    _getInfoPanen(),
                    style: const TextStyle(fontSize: 12, color: Colors.blue),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Input Catatan
            const Text(
              'Catatan (opsional)',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _catatanController,
              maxLines: 3,
              decoration: InputDecoration(
                hintText: 'Catatan tambahan tentang penanaman',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 15,
                ),
              ),
              style: const TextStyle(fontSize: 16),
            ),
            const SizedBox(height: 30),

            // Tombol Simpan
            ElevatedButton(
              onPressed: _saveTanaman,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.green,
                padding: const EdgeInsets.symmetric(vertical: 15),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              child: const Text(
                'Simpan Data Tanam',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Buka date picker
  Future<void> _selectDate(BuildContext context) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
    );
    if (picked != null) {
      setState(() => _selectedDate = picked);
    }
  }

  /// Hitung estimasi panen
  String _getEstimasiPanen() {
    final tanaman = Tanaman(
      jenisTanaman: _jenisTanamanController.text,
      tanggalTanam: _selectedDate,
    );
    tanaman.hitungEstimasiPanen();

    if (tanaman.estimasiPanen != null) {
      final date = tanaman.estimasiPanen!;
      return '${date.day}/${date.month}/${date.year}';
    }
    return 'Belum ada';
  }

  /// Info panen berdasarkan jenis
  String _getInfoPanen() {
    final jenis = _jenisTanamanController.text.toLowerCase().trim();

    if (jenis.isEmpty) return '';

    if (jenis.contains('padi')) return '(Padi: 110 hari)';
    if (jenis.contains('jagung')) return '(Jagung: 90 hari)';
    if (jenis.contains('cabai')) return '(Cabai: 120 hari)';
    if (jenis.contains('tomat')) return '(Tomat: 70 hari)';
    if (jenis.contains('bayam')) return '(Bayam: 45 hari)';
    if (jenis.contains('bawang')) return '(Bawang: 100 hari)';

    return '(Lain-lain: 60 hari)';
  }

  /// Simpan data tanaman ke database
  Future<void> _saveTanaman() async {
    if (_jenisTanamanController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Jenis tanaman tidak boleh kosong')),
      );
      return;
    }

    final tanaman = Tanaman(
      id: widget.tanaman?.id,
      jenisTanaman: _jenisTanamanController.text,
      tanggalTanam: _selectedDate,
      catatan: _catatanController.text,
    );
    tanaman.hitungEstimasiPanen();

    try {
      if (widget.tanaman == null) {
        await _dbService.insertTanaman(tanaman);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Data tanaman berhasil disimpan')),
        );
      } else {
        await _dbService.updateTanaman(tanaman);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Data tanaman berhasil diperbarui')),
        );
      }
      Navigator.pop(context, true);
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Error: $e')));
    }
  }
}
