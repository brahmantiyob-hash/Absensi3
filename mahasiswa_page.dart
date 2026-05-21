import 'package:flutter/material.dart';
import '../global_data.dart';
import 'login_page.dart';

class MahasiswaDashboardPage extends StatefulWidget {
  final String username;
  final String nim;
  const MahasiswaDashboardPage({super.key, required this.username, required this.nim});

  @override
  State<MahasiswaDashboardPage> createState() => _MahasiswaDashboardPageState();
}

class _MahasiswaDashboardPageState extends State<MahasiswaDashboardPage> {
  bool _isLoadingAbsen = false; 

  void _konfirmasiAbsensi(bool isMasuk) {
    if (isMasuk && DataAbsensiGlobal.sudahAbsenMasuk) return;
    if (!isMasuk && (!DataAbsensiGlobal.sudahAbsenMasuk || DataAbsensiGlobal.sudahAbsenPulang)) return;

    final sekarang = DateTime.now();
    final jamSekarang = "${sekarang.hour.toString().padLeft(2, '0')}:${sekarang.minute.toString().padLeft(2, '0')} WIB";
    final tanggalSekarang = "${sekarang.day}/${sekarang.month}/${sekarang.year}";

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(isMasuk ? 'Konfirmasi Clock In' : 'Konfirmasi Clock Out', style: const TextStyle(fontWeight: FontWeight.bold)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: const [
                Icon(Icons.location_on_rounded, color: Colors.blue, size: 20),
                SizedBox(width: 6),
                Text('Geofencing Kampus: Aktif', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.blue, fontSize: 13)),
              ],
            ),
            const SizedBox(height: 12),
            Text('Apakah anda ingin melakukan ${isMasuk ? 'Clock In' : 'Clock Out'} pada jam $jamSekarang?'),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Batal')),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(context);
              
              setState(() => _isLoadingAbsen = true);
              await Future.delayed(const Duration(seconds: 1)); 

