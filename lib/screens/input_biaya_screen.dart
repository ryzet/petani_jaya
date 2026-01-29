import 'package:flutter/material.dart';
import '../models/tanaman.dart';
import '../models/biaya.dart';
import '../services/database_service.dart';

/// Form input data biaya
class InputBiayaScreen extends StatefulWidget {
  const InputBiayaScreen({super.key});

  @override
  State<InputBiayaScreen> createState() => _InputBiayaScreenState();
}

class _InputBiayaScreenState extends State<InputBiayaScreen> {
  late TextEditingController _deskripsiController;
  late TextEditingController _jumlahController;
  late TextEditingController _hargaController;
  late TextEditingController _catatanController;

  late DateTime _selectedDate;
  final DatabaseService _dbService = DatabaseService();

  Tanaman? _selectedTanaman;
  String _jenisBiaya = 'pupuk';
  String _satuan = 'kg';
  List<Tanaman> _tamanList = [];

  final List<String> _jenisBiayaList = [
    'pupuk',
    'pestisida',
    'upah',
    'benih',
    'air',
    'alat',
    'lainnya',
  ];

  final List<String> _satuanList = [
    'kg',
    'liter',
    'butir',
    'pack',
    'jam',
    'orang',
    'unit',
  ];

  @override
  void initState() {
    super.initState();
    _deskripsiController = TextEditingController();
    _jumlahController = TextEditingController();
    _hargaController = TextEditingController();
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
    _deskripsiController.dispose();
    _jumlahController.dispose();
    _hargaController.dispose();
    _catatanController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Catat Biaya'),
        backgroundColor: Colors.orange[700],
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

            // Jenis Biaya
            const Text(
              'Jenis Biaya',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            DropdownButtonFormField<String>(
              value: _jenisBiaya,
              decoration: InputDecoration(
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 15,
                ),
              ),
              items: _jenisBiayaList.map((jenis) {
                return DropdownMenuItem(
                  value: jenis,
                  child: Text(jenis.toUpperCase()),
                );
              }).toList(),
              onChanged: (jenis) {
                setState(() => _jenisBiaya = jenis!);
              },
            ),
            const SizedBox(height: 20),

            // Deskripsi
            const Text(
              'Deskripsi',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _deskripsiController,
              decoration: InputDecoration(
                hintText: 'Contoh: Urea, TSP, Paracuat 480SL',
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

            // Jumlah
            const Text(
              'Jumlah',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _jumlahController,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    decoration: InputDecoration(
                      hintText: 'Masukkan jumlah',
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
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: DropdownButtonFormField<String>(
                    value: _satuan,
                    decoration: InputDecoration(
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 15,
                      ),
                    ),
                    items: _satuanList.map((satuan) {
                      return DropdownMenuItem(
                        value: satuan,
                        child: Text(satuan),
                      );
                    }).toList(),
                    onChanged: (satuan) {
                      setState(() => _satuan = satuan!);
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),

            // Harga
            const Text(
              'Harga (Rp)',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _hargaController,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              decoration: InputDecoration(
                hintText: 'Harga per satuan',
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

            // Tanggal
            const Text(
              'Tanggal Biaya',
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
              onPressed: _selectedTanaman == null ? null : _saveBiaya,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.orange,
                padding: const EdgeInsets.symmetric(vertical: 15),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              child: const Text(
                'Simpan Biaya',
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

  Future<void> _saveBiaya() async {
    if (_selectedTanaman == null ||
        _jumlahController.text.isEmpty ||
        _hargaController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Silakan isi semua field yang diperlukan'),
        ),
      );
      return;
    }

    try {
      final biaya = Biaya(
        tamanId: _selectedTanaman!.id!,
        jenisBiaya: _jenisBiaya,
        deskripsi: _deskripsiController.text,
        jumlah: double.parse(_jumlahController.text),
        satuan: _satuan,
        harga: double.parse(_hargaController.text),
        tanggal: _selectedDate,
        catatan: _catatanController.text,
      );

      await _dbService.insertBiaya(biaya);
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Biaya berhasil disimpan')));

      // Reset form
      _deskripsiController.clear();
      _jumlahController.clear();
      _hargaController.clear();
      _catatanController.clear();
      _selectedDate = DateTime.now();
      setState(() {});

      Navigator.pop(context, true);
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Error: $e')));
    }
  }
}
