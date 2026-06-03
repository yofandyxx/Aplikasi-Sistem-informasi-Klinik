import 'package:flutter/material.dart';
import '../models/dokter_model.dart';
import '../controllers/dokter_controller.dart';
import 'dokter_form_page.dart';

class DokterPage extends StatefulWidget {
  const DokterPage({super.key});
  @override
  State<DokterPage> createState() => _DokterPageState();
}

class _DokterPageState extends State<DokterPage> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() async {
      await DokterController.load();
    });
  }

  Future<void> hapusDokter(String id) async {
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
            content: const Text("Yakin ingin menghapus data dokter ini?"),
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
    final sukses = await DokterController.delete(id);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          sukses
              ? "Data dokter berhasil dihapus"
              : "Gagal menghapus data dokter",
        ),
      ),
    );
    await DokterController.load();
  }

  Future<void> _refresh() async {
    await DokterController.load();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade100,
      appBar: AppBar(
        centerTitle: true,
        elevation: 0,
        title: const Text(
          "DATA DOKTER",
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: ValueListenableBuilder<List<Dokter>>(
        valueListenable: DokterController.dokterList,
        builder: (context, listDokter, _) {
          if (listDokter.isEmpty) {
            return RefreshIndicator(
              onRefresh: _refresh,
              child: ListView(
                children: const [
                  SizedBox(height: 180),
                  Icon(Icons.medical_services, size: 90, color: Colors.grey),
                  SizedBox(height: 15),
                  Center(child: Text("Belum ada data dokter")),
                ],
              ),
            );
          }
          return RefreshIndicator(
            onRefresh: _refresh,
            child: ListView.builder(
              padding: const EdgeInsets.all(12),
              itemCount: listDokter.length,
              itemBuilder: (context, index) {
                final dokter = listDokter[index];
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
                      backgroundColor: Colors.blue.withValues(alpha: 0.15),
                      child: Text(
                        dokter.namaDokter.isNotEmpty
                            ? dokter.namaDokter[0].toUpperCase()
                            : "?",
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: Colors.blue,
                        ),
                      ),
                    ),
                    title: Text(
                      dokter.namaDokter,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 17,
                      ),
                    ),
                    subtitle: Text("ID : ${dokter.idDokter}"),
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
                                builder: (_) => DokterFormPage(
                                  id: dokter.idDokter,
                                  nama: dokter.namaDokter,
                                ),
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
                          onPressed: () => hapusDokter(dokter.idDokter),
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
            MaterialPageRoute(builder: (_) => const DokterFormPage()),
          );
          if (hasil == true) {
            await _refresh();
          }
        },
        icon: const Icon(Icons.add),
        label: const Text("Tambah Dokter"),
      ),
    );
  }
}
