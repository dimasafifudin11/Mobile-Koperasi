import 'package:flutter/material.dart';
import '../data/dummy_data.dart';

class UserRiwayat extends StatelessWidget {
  const UserRiwayat({super.key});

  @override
  Widget build(BuildContext context) {
    int myId = DummyData.currentUser!['id'];
    var mySimpanan = DummyData.simpanan
        .where((e) => e['id_user'] == myId)
        .toList();
    var myPinjaman = DummyData.pinjaman
        .where((e) => e['id_user'] == myId)
        .toList();

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text("Riwayat Transaksi"),
          bottom: const TabBar(
            tabs: [
              Tab(text: "Simpanan"),
              Tab(text: "Pinjaman"),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            ListView.builder(
              itemCount: mySimpanan.length,
              itemBuilder: (ctx, i) {
                var d = mySimpanan[i];
                return ListTile(
                  title: Text(d['jenis'].toString().toUpperCase()),
                  subtitle: Text(d['tanggal']),
                  trailing: Text(DummyData.formatRupiah(d['jumlah'])),
                );
              },
            ),
            ListView.builder(
              itemCount: myPinjaman.length,
              itemBuilder: (ctx, i) {
                var d = myPinjaman[i];
                Color color = d['status'] == 'disetujui'
                    ? Colors.green
                    : (d['status'] == 'ditolak' ? Colors.red : Colors.orange);
                return ListTile(
                  title: Text(
                    "Pinjaman: ${DummyData.formatRupiah(d['jumlah'])}",
                  ),
                  subtitle: Text("${d['tenor']} Bulan • ${d['tanggal']}"),
                  trailing: Text(
                    d['status'].toString().toUpperCase(),
                    style: TextStyle(color: color, fontWeight: FontWeight.bold),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
