import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../data/mock_database.dart';

class VerifikasiPinjamanScreen extends StatefulWidget {
  const VerifikasiPinjamanScreen({super.key});

  @override
  State<VerifikasiPinjamanScreen> createState() =>
      _VerifikasiPinjamanScreenState();
}

class _VerifikasiPinjamanScreenState extends State<VerifikasiPinjamanScreen> {
  final currency = NumberFormat.currency(
    locale: 'id_ID',
    symbol: 'Rp ',
    decimalDigits: 0,
  );

  void _prosesVerifikasi(Map<String, dynamic> request, bool isApproved) {
    setState(() {
      // 1. Update Status di List Request
      request['status'] = isApproved ? 'disetujui' : 'ditolak';

      // 2. Jika Disetujui, Masukkan ke Active Loan User (Simulasi)
      if (isApproved) {
        // Cari user yang request
        var userIndex = MockDatabase.users.indexWhere(
          (u) => u['id'] == request['user_id'],
        );
        if (userIndex != -1) {
          // Set Active Loan (Hanya simulasi logic)
          MockDatabase.activeLoan = {
            'status': 'disetujui',
            'jumlah': request['jumlah'],
            'tenor': request['tenor'],
            'sudah_bayar_bulan': 0,
            'total_harus_bayar':
                request['jumlah'] +
                (request['jumlah'] * 0.02 * request['tenor']), // Bunga 2%
          };
        }
      }
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(isApproved ? "Pengajuan DISETUJUI" : "Pengajuan DITOLAK"),
        backgroundColor: isApproved ? Colors.green : Colors.red,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Filter hanya yang statusnya PENDING
    final pendingList = MockDatabase.loanRequests
        .where((l) => l['status'] == 'pending')
        .toList();

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        title: Row(
          children: [
            const Text(
              "Verifikasi",
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
            ),
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(
                color: Colors.red[50],
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                "${pendingList.length}",
                style: const TextStyle(
                  color: Colors.red,
                  fontWeight: FontWeight.bold,
                  fontSize: 12,
                ),
              ),
            ),
          ],
        ),
        centerTitle: true,
        backgroundColor: Colors.white,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
      ),
      body: pendingList.isEmpty
          ? _buildEmptyState()
          : ListView.builder(
              padding: const EdgeInsets.all(20),
              itemCount: pendingList.length,
              itemBuilder: (context, index) {
                final item = pendingList[index];
                return _buildRequestCard(item);
              },
            ),
    );
  }

  // WIDGET KARTU REQUEST
  Widget _buildRequestCard(Map<String, dynamic> item) {
    // Hitung Estimasi Cicilan per Bulan (Flat)
    double pokok = item['jumlah'];
    int tenor = item['tenor'];
    double bunga = pokok * 0.02; // Asumsi bunga 2%
    double cicilan = (pokok / tenor) + bunga;

    return Container(
      margin: const EdgeInsets.only(bottom: 20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 15,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        children: [
          // HEADER KARTU
          Padding(
            padding: const EdgeInsets.all(20),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 20,
                  backgroundColor: Colors.blue[50],
                  child: Text(
                    item['nama'][0],
                    style: const TextStyle(
                      color: Colors.blue,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item['nama'],
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 15,
                        ),
                      ),
                      Text(
                        "ID: ${item['user_id']} • ${item['tanggal']}",
                        style: TextStyle(fontSize: 11, color: Colors.grey[500]),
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
                    color: Colors.orange[50],
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Text(
                    "PENDING",
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                      color: Colors.orange,
                    ),
                  ),
                ),
              ],
            ),
          ),

          const Divider(height: 1, color: Color(0xFFF0F0F0)),

          // BODY KARTU (NOMINAL)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 25, horizontal: 20),
            child: Column(
              children: [
                const Text(
                  "Total Pengajuan",
                  style: TextStyle(color: Colors.grey, fontSize: 12),
                ),
                const SizedBox(height: 5),
                Text(
                  currency.format(item['jumlah']),
                  style: const TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF2C3E50),
                  ),
                ),
                const SizedBox(height: 20),

                // DETAIL GRID
                Container(
                  padding: const EdgeInsets.all(15),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF8F9FA),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      _buildDetailItem("Tenor", "${item['tenor']} Bulan"),
                      Container(width: 1, height: 30, color: Colors.grey[300]),
                      _buildDetailItem("Bunga", "2% Flat"),
                      Container(width: 1, height: 30, color: Colors.grey[300]),
                      _buildDetailItem(
                        "Cicilan/Bln",
                        currency.format(cicilan).replaceAll(",00", ""),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // FOOTER BUTTONS
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
            child: Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => _prosesVerifikasi(item, false),
                    icon: const Icon(Icons.close, size: 18),
                    label: const Text("Tolak"),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.red,
                      side: const BorderSide(color: Colors.red),
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 15),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () => _prosesVerifikasi(item, true),
                    icon: const Icon(Icons.check, size: 18),
                    label: const Text("SETUJUI"),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                      elevation: 0,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailItem(String label, String value) {
    return Column(
      children: [
        Text(label, style: TextStyle(fontSize: 10, color: Colors.grey[600])),
        const SizedBox(height: 2),
        Text(
          value,
          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.bold,
            color: Colors.black87,
          ),
        ),
      ],
    );
  }

  // TAMPILAN KOSONG (DONE)
  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(30),
            decoration: BoxDecoration(
              color: Colors.green[50],
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.check_circle_outline,
              size: 80,
              color: Colors.green[300],
            ),
          ),
          const SizedBox(height: 20),
          const Text(
            "Semua Bersih!",
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Color(0xFF2C3E50),
            ),
          ),
          const SizedBox(height: 10),
          const Text(
            "Tidak ada pengajuan pinjaman\nyang perlu diverifikasi saat ini.",
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.grey),
          ),
        ],
      ),
    );
  }
}
