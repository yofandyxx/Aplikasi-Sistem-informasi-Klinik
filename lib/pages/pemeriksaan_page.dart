import 'package:flutter/material.dart';
import '../models/pemeriksaan_model.dart';
import '../controllers/pemeriksaan_controller.dart';
import 'pemeriksaan_form_page.dart';

class PemeriksaanPage extends StatefulWidget {
  const PemeriksaanPage({super.key});
  @override
  State<PemeriksaanPage> createState() => _PemeriksaanPageState();
}

class _PemeriksaanPageState extends State<PemeriksaanPage> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() async {
      await PemeriksaanController.load();
    });
  }

  Future<void> _refresh() async {
    await PemeriksaanController.refresh();
  }

  Future<void> hapus(String id) async {
    final konfirmasi =
        await showDialog(
          context: context,
          builder: (context) => AlertDialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
            ),
            title: const Row(
              children: [
                Icon(Icons.warning_amber_rounded, color: Colors.red),
                SizedBox(width: 10),
                Text("Konfirmasi"),
              ],
            ),
            content: const Text("Yakin ingin menghapus data pemeriksaan?"),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: const Text("BATAL"),
              ),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red,
                  foregroundColor: Colors.white,
                ),
                onPressed: () => Navigator.pop(context, true),
                child: const Text("HAPUS"),
              ),
            ],
          ),
        ) ??
        false;
    if (!konfirmasi) return;
    final sukses = await PemeriksaanController.delete(id);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          sukses ? "Data pemeriksaan berhasil dihapus" : "Gagal menghapus data",
        ),
      ),
    );
    await _refresh();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade100,
      appBar: AppBar(
        centerTitle: true,
        elevation: 0,
        title: const Text(
          "DATA PEMERIKSAAN",
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: ValueListenableBuilder<List<Pemeriksaan>>(
        valueListenable: PemeriksaanController.pemeriksaanList,
        builder: (context, listData, _) {
          if (listData.isEmpty) {
            return RefreshIndicator(
              onRefresh: _refresh,
              child: ListView(
                children: const [
                  SizedBox(height: 180),
                  Icon(Icons.assignment, size: 90, color: Colors.grey),
                  SizedBox(height: 15),
                  Center(
                    child: Text(
                      "Belum ada data pemeriksaan",
                      style: TextStyle(fontSize: 16),
                    ),
                  ),
                ],
              ),
            );
          }
          return RefreshIndicator(
            onRefresh: _refresh,
            child: ListView.builder(
              padding: const EdgeInsets.all(12),
              itemCount: listData.length,
              itemBuilder: (context, i) {
                final p = listData[i];
                return Card(
                  elevation: 5,
                  margin: const EdgeInsets.only(bottom: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: ListTile(
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 10,
                    ),
                    leading: CircleAvatar(
                      radius: 28,
                      backgroundColor: Colors.orange.withValues(alpha: 0.15),
                      child: const Icon(Icons.assignment, color: Colors.orange),
                    ),
                    title: Text(
                      "ID: ${p.idPeriksa}",
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                    subtitle: Padding(
                      padding: const EdgeInsets.only(top: 6),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text("Pasien ID : ${p.idPasien}"),
                          Text("Dokter ID : ${p.idDokter}"),
                          Text("Keluhan : ${p.keluhan}"),
                          const SizedBox(height: 6),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.orange.withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: const Text(
                              "PEMERIKSAAN",
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                                color: Colors.orange,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          tooltip: "Edit",
                          icon: const Icon(Icons.edit, color: Colors.orange),
                          onPressed: () async {
                            final hasil = await Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => PemeriksaanFormPage(data: p),
                              ),
                            );
                            if (hasil == true) {
                              await _refresh();
                            }
                          },
                        ),
                        IconButton(
                          tooltip: "Hapus",
                          icon: const Icon(Icons.delete, color: Colors.red),
                          onPressed: () => hapus(p.idPeriksa),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () async {
          final hasil = await Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const PemeriksaanFormPage()),
          );
          if (hasil == true) {
            await _refresh();
          }
        },
        icon: const Icon(Icons.add),
        label: const Text("Tambah"),
      ),
    );
  }
}
