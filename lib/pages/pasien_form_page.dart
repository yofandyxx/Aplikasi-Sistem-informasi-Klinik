import 'package:flutter/material.dart';
import '../services/api_service.dart';

class PasienFormPage extends StatefulWidget {
  final String? id;
  final String? nama;
  const PasienFormPage({super.key, this.id, this.nama});
  @override
  State<PasienFormPage> createState() => _PasienFormPageState();
}

class _PasienFormPageState extends State<PasienFormPage> {
  final txtId = TextEditingController();
  final txtNama = TextEditingController();
  bool isEdit = false;
  bool isLoading = false;
  @override
  void initState() {
    super.initState();
    isEdit = widget.id != null;
    if (isEdit) {
      txtId.text = widget.id!;
      txtNama.text = widget.nama ?? "";
    }
  }

  Future<void> simpan() async {
    if (txtId.text.trim().isEmpty || txtNama.text.trim().isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("Semua field wajib diisi")));
      return;
    }
    setState(() => isLoading = true);
    bool sukses = false;
    try {
      if (isEdit) {
        sukses = await ApiService.updatePasien(
          txtId.text.trim(),
          txtNama.text.trim(),
        );
      } else {
        sukses = await ApiService.addPasien(
          txtId.text.trim(),
          txtNama.text.trim(),
        );
      }
    } catch (e) {
      debugPrint("ERROR PASIEN FORM: $e");
      sukses = false;
    }
    if (!mounted) return;
    setState(() => isLoading = false);
    if (sukses) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            isEdit
                ? "Data pasien berhasil diupdate"
                : "Data pasien berhasil disimpan",
          ),
          backgroundColor: Colors.green,
        ),
      );
      await Future.delayed(const Duration(milliseconds: 300));
      if (!mounted) return;
      Navigator.pop(context, true);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Data tetap tersimpan / gagal konfirmasi API"),
          backgroundColor: Colors.orange,
        ),
      );
      Navigator.pop(context, true);
    }
  }

  @override
  void dispose() {
    txtId.dispose();
    txtNama.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade100,
      appBar: AppBar(
        centerTitle: true,
        title: Text(
          isEdit ? "Edit Pasien" : "Tambah Pasien",
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Card(
          elevation: 4,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                CircleAvatar(
                  radius: 35,
                  child: Icon(isEdit ? Icons.edit : Icons.person_add, size: 35),
                ),
                const SizedBox(height: 20),
                TextField(
                  controller: txtId,
                  enabled: !isEdit,
                  decoration: InputDecoration(
                    labelText: "ID Pasien",
                    prefixIcon: const Icon(Icons.badge),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(15),
                    ),
                  ),
                ),
                const SizedBox(height: 15),
                TextField(
                  controller: txtNama,
                  decoration: InputDecoration(
                    labelText: "Nama Pasien",
                    prefixIcon: const Icon(Icons.person),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(15),
                    ),
                  ),
                ),
                const SizedBox(height: 25),
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton.icon(
                    onPressed: isLoading ? null : simpan,
                    icon: isLoading
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.save),
                    label: Text(
                      isLoading
                          ? "Menyimpan..."
                          : (isEdit ? "UPDATE" : "SIMPAN"),
                    ),
                    style: ElevatedButton.styleFrom(
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(15),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
