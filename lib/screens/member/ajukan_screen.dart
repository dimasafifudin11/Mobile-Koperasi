import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../data/mock_database.dart';
import '../member/main_screen.dart';

class AjukanScreen extends StatefulWidget {
  const AjukanScreen({super.key});

  @override
  State<AjukanScreen> createState() => _AjukanScreenState();
}

class _AjukanScreenState extends State<AjukanScreen> {
  final _amountController = TextEditingController();
  final currency = NumberFormat.currency(
    locale: 'id_ID',
    symbol: 'Rp ',
    decimalDigits: 0,
  );

  // Opsi Tenor (Bulan)
  final List<int> _tenorOptions = [3, 6, 12, 24];
  int _selectedTenor = 12; // Default 12 bulan

  double _estimasiCicilan = 0;
  double _totalBunga = 0;
  double _totalBayar = 0;

  @override
  void initState() {
    super.initState();
    _amountController.addListener(_hitungSimulasi);
  }

  void _hitungSimulasi() {
    if (_amountController.text.isEmpty) {
      setState(() {
        _estimasiCicilan = 0;
        _totalBunga = 0;
        _totalBayar = 0;
      });
      return;
    }

    String cleanAmount = _amountController.text.replaceAll(
      RegExp(r'[^0-9]'),
      '',
    );
    double principal = double.tryParse(cleanAmount) ?? 0;

    // LOGIC BUNGA 2% FLAT PER BULAN
    double bungaPerBulan = 0.02;
    double totalBungaRp = principal * bungaPerBulan * _selectedTenor;
    double totalPinjaman = principal + totalBungaRp;
    double cicilanPerBulan = totalPinjaman / _selectedTenor;

    setState(() {
      _totalBunga = totalBungaRp;
      _totalBayar = totalPinjaman;
      _estimasiCicilan = cicilanPerBulan;
    });
  }

