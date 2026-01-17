class MockDatabase {
  static String currentUserName = "Guest";
  static String currentUserId = "0000";
  static String currentUserEmail = "";

  static String get currentUserAvatar {
    String safeName = currentUserName.isEmpty ? "Guest" : currentUserName;
    return "https://ui-avatars.com/api/?name=${Uri.encodeComponent(safeName)}&background=e3f2fd&color=007bff&size=128&bold=true";
  }

  static double saldoPokok = 0;
  static double saldoWajib = 0;
  static double saldoSukarela = 0;

  static double get totalAset => saldoPokok + saldoWajib + saldoSukarela;

  static List<Map<String, dynamic>> users = [
    {
      'id': '0001',
      'nama': 'Muhammad Dimas Afifudin',
      'email': 'dimas@gmail.com',
      'password': '12345',
      'status': 'active',
      'saldo_pokok': 100000.0,
      'saldo_wajib': 50000.0,
      'saldo_sukarela': 500000.0,
    },
  ];

  static List<Map<String, dynamic>> loanRequests = [];

  static Map<String, dynamic>? activeLoan;

  static List<Map<String, dynamic>> mutasi = [
    {
      'tipe': 'masuk',
      'jenis': 'Sukarela',
      'nominal': 500000.0,
      'tanggal': '2026-01-10',
    },
    {
      'tipe': 'masuk',
      'jenis': 'Pokok',
      'nominal': 100000.0,
      'tanggal': '2026-01-01',
    },
  ];

  static void updateUserBalance(String userId, String jenis, double nominal) {
    for (var user in users) {
      if (user['id'] == userId) {
        if (jenis == 'Pokok') {
          user['saldo_pokok'] += nominal;
          user['status'] = 'active';
        } else if (jenis == 'Wajib') {
          user['saldo_wajib'] += nominal;
        } else {
          user['saldo_sukarela'] += nominal;
        }
        break;
      }
    }
  }
}