              setState(() {
                _isLoadingAbsen = false;
                if (isMasuk) {
                  DataAbsensiGlobal.sudahAbsenMasuk = true;
                  DataAbsensiGlobal.waktuMasuk = jamSekarang;
                  
                  DataAbsensiGlobal.logPresensiMhs.insert(0, {
                    'tipe': 'CLOCK IN',
                    'waktu': jamSekarang,
                    'tanggal': tanggalSekarang,
                    'status': 'Sukses',
                  });

                  DataAbsensiGlobal.dataRekapKampus.insert(0, {
                    'nama': widget.username,
                    'nim': widget.nim,
                    'waktu': jamSekarang,
                    'status': 'Hadir Tepat Waktu',
                    'tipe': 'MASUK'
                  });
                } else {
                  DataAbsensiGlobal.sudahAbsenPulang = true;
                  DataAbsensiGlobal.waktuPulang = jamSekarang;
                  
                  DataAbsensiGlobal.logPresensiMhs.insert(0, {
                    'tipe': 'CLOCK OUT',
                    'waktu': jamSekarang,
                    'tanggal': tanggalSekarang,
                    'status': 'Selesai Sesi Kelas',
                  });

                  DataAbsensiGlobal.dataRekapKampus.insert(0, {
                    'nama': widget.username,
                    'nim': widget.nim,
                    'waktu': jamSekarang,
                    'status': 'Selesai Sesi Kelas',
                    'tipe': 'PULANG'
                  });
                }
              });
              _notifSukses('Presensi berhasil disimpan ke cloud server akademik!');
            },
            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF1E3A8A), foregroundColor: Colors.white),
            child: const Text('Simpan'),
          )
        ],
      ),
    );
  }

  void _bukaFormIzin() {
    String jenisTerpilih = 'Sakit';
    final alasanController = TextEditingController();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (context) => StatefulBuilder(
        builder: (context, setModalState) => Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom,
            left: 24, right: 24, top: 24
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Form Pengajuan Perizinan / Sakit', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 16),
              Row(
                children: [
                  Radio<String>(value: 'Sakit', groupValue: jenisTerpilih, onChanged: (val) => setModalState(() => jenisTerpilih = val!)),
                  const Text('Sakit'),
                  const SizedBox(width: 20),
                  Radio<String>(value: 'Izin', groupValue: jenisTerpilih, onChanged: (val) => setModalState(() => jenisTerpilih = val!)),
                  const Text('Izin Acara/Lainnya'),
                ],
              ),
              const SizedBox(height: 12),
              TextField(
                controller: alasanController,
                maxLines: 3,
                decoration: InputDecoration(
                  hintText: 'Tulis keterangan detail di sini...',
                  filled: true,
                  fillColor: const Color(0xFFF1F5F9),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                ),
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton(
                  onPressed: () {
                    if (alasanController.text.trim().isEmpty) return;
                    
                    final skrg = DateTime.now();
                    final tglStr = "${skrg.day}/${skrg.month}/${skrg.year}";
                    final customId = 'IZN-${skrg.millisecondsSinceEpoch.toString().substring(8)}';

                    setState(() {
                      DataAbsensiGlobal.dataPerizinanKampus.insert(0, {
                        'id': customId,
                        'nama': widget.username,
                        'nim': widget.nim,
                        'jenis': jenisTerpilih,
                        'keterangan': alasanController.text,
                        'tanggal': tglStr,
                        'status': 'PENDING'
                      });

                      DataAbsensiGlobal.logPresensiMhs.insert(0, {
                        'id_izin': customId, 
                        'tipe': jenisTerpilih.toUpperCase(),
                        'waktu': '--:--',
                        'tanggal': tglStr,
                        'status': 'PENDING',
                      });
                    });

                    Navigator.pop(context);
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Surat izin terkirim ke portal admin!'), backgroundColor: Colors.indigo)
                    );
                  },
                  style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF1E3A8A), foregroundColor: Colors.white),
                  child: const Text('Kirim Surat Izin', style: TextStyle(fontWeight: FontWeight.bold)),
                ),
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }

  void _notifSukses(String pesan) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.verified_user_rounded, color: Colors.green, size: 64),
            const SizedBox(height: 16),
            const Text('Validasi Sukses', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Text(pesan, textAlign: TextAlign.center, style: const TextStyle(color: Color(0xFF64748B))),
            const SizedBox(height: 16),
            TextButton(onPressed: () => Navigator.pop(context), child: const Text('OK')),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        elevation: 0,
        backgroundColor: const Color(0xFF1E3A8A),
        foregroundColor: Colors.white,
        title: const Text('Portal Presensi Mahasiswa', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
        actions: [
          IconButton(icon: const Icon(Icons.assignment_turned_in_rounded, color: Colors.amberAccent), onPressed: _bukaFormIzin),
          IconButton(
            icon: const Icon(Icons.logout_rounded, color: Color(0xFFFECDD3)),
            onPressed: () => Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => const LoginPage())),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: _isLoadingAbsen 
        ? const Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [CircularProgressIndicator(color: Color(0xFF1E3A8A)), SizedBox(height: 16), Text('Mengamankan lokasi & mengirim data...', style: TextStyle(color: Colors.grey))]))
        : Column(
            children: [
              Container(
                width: double.infinity,
                padding: const EdgeInsets.fromLTRB(24, 8, 24, 28),
                decoration: const BoxDecoration(color: Color(0xFF1E3A8A), borderRadius: BorderRadius.only(bottomLeft: Radius.circular(24), bottomRight: Radius.circular(24))),
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 28,
                      backgroundColor: Colors.white.withOpacity(0.2),
                      child: Text(widget.username.isEmpty ? 'M' : widget.username[0].toUpperCase(), style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(widget.username, style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
                          Text('NIM: ${widget.nim} | Status: Mahasiswa Aktif', style: const TextStyle(color: Color(0xFF93C5FD), fontSize: 13)),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(20.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        children: [
                          Expanded(child: _summaryCard('Clock In', DataAbsensiGlobal.waktuMasuk, Icons.fingerprint_rounded, Colors.green)),
                          const SizedBox(width: 12),
                          Expanded(child: _summaryCard('Clock Out', DataAbsensiGlobal.waktuPulang, Icons.logout_rounded, Colors.orange)),
                        ],
                      ),
                      const SizedBox(height: 20),
                      Container(
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20)),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('KETUK AKSI KEHADIRAN HARI INI', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Color(0xFF64748B))),
                            const SizedBox(height: 16),
                            Row(
                              children: [
                                // TOMBOL CLOCK IN
                                Expanded(
                                  child: InkWell(
                                    onTap: () => _konfirmasiAbsensi(true),
                                    borderRadius: BorderRadius.circular(14),
                                    child: Ink(
                                      padding: const EdgeInsets.symmetric(vertical: 16),
                                      decoration: BoxDecoration(color: DataAbsensiGlobal.sudahAbsenMasuk ? const Color(0xFFE2E8F0) : const Color(0xFF10B981), borderRadius: BorderRadius.circular(14)),
                                      child: Column(
                                        children: [
                                          Icon(Icons.fingerprint_rounded, color: DataAbsensiGlobal.sudahAbsenMasuk ? Colors.grey : Colors.white, size: 32),
                                          const SizedBox(height: 6),
                                          Text(DataAbsensiGlobal.sudahAbsenMasuk ? 'LOCKED IN' : 'CLOCK IN', style: TextStyle(color: DataAbsensiGlobal.sudahAbsenMasuk ? Colors.grey : Colors.white, fontWeight: FontWeight.bold, fontSize: 12))
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                // TOMBOL CLOCK OUT
                                Expanded(
                                  child: InkWell(
                                    onTap: () => _konfirmasiAbsensi(false),
                                    borderRadius: BorderRadius.circular(14),
                                    child: Ink(
                                      padding: const EdgeInsets.symmetric(vertical: 16),
                                      decoration: BoxDecoration(color: (!DataAbsensiGlobal.sudahAbsenMasuk || DataAbsensiGlobal.sudahAbsenPulang) ? const Color(0xFFE2E8F0) : const Color(0xFFEF4444), borderRadius: BorderRadius.circular(14)),
                                      child: Column(
                                        children: [
                                          Icon(Icons.logout_rounded, color: (!DataAbsensiGlobal.sudahAbsenMasuk || DataAbsensiGlobal.sudahAbsenPulang) ? Colors.grey : Colors.white, size: 32),
                                          const SizedBox(height: 6),
                                          Text(DataAbsensiGlobal.sudahAbsenPulang ? 'LOCKED OUT' : 'CLOCK OUT', style: TextStyle(color: (!DataAbsensiGlobal.sudahAbsenMasuk || DataAbsensiGlobal.sudahAbsenPulang) ? Colors.grey : Colors.white, fontWeight: FontWeight.bold, fontSize: 12))
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 24),
                      Row(
                        children: const [
                          Icon(Icons.history, color: Color(0xFF475569), size: 20),
                          SizedBox(width: 8),
                          Text('LOG PRESENSI & PERIZINAN MANDIRI', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Color(0xFF475569))),
                        ],
                      ),
                      const SizedBox(height: 12),
                      DataAbsensiGlobal.logPresensiMhs.isEmpty
                          ? _emptyWidget('Belum ada log aktivitas Clock In/Out hari ini.')
                          : _buildListViewLog(DataAbsensiGlobal.logPresensiMhs),
                    ],
                  ),
                ),
              )
            ],
          ),
    );
  }

  Widget _summaryCard(String jdl, String wkt, IconData ikon, Color warna) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16)),
      child: Row(
        children: [
          Icon(ikon, color: warna, size: 24),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(jdl, style: const TextStyle(fontSize: 12, color: Color(0xFF64748B))),
              Text(wkt, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
            ],
          )
        ],
      ),
    );
  }

  Widget _emptyWidget(String pesan) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 40, horizontal: 20),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16)),
      child: Center(child: Text(pesan, style: const TextStyle(color: Color(0xFF94A3B8), fontSize: 13))),
    );
  }

  Widget _buildListViewLog(List<Map<String, String>> logList) {
    return ListView.separated(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: logList.length,
      separatorBuilder: (context, index) => const SizedBox(height: 10),
      itemBuilder: (context, index) {
        final log = logList[index];
        final tipe = log['tipe']!;
        final bool isClockIn = tipe == 'CLOCK IN';
        final bool isIzin = tipe == 'SAKIT' || tipe == 'IZIN';

        String statusRiil = log['status']!;
        if (isIzin && log.containsKey('id_izin')) {
          final pencarianIzin = DataAbsensiGlobal.dataPerizinanKampus.firstWhere(
            (element) => element['id'] == log['id_izin'], 
            orElse: () => {'status': 'PENDING'}
          );
          statusRiil = pencarianIzin['status']!;
        }
        
        Color warnaStatus = Colors.green;
        if (statusRiil == 'PENDING') warnaStatus = Colors.orange;
        if (statusRiil == 'DITOLAK') warnaStatus = Colors.red;

        return Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14)),
          child: Row(
            children: [
              CircleAvatar(
                backgroundColor: isIzin ? Colors.amber.shade50 : (isClockIn ? const Color(0xFFE0F2FE) : const Color(0xFFFEE2E2)),
                child: Icon(isIzin ? Icons.mail_outline_rounded : (isClockIn ? Icons.fingerprint_rounded : Icons.logout_rounded), color: isIzin ? Colors.amber.shade900 : (isClockIn ? Colors.blue : Colors.red)),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(tipe, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                    Text(log['tanggal']!, style: const TextStyle(color: Colors.grey, fontSize: 12)),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(log['waktu']!, style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF1E3A8A))),
                  Text(statusRiil, style: TextStyle(fontSize: 11, color: warnaStatus, fontWeight: FontWeight.w700)),
                ],
              )
            ],
          ),
        );
      },
    );
  }
}