  void _ajukanPinjaman() {
    if (_amountController.text.isEmpty || _estimasiCicilan == 0) return;

    String cleanAmount = _amountController.text.replaceAll(
      RegExp(r'[^0-9]'),
      '',
    );
    double nominal = double.parse(cleanAmount);

    // Validasi Saldo (Opsional, misal max pinjaman 3x saldo)
    // if (nominal > MockDatabase.totalAset * 3) { ... }

    // SIMPAN KE MOCK DB
    // Generate ID Request Baru
    String newReqId =
        "R${(MockDatabase.loanRequests.length + 1).toString().padLeft(3, '0')}";

    MockDatabase.loanRequests.add({
      'id': newReqId,
      'user_id': MockDatabase.currentUserId,
      'nama': MockDatabase.currentUserName,
      'jumlah': nominal,
      'tenor': _selectedTenor,
      'tanggal': DateFormat('yyyy-MM-dd').format(DateTime.now()),
      'status': 'pending',
    });

    // Tampilkan Dialog Sukses
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.blue[50],
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.send_rounded,
                color: Colors.blue,
                size: 40,
              ),
            ),
            const SizedBox(height: 20),
            const Text(
              "Pengajuan Terkirim!",
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
            ),
            const SizedBox(height: 10),
            const Text(
              "Permintaan Anda sedang ditinjau oleh Admin. Cek status secara berkala di menu Riwayat.",
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey, fontSize: 13),
            ),
          ],
        ),
        actions: [
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () {
                Navigator.pop(context); // Tutup Dialog
                // Pindah ke Halaman Utama (Tab Home)
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(builder: (context) => const MainScreen()),
                );
              },
              child: const Text("KEMBALI KE BERANDA"),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        automaticallyImplyLeading: false, // HAPUS TOMBOL BACK
        title: const Text(
          "Ajukan Pinjaman",
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
        ),
        centerTitle: true,
        backgroundColor: Colors.white,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // INFO CARD
            Container(
              padding: const EdgeInsets.all(15),
              decoration: BoxDecoration(
                color: const Color(0xFFE3F2FD),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.blue.withOpacity(0.3)),
              ),
              child: Row(
                children: [
                  const Icon(Icons.info_outline, color: Colors.blue),
                  const SizedBox(width: 15),
                  const Expanded(
                    child: Text(
                      "Bunga ringan 2% flat per bulan. Proses cepat cair setelah verifikasi admin.",
                      style: TextStyle(fontSize: 12, color: Color(0xFF1565C0)),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 30),

            // INPUT NOMINAL
            const Text(
              "Mau pinjam berapa?",
              style: TextStyle(fontWeight: FontWeight.bold, color: Colors.grey),
            ),
            TextField(
              controller: _amountController,
              keyboardType: TextInputType.number,
              style: const TextStyle(
                fontSize: 40,
                fontWeight: FontWeight.bold,
                color: Color(0xFF2C3E50),
              ),
              decoration: InputDecoration(
                hintText: "0",
                hintStyle: TextStyle(color: Colors.grey[300]),
                prefixText: "Rp ",
                prefixStyle: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Colors.grey,
                ),
                border: InputBorder.none,
              ),
            ),
            const Divider(),

            const SizedBox(height: 25),

            // PILIH TENOR
            const Text(
              "Durasi Pinjaman (Bulan)",
              style: TextStyle(fontWeight: FontWeight.bold, color: Colors.grey),
            ),
            const SizedBox(height: 15),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: _tenorOptions.map((tenor) {
                bool isSelected = _selectedTenor == tenor;
                return GestureDetector(
                  onTap: () {
                    setState(() {
                      _selectedTenor = tenor;
                    });
                    _hitungSimulasi();
                  },
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 12,
                    ),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? const Color(0xFF0061F2)
                          : Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: isSelected
                            ? const Color(0xFF0061F2)
                            : Colors.grey.shade300,
                      ),
                      boxShadow: isSelected
                          ? [
                              BoxShadow(
                                color: Colors.blue.withOpacity(0.4),
                                blurRadius: 8,
                                offset: const Offset(0, 4),
                              ),
                            ]
                          : [],
                    ),
                    child: Text(
                      "$tenor Bln",
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: isSelected ? Colors.white : Colors.grey[700],
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),

            const SizedBox(height: 40),

            // KARTU SIMULASI (STRUK)
            if (_estimasiCicilan > 0)
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.05),
                      blurRadius: 20,
                      offset: const Offset(0, 5),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      "Simulasi Cicilan",
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                    const SizedBox(height: 20),
                    _buildRowDetail("Pokok Pinjaman", _amountController.text),
                    _buildRowDetail(
                      "Bunga (2% x $_selectedTenor)",
                      currency.format(_totalBunga),
                    ),
                    _buildRowDetail(
                      "Total Pengembalian",
                      currency.format(_totalBayar),
                      isBold: true,
                    ),
                    const Divider(height: 30),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          "Cicilan per Bulan",
                          style: TextStyle(color: Colors.grey),
                        ),
                        Text(
                          currency.format(_estimasiCicilan),
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 18,
                            color: Color(0xFF0061F2),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

            const SizedBox(height: 30),

            // TOMBOL SUBMIT
            SizedBox(
              width: double.infinity,
              height: 55,
              child: ElevatedButton(
                onPressed: _estimasiCicilan > 0 ? _ajukanPinjaman : null,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF0061F2),
                  foregroundColor: Colors.white,
                  disabledBackgroundColor: Colors.grey[300],
                  elevation: _estimasiCicilan > 0 ? 5 : 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(15),
                  ),
                ),
                child: const Text(
                  "AJUKAN SEKARANG",
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                ),
              ),
            ),

            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildRowDetail(String label, String value, {bool isBold = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: TextStyle(color: Colors.grey[600], fontSize: 13)),
          Text(
            value.contains("Rp") ? value : "Rp $value",
            style: TextStyle(
              fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
              fontSize: 14,
              color: isBold ? Colors.black : Colors.black87,
            ),
          ),
        ],
      ),
    );
  }
}
