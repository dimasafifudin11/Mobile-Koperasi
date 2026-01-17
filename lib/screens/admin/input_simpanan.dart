import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../data/mock_database.dart';

class InputSimpananScreen extends StatefulWidget {
  const InputSimpananScreen({super.key});

  @override
  State<InputSimpananScreen> createState() => _InputSimpananScreenState();
}

class _InputSimpananScreenState extends State<InputSimpananScreen> {
  final _amountController = TextEditingController();
  final currency = NumberFormat.currency(
    locale: 'id_ID',
    symbol: 'Rp ',
    decimalDigits: 0,
  );

  String? _selectedUserId;
  String _selectedType = "Sukarela";

  @override
  void initState() {
    super.initState();
    _amountController.text = "";
  }

  void _pilihTipe(String tipe) {
    setState(() {
      _selectedType = tipe;
      if (tipe == 'Pokok') {
        _amountController.text = "100000";
      } else if (tipe == 'Wajib') {
        _amountController.text = "20000";
      } else {
        _amountController.clear();
      }
    });
  }

  void _prosesSimpan() {
    // 1. Tutup Keyboard dulu biar gak error layout
    FocusScope.of(context).unfocus();

    if (_selectedUserId == null || _amountController.text.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("Mohon lengkapi data")));
      return;
    }

    double nominal = double.parse(
      _amountController.text.replaceAll(RegExp(r'[^0-9]'), ''),
    );

    // 2. Update Database
    setState(() {
      MockDatabase.updateUserBalance(_selectedUserId!, _selectedType, nominal);
    });

    // 3. Tampilkan Dialog
    showDialog(
      context: context,
      barrierDismissible: false, // User gak bisa klik luar untuk tutup
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.check_circle, color: Colors.green, size: 60),
            const SizedBox(height: 20),
            const Text(
              "Transaksi Berhasil!",
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
            ),
            const SizedBox(height: 10),
            Text(
              "Simpanan $_selectedType sebesar\n${currency.format(nominal)}",
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  Navigator.pop(context); // Tutup Dialog
                  Navigator.pop(
                    context,
                  ); // Tutup Screen Input (Balik ke Dashboard)
                },
                child: const Text("Selesai"),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        title: const Text(
          "Input Setoran",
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
            const Text(
              "Pilih Anggota",
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 14,
                color: Colors.grey,
              ),
            ),
            const SizedBox(height: 10),
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: Colors.grey.shade200),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.03),
                    blurRadius: 10,
                  ),
                ],
              ),
              padding: const EdgeInsets.symmetric(horizontal: 15),
              child: DropdownButtonHideUnderline(
                child: DropdownButton<String>(
                  isExpanded: true,
                  hint: const Text("Cari Nama Anggota..."),
                  value: _selectedUserId,
                  icon: const Icon(Icons.search, color: Colors.blue),
                  items: MockDatabase.users.map((user) {
                    return DropdownMenuItem(
                      value: user['id'] as String,
                      child: Row(
                        children: [
                          CircleAvatar(
                            radius: 12,
                            backgroundColor: Colors.blue[100],
                            child: Text(
                              user['nama'].isNotEmpty ? user['nama'][0] : "?",
                              style: const TextStyle(
                                fontSize: 10,
                                color: Colors.blue,
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                user['nama'],
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 14,
                                ),
                              ),
                              Text(
                                user['status'],
                                style: TextStyle(
                                  fontSize: 10,
                                  color: user['status'] == 'active'
                                      ? Colors.green
                                      : Colors.orange,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    );
                  }).toList(),
                  onChanged: (val) => setState(() => _selectedUserId = val),
                ),
              ),
            ),

            const SizedBox(height: 25),

            const Text(
              "Jenis Simpanan",
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 14,
                color: Colors.grey,
              ),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: _buildTypeCard("Pokok", Icons.lock, Colors.blue),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _buildTypeCard(
                    "Wajib",
                    Icons.calendar_month,
                    Colors.purple,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _buildTypeCard(
                    "Sukarela",
                    Icons.account_balance_wallet,
                    Colors.green,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 25),

            const Text(
              "Nominal Setoran",
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 14,
                color: Colors.grey,
              ),
            ),
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 30),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: Colors.grey.shade200),
              ),
              child: Column(
                children: [
                  TextField(
                    controller: _amountController,
                    keyboardType: TextInputType.number,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 32,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF2C3E50),
                    ),
                    decoration: InputDecoration(
                      hintText: "Rp 0",
                      hintStyle: TextStyle(color: Colors.grey[300]),
                      border: InputBorder.none,
                      prefixText: "Rp ",
                      prefixStyle: const TextStyle(
                        fontSize: 32,
                        fontWeight: FontWeight.bold,
                        color: Colors.black,
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.grey[100],
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      "Masuk ke Simpanan $_selectedType",
                      style: TextStyle(color: Colors.grey[600], fontSize: 12),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 40),

            SizedBox(
              width: double.infinity,
              height: 55,
              child: ElevatedButton(
                onPressed: _prosesSimpan,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF0061F2),
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  elevation: 5,
                  shadowColor: const Color(0xFF0061F2).withOpacity(0.4),
                ),
                child: const Text(
                  "PROSES TRANSAKSI",
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTypeCard(String label, IconData icon, Color color) {
    bool isSelected = _selectedType == label;
    return GestureDetector(
      onTap: () => _pilihTipe(label),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(vertical: 15),
        decoration: BoxDecoration(
          color: isSelected ? color : Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isSelected ? color : Colors.grey.shade200,
            width: 2,
          ),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: color.withOpacity(0.4),
                    blurRadius: 8,
                    offset: const Offset(0, 4),
                  ),
                ]
              : [],
        ),
        child: Column(
          children: [
            Icon(icon, color: isSelected ? Colors.white : color, size: 24),
            const SizedBox(height: 5),
            Text(
              label,
              style: TextStyle(
                color: isSelected ? Colors.white : Colors.grey[700],
                fontWeight: FontWeight.bold,
                fontSize: 12,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
