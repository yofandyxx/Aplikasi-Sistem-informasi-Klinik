import 'package:flutter/material.dart';
import '../models/pasien_model.dart';
import '../controllers/pasien_controller.dart';
import 'pasien_form_page.dart';

class PasienPage extends StatefulWidget {
  const PasienPage({super.key});
  @override
  State<PasienPage> createState() => _PasienPageState();
}

class _PasienPageState extends State<PasienPage> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() async {
      await PasienController.load();
    });
  }

  Future<void> _refresh() async {
    await PasienController.refresh();
  }

  Future<void> hapusPasien(String id) async {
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
            content: const Text("Yakin ingin menghapus data pasien ini?"),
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
    final sukses = await PasienController.delete(id);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          sukses
              ? "Data pasien berhasil dihapus"
              : "Gagal menghapus data pasien",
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
          "DATA PASIEN",
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: ValueListenableBuilder<List<Pasien>>(
        valueListenable: PasienController.pasienList,
        builder: (context, listPasien, _) {
          if (listPasien.isEmpty) {
            return RefreshIndicator(
              onRefresh: _refresh,
              child: ListView(
                children: const [
                  SizedBox(height: 180),
                  Icon(Icons.people, size: 90, color: Colors.grey),
                  SizedBox(height: 15),
                  Center(child: Text("Belum ada data pasien")),
                ],
              ),
            );
          }
          return RefreshIndicator(
            onRefresh: _refresh,
            child: ListView.builder(
              padding: const EdgeInsets.all(12),
              itemCount: listPasien.length,
              itemBuilder: (context, index) {
                final pasien = listPasien[index];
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
                      backgroundColor: Colors.green.withValues(alpha: 0.15),
                      child: Text(
                        pasien.namaPasien.isNotEmpty
                            ? pasien.namaPasien[0].toUpperCase()
                            : "?",
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: Colors.green,
                        ),
                      ),
                    ),
                    title: Text(
                      pasien.namaPasien,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 17,
                      ),
                    ),
                    subtitle: Text("ID : ${pasien.idPasien}"),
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
                                builder: (_) => PasienFormPage(
                                  id: pasien.idPasien,
                                  nama: pasien.namaPasien,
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
                          onPressed: () => hapusPasien(pasien.idPasien),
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
            MaterialPageRoute(builder: (_) => const PasienFormPage()),
          );
          if (hasil == true) {
            await _refresh();
          }
        },
        icon: const Icon(Icons.add),
        label: const Text("Tambah Pasien"),
      ),
    );
  }
}
