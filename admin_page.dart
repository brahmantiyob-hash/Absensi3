import 'package:flutter/material.dart';
import '../global_data.dart';
import 'login_page.dart';

class AdminDashboardPage extends StatefulWidget {
  const AdminDashboardPage({super.key});

  @override
  State<AdminDashboardPage> createState() => _AdminDashboardPageState();
}

class _AdminDashboardPageState extends State<AdminDashboardPage> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  String _queryCari = ""; 
  String _filterStatusIzin = "SEMUA"; 

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF1F5F9),
      appBar: AppBar(
        elevation: 0,
        backgroundColor: const Color(0xFF0F172A),
        foregroundColor: Colors.white,
        title: const Text('Admin Central Control Panel', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
        actions: [
          IconButton(
            icon: const Icon(Icons.power_settings_new_rounded, color: Colors.redAccent),
            onPressed: () => Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => const LoginPage())),
          ),
          const SizedBox(width: 8),
        ],
        bottom: TabBar(
          controller: _tabController,
          labelColor: Colors.amberAccent,
          unselectedLabelColor: Colors.white70,
          indicatorColor: Colors.amber,
          tabs: const [
            Tab(icon: Icon(Icons.analytics_rounded), text: 'Monitor Presensi'),
            Tab(icon: Icon(Icons.mail_rounded), text: 'Validasi Perizinan'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildTabMonitorAbsen(),
          _buildTabValidasiIzin(),
        ],
      ),
    );
  }

  Widget _buildTabMonitorAbsen() {
    final dataDisaring = DataAbsensiGlobal.dataRekapKampus.where((element) {
      final nama = element['nama']!.toLowerCase();
      final nim = element['nim']!.toLowerCase();
      return nama.contains(_queryCari.toLowerCase()) || nim.contains(_queryCari.toLowerCase());
    }).toList();

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(child: _adminStatCard('Total Hadir Kampus', '${DataAbsensiGlobal.totalHadirGlobal} Mahasiswa', Icons.people_alt, Colors.blue)),
              const SizedBox(width: 10),
              Expanded(child: _adminStatCard('Terlambat Sesi Ini', '0 Data', Icons.running_with_errors_rounded, Colors.red)),
            ],
          ),
          const SizedBox(height: 20),
          TextField(
            onChanged: (val) => setState(() => _queryCari = val),
            decoration: InputDecoration(
              hintText: 'Cari nama mahasiswa atau NIM...',
              prefixIcon: const Icon(Icons.search, color: Colors.grey),
              filled: true,
              fillColor: Colors.white,
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
              contentPadding: const EdgeInsets.symmetric(vertical: 0)
            ),
          ),
          const SizedBox(height: 24),
          Row(
            children: const [
              Icon(Icons.analytics_rounded, color: Color(0xFF334155), size: 20),
              SizedBox(width: 8),
              Text('LIVE REKAPITULASI PRESENSI GLOBAL', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Color(0xFF334155))),
            ],
          ),
          const SizedBox(height: 12),
          dataDisaring.isEmpty
            ? _emptyWidget('Data mahasiswa tidak ditemukan.')
            : ListView.separated(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: dataDisaring.length,
                separatorBuilder: (context, index) => const SizedBox(height: 10),
                itemBuilder: (context, index) {
                  final item = dataDisaring[index];
                  final bool isMasuk = item['tipe'] == 'MASUK';
                  return Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14)),
                    child: Row(
                      children: [
                        CircleAvatar(
                          backgroundColor: isMasuk ? Colors.green.shade50 : Colors.orange.shade50,
                          child: Icon(isMasuk ? Icons.login_rounded : Icons.logout_rounded, color: isMasuk ? Colors.green : Colors.orange),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(item['nama']!, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                              Text('NIM: ${item['nim']}', style: const TextStyle(color: Colors.grey, fontSize: 12)),
                        ],
                      ),
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(item['waktu']!, style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF1E3A8A))),
                        Text(item['status']!, style: TextStyle(fontSize: 11, color: isMasuk ? Colors.green : Colors.blue, fontWeight: FontWeight.bold)),
                      ],
                    )
                  ],
                ),
              );
            },
          )
        ],
      ),
    );
  }

  Widget _buildTabValidasiIzin() {
    final suratDisaring = DataAbsensiGlobal.dataPerizinanKampus.where((element) {
      if (_filterStatusIzin == "SEMUA") return true;
      return element['status'] == _filterStatusIzin;
    }).toList();

    return Column(
      children: [
        Container(
          height: 50,
          color: Colors.white,
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            children: ["SEMUA", "PENDING", "DISETUJUI", "DITOLAK"].map((stts) {
              final bool aktif = _filterStatusIzin == stts;
              return Padding(
                padding: const EdgeInsets.only(right: 8),
                child: ChoiceChip(
                  label: Text(stts, style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: aktif ? Colors.white : Colors.black87)),
                  selected: aktif,
                  selectedColor: const Color(0xFF0F172A),
                  backgroundColor: const Color(0xFFF1F5F9),
                  onSelected: (bool selected) {
                    if (selected) setState(() => _filterStatusIzin = stts);
                  },
                ),
              );
            }).toList(),
          ),
        ),
        Expanded(
          child: suratDisaring.isEmpty
            ? Center(child: _emptyWidget('Tidak ada pengajuan dengan filter ini.'))
            : ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: suratDisaring.length,
                itemBuilder: (context, index) {
                  final surat = suratDisaring[index];
                  final status = surat['status']!;
                  return Card(
                    color: Colors.white,
                    elevation: 0,
                    margin: const EdgeInsets.only(bottom: 12),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // PERBAIKAN: spaceBetween & Penggantian warna Emerald
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                decoration: BoxDecoration(
                                  color: surat['jenis'] == 'Sakit' ? Colors.red.shade50 : Colors.blue.shade50,
                                  borderRadius: BorderRadius.circular(8)
                                ),
                                child: Text(surat['jenis']!.toUpperCase(), style: TextStyle(color: surat['jenis'] == 'Sakit' ? Colors.red : Colors.blue, fontWeight: FontWeight.bold, fontSize: 11)),
                              ),
                              Text(surat['tanggal']!, style: const TextStyle(fontSize: 12, color: Colors.grey)),
                            ],
                          ),
                          const SizedBox(height: 12),
                          Text(surat['nama']!, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                          Text('NIM: ${surat['nim']}', style: const TextStyle(color: Colors.grey, fontSize: 13)),
                          const Divider(height: 20),
                          const Text('Alasan Absen:', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.blueGrey)),
                          Text(surat['keterangan']!, style: const TextStyle(color: Color(0xFF334155), fontSize: 14)),
                          const SizedBox(height: 16),
                          status == 'PENDING'
                              ? Row(
                                  mainAxisAlignment: MainAxisAlignment.end,
                                  children: [
                                    OutlinedButton(
                                      onPressed: () => setState(() => surat['status'] = 'DITOLAK'),
                                      style: OutlinedButton.styleFrom(foregroundColor: Colors.red),
                                      child: const Text('Tolak'),
                                    ),
                                    const SizedBox(width: 8),
                                    ElevatedButton(
                                      onPressed: () => setState(() => surat['status'] = 'DISETUJUI'),
                                      style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF10B981), foregroundColor: Colors.white), // Menggunakan hex riil emerald
                                      child: const Text('Setujui / Approve'),
                                    )
                                  ],
                                )
                              : Container(
                                  width: double.infinity,
                                  padding: const EdgeInsets.all(10),
                                  decoration: BoxDecoration(
                                    color: status == 'DISETUJUI' ? Colors.green.shade50 : Colors.red.shade50,
                                    borderRadius: BorderRadius.circular(8)
                                  ),
                                  child: Text(
                                    'STATUS: BERKAS TELAH $status',
                                    textAlign: TextAlign.center,
                                    style: TextStyle(color: status == 'DISETUJUI' ? Colors.green : Colors.red, fontWeight: FontWeight.bold, fontSize: 12),
                                  ),
                                )
                        ],
                      ),
                    ),
                  );
                },
              ),
        ),
      ],
    );
  }

  Widget _adminStatCard(String jdl, String value, IconData ikon, Color warna) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(ikon, color: warna, size: 28),
          const SizedBox(height: 12),
          Text(jdl, style: const TextStyle(fontSize: 12, color: Colors.grey)),
          Text(value, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: Color(0xFF0F172A))),
        ],
      ),
    );
  }

  Widget _emptyWidget(String pesan) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 40, horizontal: 20),
      child: Center(child: Text(pesan, style: const TextStyle(color: Color(0xFF94A3B8), fontSize: 13))),
    );
  }
}