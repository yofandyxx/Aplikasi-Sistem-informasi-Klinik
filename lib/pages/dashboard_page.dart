import 'package:flutter/material.dart';
import '../services/api_service.dart';
import 'dokter_page.dart';
import 'pasien_page.dart';
import 'pemeriksaan_page.dart' as pm;
import 'riwayat_pasien_page.dart';

class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key});
  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  int totalDokter = 0;
  int totalPasien = 0;
  int totalPemeriksaan = 0;
  bool isLoading = true;
  Future<void> loadStatistik() async {
    setState(() => isLoading = true);
    try {
      totalDokter = (await ApiService.getDokter()).length;
      totalPasien = (await ApiService.getPasien()).length;
      totalPemeriksaan = (await ApiService.getPemeriksaan()).length;
    } catch (e) {
      debugPrint(e.toString());
    }
    if (!mounted) return;
    setState(() => isLoading = false);
  }

  @override
  void initState() {
    super.initState();
    loadStatistik();
  }

  String getTanggal() {
    final now = DateTime.now();
    return "${now.day}/${now.month}/${now.year}";
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    final isTablet = width > 700;
    return Scaffold(
      backgroundColor: Colors.grey.shade100,
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: loadStatistik,
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 25),

                    /// HEADER
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(24),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(25),
                        gradient: const LinearGradient(
                          colors: [Colors.blue, Colors.indigo],
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Container(
                                width: 54,
                                height: 54,
                                padding: const EdgeInsets.all(4),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: ClipRRect(
                                  borderRadius: BorderRadius.circular(8),
                                  child: Image.asset(
                                    "assets/logo/logo.jpg",
                                    fit: BoxFit.cover,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 12),
                              const Text(
                                "Sistem Klinik",
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 24,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          Text(
                            "Tanggal : ${getTanggal()}",
                            style: const TextStyle(color: Colors.white70),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),

                    /// STAT
                    GridView.count(
                      crossAxisCount: isTablet ? 3 : 1,
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      mainAxisSpacing: 12,
                      crossAxisSpacing: 12,
                      childAspectRatio: isTablet ? 2.5 : 3,
                      children: [
                        statCard(
                          "Dokter",
                          totalDokter.toString(),
                          Icons.medical_services,
                          Colors.blue,
                        ),
                        statCard(
                          "Pasien",
                          totalPasien.toString(),
                          Icons.people,
                          Colors.green,
                        ),
                        statCard(
                          "Pemeriksaan",
                          totalPemeriksaan.toString(),
                          Icons.assignment,
                          Colors.orange,
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),

                    /// MENU
                    GridView.count(
                      crossAxisCount: isTablet ? 4 : 2,
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      crossAxisSpacing: 15,
                      mainAxisSpacing: 15,
                      children: [
                        menuCard(
                          "Dokter",
                          Icons.medical_services,
                          Colors.blue,
                          const DokterPage(),
                        ),
                        menuCard(
                          "Pasien",
                          Icons.people,
                          Colors.green,
                          const PasienPage(),
                        ),
                        menuCard(
                          "Pemeriksaan",
                          Icons.assignment,
                          Colors.orange,
                          const pm.PemeriksaanPage(),
                        ),
                        menuCard(
                          "Riwayat",
                          Icons.history,
                          Colors.purple,
                          const RiwayatPasienPage(),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
    );
  }

  Widget statCard(String title, String value, IconData icon, Color color) {
    return Card(
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: color.withValues(alpha: 0.2),
          child: Icon(icon, color: color),
        ),
        title: Text(title),
        subtitle: Text(
          value,
          style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
        ),
      ),
    );
  }

  Widget menuCard(String title, IconData icon, Color color, Widget page) {
    return InkWell(
      onTap: () async {
        await Navigator.push(context, MaterialPageRoute(builder: (_) => page));
        loadStatistik();
      },
      child: Card(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 40, color: color),
            const SizedBox(height: 10),
            Text(title),
          ],
        ),
      ),
    );
  }
}
