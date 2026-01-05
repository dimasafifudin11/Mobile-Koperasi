import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../data/dummy_data.dart';

class AdminAnggotaPage extends StatefulWidget {
  const AdminAnggotaPage({super.key});
  @override
  State<AdminAnggotaPage> createState() => _AdminAnggotaPageState();
}

class _AdminAnggotaPageState extends State<AdminAnggotaPage> {
  @override
  Widget build(BuildContext context) {
    var pendingUsers = DummyData.users
        .where((u) => u['role'] == 'anggota' && u['status'] == 'pending')
        .toList();

    return Scaffold(
      appBar: AppBar(title: const Text("Verifikasi Anggota")),
      body: pendingUsers.isEmpty
          ? const Center(child: Text("Tidak ada anggota baru"))
          : ListView.builder(
              itemCount: pendingUsers.length,
              itemBuilder: (ctx, i) {
                var u = pendingUsers[i];
                return ListTile(
                  title: Text(u['nama']),
                  subtitle: Text(u['email']),
                  trailing: ElevatedButton(
                    onPressed: () {
                      setState(() {
                        u['status'] = 'aktif';
                      });
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text("Anggota Diaktifkan")),
                      );
                    },
                    child: const Text("Aktifkan"),
                  ),
                );
              },
            ),
    );
  }
}

class AdminPinjamanPage extends StatefulWidget {
  const AdminPinjamanPage({super.key});
  @override
  State<AdminPinjamanPage> createState() => _AdminPinjamanPageState();
}

class _AdminPinjamanPageState extends State<AdminPinjamanPage> {
  @override
  Widget build(BuildContext context) {
    var pendingList = DummyData.pinjaman
        .where((p) => p['status'] == 'pending')
        .toList();

    return Scaffold(
      appBar: AppBar(title: const Text("Approval Pinjaman")),
      body: pendingList.isEmpty
          ? const Center(child: Text("Tidak ada pengajuan"))
          : ListView.builder(
              itemCount: pendingList.length,
              itemBuilder: (ctx, i) {
                var p = pendingList[i];
                var user = DummyData.users.firstWhere(
                  (u) => u['id'] == p['id_user'],
                );

                return Card(
                  margin: const EdgeInsets.all(10),
                  child: Column(
                    children: [
                      ListTile(
                        title: Text(user['nama']),
                        subtitle: Text(
                          "${DummyData.formatRupiah(p['jumlah'])} (Tenor: ${p['tenor']} Bln)",
                        ),
                      ),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          TextButton(
                            onPressed: () {
                              setState(() => p['status'] = 'ditolak');
                            },
                            child: const Text(
                              "Tolak",
                              style: TextStyle(color: Colors.red),
                            ),
                          ),
                          TextButton(
                            onPressed: () {
                              setState(() => p['status'] = 'disetujui');
                            },
                            child: const Text(
                              "Setujui",
                              style: TextStyle(color: Colors.green),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                );
              },
            ),
    );
  }
}

class AdminSimpananPage extends StatefulWidget {
  const AdminSimpananPage({super.key});
  @override
  State<AdminSimpananPage> createState() => _AdminSimpananPageState();
}

class _AdminSimpananPageState extends State<AdminSimpananPage> {
  int? selectedUserId;
  String jenis = 'pokok';
  final _jumlahController = TextEditingController();

  void _simpan() {
    if (selectedUserId == null || _jumlahController.text.isEmpty) return;

    DummyData.simpanan.add({
      "id_user": selectedUserId,
      "jenis": jenis,
      "jumlah": double.parse(_jumlahController.text),
      "tanggal": DateFormat('yyyy-MM-dd').format(DateTime.now()),
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Simpanan Berhasil Ditambahkan")),
    );
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    var activeUsers = DummyData.users
        .where((u) => u['role'] == 'anggota' && u['status'] == 'aktif')
        .toList();

    return Scaffold(
      appBar: AppBar(title: const Text("Input Simpanan")),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            DropdownButtonFormField(
              hint: const Text("Pilih Anggota"),
              items: activeUsers.map((u) {
                return DropdownMenuItem(value: u['id'], child: Text(u['nama']));
              }).toList(),
              onChanged: (val) => setState(() => selectedUserId = val as int),
            ),
            const SizedBox(height: 15),
            DropdownButtonFormField(
              value: jenis,
              items: const [
                DropdownMenuItem(value: "pokok", child: Text("Simpanan Pokok")),
                DropdownMenuItem(value: "wajib", child: Text("Simpanan Wajib")),
                DropdownMenuItem(
                  value: "sukarela",
                  child: Text("Simpanan Sukarela"),
                ),
              ],
              onChanged: (val) => setState(() => jenis = val as String),
            ),
            const SizedBox(height: 15),
            TextField(
              controller: _jumlahController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: "Jumlah (Rp)"),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: _simpan,
              child: const Text("SIMPAN DANA"),
            ),
          ],
        ),
      ),
    );
  }
}
