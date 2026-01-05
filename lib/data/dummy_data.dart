import 'package:intl/intl.dart';

class DummyData {
  static Map<String, dynamic>? currentUser;

  static List<Map<String, dynamic>> users = [
    {
      "id": 1,
      "nama": "Super Admin",
      "email": "admin@koperasi.com",
      "pass": "admin123",
      "role": "admin",
      "status": "aktif",
      "hp": "08123456789",
      "alamat": "Kantor Pusat",
    },
    {
      "id": 2,
      "nama": "User Contoh",
      "email": "user@koperasi.com",
      "pass": "user123",
      "role": "anggota",
      "status": "aktif",
      "hp": "08567890123",
      "alamat": "Surabaya",
    },
  ];

  static List<Map<String, dynamic>> simpanan = [
    {
      "id_user": 2,
      "jenis": "pokok",
      "jumlah": 1000000,
      "tanggal": "2024-01-01",
    },
    {"id_user": 2, "jenis": "wajib", "jumlah": 50000, "tanggal": "2024-02-01"},
  ];

  static List<Map<String, dynamic>> pinjaman = [
    {
      "id": 101,
      "id_user": 2,
      "jumlah": 5000000,
      "bunga": 2.0,
      "tenor": 12,
      "total_bayar": 6200000,
      "status": "pending",
      "tanggal": "2024-10-10",
    },
  ];

  static void registerUser(
    String nama,
    String email,
    String pass,
    String hp,
    String alamat,
  ) {
    int newId = users.length + 1;
    users.add({
      "id": newId,
      "nama": nama,
      "email": email,
      "pass": pass,
      "role": "anggota",
      "status": "pending",
      "hp": hp,
      "alamat": alamat,
    });
  }

  static double hitungSaldo(int userId) {
    double total = 0;
    for (var s in simpanan) {
      if (s['id_user'] == userId) {
        total += (s['jumlah'] as num).toDouble();
      }
    }
    return total;
  }

  static double hitungHutang(int userId) {
    double total = 0;
    for (var p in pinjaman) {
      if (p['id_user'] == userId && p['status'] == 'disetujui') {
        total += (p['total_bayar'] as num).toDouble();
      }
    }
    return total;
  }

  static int countPendingUsers() {
    return users
        .where((u) => u['role'] == 'anggota' && u['status'] == 'pending')
        .length;
  }

  static int countPendingPinjaman() {
    return pinjaman.where((p) => p['status'] == 'pending').length;
  }

  static String formatRupiah(num number) {
    return NumberFormat.currency(
      locale: 'id',
      symbol: 'Rp ',
      decimalDigits: 0,
    ).format(number);
  }
}
