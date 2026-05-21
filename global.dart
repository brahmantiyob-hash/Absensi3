class DataAbsensiGlobal {
  static bool sudahAbsenMasuk = false;
  static bool sudahAbsenPulang = false;
  static String waktuMasuk = '--:--';
  static String waktuPulang = '--:--';
  
  static List<Map<String, String>> logPresensiMhs = [];
  
  static List<Map<String, String>> dataRekapKampus = [
    {'nama': 'Ahmad Fauzi', 'nim': 'A11.2024.12001', 'waktu': '07:55 WIB', 'status': 'Hadir Sesi Pagi', 'tipe': 'MASUK'},
    {'nama': 'Siti Nurhaliza', 'nim': 'A11.2024.12099', 'waktu': '11:30 WIB', 'status': 'Selesai Sesi Pagi', 'tipe': 'PULANG'},
  ];

  static List<Map<String, String>> dataPerizinanCampus = [
    {
      'id': 'IZN-001',
      'nama': 'Rian Hidayat',
      'nim': 'A11.2024.12055',
      'jenis': 'Sakit',
      'keterangan': 'Demam tinggi berdarah, opname di RS.',
      'tanggal': '21/05/2026',
      'status': 'PENDING'
    }
  ];

  static int get totalHadirGlobal => 2 + (sudahAbsenMasuk ? 1 : 0);
}