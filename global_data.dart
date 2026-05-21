class DataAbsensiGlobal {
  // Status Absen Mahasiswa
  static bool sudahAbsenMasuk = false;
  static bool sudahAbsenPulang = false;
  static String waktuMasuk = '--:--';
  static String waktuPulang = '--:--';

  // Log milik Mahasiswa Mandiri
  static List<Map<String, String>> logPresensiMhs = [];

  // Data Rekapitulasi untuk Admin
  static List<Map<String, String>> dataRekapKampus = [];
  static List<Map<String, String>> dataPerizinanKampus = [];

  // Counter
  static int get totalHadirGlobal => dataRekapKampus.where((element) => element['tipe'] == 'MASUK').length;
}