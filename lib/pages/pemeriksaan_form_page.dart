import 'package:flutter/material.dart';
import '../models/dokter_model.dart';
import '../models/pasien_model.dart';
import '../models/pemeriksaan_model.dart';
import '../services/api_service.dart';

class PemeriksaanFormPage extends StatefulWidget {
  final Pemeriksaan? data;
  const PemeriksaanFormPage({super.key, this.data});
  @override
  State<PemeriksaanFormPage> createState() => _PemeriksaanFormPageState();
}

class _PemeriksaanFormPageState extends State<PemeriksaanFormPage> {
  final txtId = TextEditingController();
  final txtKeluhan = TextEditingController();
  List<Dokter> dokterList = [];
  List<Pasien> pasienList = [];
  String? selectedDokter;
  String? selectedPasien;
  bool isLoading = true;
  bool isEdit = false;
  bool isSaving = false;
  @override
  void initState() {
    super.initState();
    if (widget.data != null) {
      isEdit = true;
      txtId.text = widget.data!.idPeriksa;
      txtKeluhan.text = widget.data!.keluhan;
      selectedPasien = widget.data!.idPasien;
      selectedDokter = widget.data!.idDokter;
    }
    loadData();
  }

  Future<void> loadData() async {
    try {
      dokterList = await ApiService.getDokter();
      pasienList = await ApiService.getPasien();
    } catch (_) {}
    if (!mounted) return;
    setState(() {
      isLoading = false;
    });
  }

  Future<void> simpan() async {
    if (txtId.text.trim().isEmpty ||
        txtKeluhan.text.trim().isEmpty ||
        selectedPasien == null ||
        selectedDokter == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Lengkapi data terlebih dahulu")),
      );
      return;
    }
    setState(() => isSaving = true);
    bool sukses = false;
    try {
      if (isEdit) {
        sukses = await ApiService.updatePemeriksaan(
          idPeriksa: txtId.text.trim(),
          idPasien: selectedPasien!,
          idDokter: selectedDokter!,
          keluhan: txtKeluhan.text.trim(),
        );
      } else {
        sukses = await ApiService.addPemeriksaan(
          idPeriksa: txtId.text.trim(),
          idPasien: selectedPasien!,
          idDokter: selectedDokter!,
          keluhan: txtKeluhan.text.trim(),
        );
      }
      await Future.delayed(const Duration(milliseconds: 300));
      if (!mounted) return;
      setState(() => isSaving = false);
      if (sukses) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              isEdit
                  ? "Data pemeriksaan berhasil diupdate"
                  : "Data pemeriksaan berhasil disimpan",
            ),
            backgroundColor: Colors.green,
          ),
        );
        Navigator.pop(context, true);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("Gagal menyimpan data"),
            backgroundColor: Colors.red,
          ),
        );
        Navigator.pop(context, true); // tetap refresh list
      }
    } catch (e) {
      if (!mounted) return;
      setState(() => isSaving = false);
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Error: $e")));
      Navigator.pop(context, true);
    }
  }

  @override
  void dispose() {
    txtId.dispose();
    txtKeluhan.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    return Scaffold(
      appBar: AppBar(
        title: Text(isEdit ? "Edit Pemeriksaan" : "Tambah Pemeriksaan"),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: ListView(
          children: [
            TextField(
              controller: txtId,
              enabled: !isEdit,
              decoration: const InputDecoration(
                labelText: "ID Pemeriksaan",
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 15),
            DropdownButtonFormField<String>(
              initialValue: selectedPasien,
              decoration: const InputDecoration(
                labelText: "Pasien",
                border: OutlineInputBorder(),
              ),
              items: pasienList.map((e) {
                return DropdownMenuItem(
                  value: e.idPasien,
                  child: Text(e.namaPasien),
                );
              }).toList(),
              onChanged: (value) {
                setState(() => selectedPasien = value);
              },
            ),
            const SizedBox(height: 15),
            DropdownButtonFormField<String>(
              initialValue: selectedDokter,
              decoration: const InputDecoration(
                labelText: "Dokter",
                border: OutlineInputBorder(),
              ),
              items: dokterList.map((e) {
                return DropdownMenuItem(
                  value: e.idDokter,
                  child: Text(e.namaDokter),
                );
              }).toList(),
              onChanged: (value) {
                setState(() => selectedDokter = value);
              },
            ),
            const SizedBox(height: 15),
            TextField(
              controller: txtKeluhan,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: "Keluhan",
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton.icon(
                onPressed: isSaving ? null : simpan,
                icon: isSaving
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.save),
                label: Text(
                  isSaving ? "Menyimpan..." : (isEdit ? "UPDATE" : "SIMPAN"),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
