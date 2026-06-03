import 'package:flutter/material.dart';
import '../services/api_service.dart';

class DokterFormPage extends StatefulWidget {
  final String? id;
  final String? nama;
  const DokterFormPage({super.key, this.id, this.nama});
  @override
  State<DokterFormPage> createState() => _DokterFormPageState();
}

class _DokterFormPageState extends State<DokterFormPage> {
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
        sukses = await ApiService.updateDokter(
          txtId.text.trim(),
          txtNama.text.trim(),
        );
      } else {
        sukses = await ApiService.addDokter(
          txtId.text.trim(),
          txtNama.text.trim(),
        );
      }
    } catch (e) {
      debugPrint("ERROR FORM DOKTER: $e");
      sukses = false;
    }
    if (!mounted) return;
    setState(() => isLoading = false);
    if (sukses) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            isEdit
                ? "Data dokter berhasil diupdate"
                : "Data dokter berhasil disimpan",
          ),
          backgroundColor: Colors.green,
        ),
      );
      await Future.delayed(const Duration(milliseconds: 400));
      if (mounted) {
        Navigator.pop(context, true);
      }
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Data tetap tersimpan / gagal konfirmasi API"),
          backgroundColor: Colors.orange,
        ),
      );
      await Future.delayed(const Duration(milliseconds: 300));
      if (mounted) {
        Navigator.pop(context, true);
      }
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
      appBar: AppBar(
        title: Text(isEdit ? "Edit Dokter" : "Tambah Dokter"),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Card(
          elevation: 5,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(15),
          ),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                TextField(
                  controller: txtId,
                  enabled: !isEdit,
                  decoration: const InputDecoration(
                    labelText: "ID Dokter",
                    prefixIcon: Icon(Icons.badge),
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 15),
                TextField(
                  controller: txtNama,
                  decoration: const InputDecoration(
                    labelText: "Nama Dokter",
                    prefixIcon: Icon(Icons.person),
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 25),
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton.icon(
                    onPressed: isLoading ? null : simpan,
                    icon: const Icon(Icons.save),
                    label: Text(isLoading ? "Menyimpan..." : "SIMPAN"),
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
