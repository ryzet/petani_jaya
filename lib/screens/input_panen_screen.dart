import 'package:flutter/material.dart';
import '../models/tanaman.dart';
import '../models/panen.dart';
import '../services/database_service.dart';

/// Form input hasil panen
class InputPanenScreen extends StatefulWidget {
  const InputPanenScreen({super.key});

  @override
  State<InputPanenScreen> createState() => _InputPanenScreenState();
}

class _InputPanenScreenState extends State<InputPanenScreen> {
  late TextEditingController _jumlahKgController;
  late TextEditingController _hargaPerKgController;
  late TextEditingController _catatanController;

  late DateTime _selectedDate;
  final DatabaseService _dbService = DatabaseService();

  Tanaman? _selectedTanaman;
  List<Tanaman> _tamanList = [];

  @override
  void initState() {
    super.initState();
    _jumlahKgController = TextEditingController();
    _hargaPerKgController = TextEditingController();
    _catatanController = TextEditingController();
    _selectedDate = DateTime.now();
    _loadTanaman();
  }

  Future<void> _loadTanaman() async {
    final tanaman = await _dbService.getAllTanaman();
    setState(() {
      _tamanList = tanaman;
      if (_tamanList.isNotEmpty) {
        _selectedTanaman = _tamanList[0];
      }
    });
  }

  @override
  void dispose() {
    _jumlahKgController.dispose();
    _hargaPerKgController.dispose();
    _catatanController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Catat Hasil Panen'),
        backgroundColor: Colors.purple[700],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Pilih Tanaman
            const Text(
              'Tanaman',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            if (_tamanList.isEmpty)
              Container(
                padding: const EdgeInsets.all(15),
                decoration: BoxDecoration(
                  color: Colors.red[50],
                  border: Border.all(color: Colors.red),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Text(
                  'Belum ada data tanaman. Silakan catat tanaman terlebih dahulu.',
                  style: TextStyle(color: Colors.red, fontSize: 14),
                ),
              )
            else
              DropdownButtonFormField<Tanaman>(
                value: _selectedTanaman,
                decoration: InputDecoration(
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 15,
                  ),
                ),
                items: _tamanList.map((tanaman) {
                  return DropdownMenuItem(
                    value: tanaman,
                    child: Text(tanaman.jenisTanaman),
                  );
                }).toList(),
                onChanged: (tanaman) {
                  setState(() => _selectedTanaman = tanaman);
                },
              ),
            const SizedBox(height: 20),

            // Jumlah Hasil (kg)
            const Text(
              'Jumlah Hasil Panen (kg)',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _jumlahKgController,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              decoration: InputDecoration(
                hintText: 'Masukkan jumlah dalam kg',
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

            // Harga Per Kg
            const Text(
              'Harga Per Kg (Rp)',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _hargaPerKgController,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              decoration: InputDecoration(
                hintText: 'Harga jual per kg',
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

            // Total Pendapatan (preview)
            if (_jumlahKgController.text.isNotEmpty &&
                _hargaPerKgController.text.isNotEmpty)
              Container(
                padding: const EdgeInsets.all(15),
                decoration: BoxDecoration(
                  color: Colors.green[50],
                  border: Border.all(color: Colors.green),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Total Pendapatan:',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: Colors.green,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Rp ${_calculateTotalPendapatan()}',
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.green,
                      ),
                    ),
                  ],
                ),
              ),
            const SizedBox(height: 20),

            // Tanggal Panen
            const Text(
              'Tanggal Panen',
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

            // Catatan
            const Text(
              'Catatan (opsional)',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _catatanController,
              maxLines: 2,
              decoration: InputDecoration(
                hintText: 'Catatan tambahan',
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
              onPressed: _selectedTanaman == null ? null : _savePanen,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.purple,
                padding: const EdgeInsets.symmetric(vertical: 15),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              child: const Text(
                'Simpan Hasil Panen',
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

  String _calculateTotalPendapatan() {
    try {
      final jumlah = double.parse(_jumlahKgController.text);
      final harga = double.parse(_hargaPerKgController.text);
      final total = jumlah * harga;
      return total.toStringAsFixed(0);
    } catch (e) {
      return '0';
    }
  }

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

  Future<void> _savePanen() async {
    if (_selectedTanaman == null ||
        _jumlahKgController.text.isEmpty ||
        _hargaPerKgController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Silakan isi semua field yang diperlukan'),
        ),
      );
      return;
    }

    try {
      final panen = Panen(
        tamanId: _selectedTanaman!.id!,
        tanggalPanen: _selectedDate,
        jumlahHasilKg: double.parse(_jumlahKgController.text),
        hargaPerKg: double.parse(_hargaPerKgController.text),
        catatan: _catatanController.text,
      );

      await _dbService.insertPanen(panen);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Hasil panen berhasil disimpan')),
      );

      // Mark tanaman as sudah panen
      if (_selectedTanaman != null) {
        _selectedTanaman!.sudahPanen = true;
        await _dbService.updateTanaman(_selectedTanaman!);
      }

      Navigator.pop(context, true);
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Error: $e')));
    }
  }
}
