import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../data/dummy_data.dart';

class UserAjukan extends StatefulWidget {
  const UserAjukan({super.key});

  @override
  State<UserAjukan> createState() => _UserAjukanState();
}

class _UserAjukanState extends State<UserAjukan> {
  final _jumlahController = TextEditingController();
  double _tenor = 6;

  void _submit() {
    if (_jumlahController.text.isEmpty) return;
    double jumlah = double.parse(_jumlahController.text);
    double bunga = 2.0;
    double totalBunga = jumlah * (bunga / 100) * _tenor;
    double totalBayar = jumlah + totalBunga;

    DummyData.pinjaman.insert(0, {
      "id": DateTime.now().millisecondsSinceEpoch,
      "id_user": DummyData.currentUser!['id'],
      "jumlah": jumlah,
      "bunga": bunga,
      "tenor": _tenor.toInt(),
      "total_bayar": totalBayar,
      "status": "pending",
      "tanggal": DateFormat('yyyy-MM-dd').format(DateTime.now()),
    });

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text("Berhasil"),
        content: const Text("Pengajuan dikirim. Menunggu admin."),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(ctx);
              Navigator.pop(context);
            },
            child: const Text("OK"),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Form Pengajuan"),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            TextField(
              controller: _jumlahController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: "Nominal (Rp)"),
            ),
            const SizedBox(height: 20),
            Text("Tenor: ${_tenor.toInt()} Bulan"),
            Slider(
              value: _tenor,
              min: 3,
              max: 24,
              divisions: 7,
              onChanged: (val) => setState(() => _tenor = val),
            ),
            ElevatedButton(onPressed: _submit, child: const Text("AJUKAN")),
          ],
        ),
      ),
    );
  }
}
