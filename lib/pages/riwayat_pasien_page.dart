import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

import '../models/dokter_model.dart';
import '../models/pasien_model.dart';
import '../models/pemeriksaan_model.dart';
import '../services/api_service.dart';

class RiwayatPasienPage extends StatefulWidget {
  const RiwayatPasienPage({super.key});

  @override
  State<RiwayatPasienPage> createState() => _RiwayatPasienPageState();
}

class _RiwayatPasienPageState extends State<RiwayatPasienPage> {
  List<Pasien> pasien = [];
  List<Dokter> dokter = [];
  List<Pemeriksaan> pemeriksaan = [];
  String? selectedPasien;
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    loadData();
  }

  Future<void> loadData() async {
    setState(() => isLoading = true);
    final pasienData = await ApiService.getPasien();
    final dokterData = await ApiService.getDokter();
    final pemeriksaanData = await ApiService.getPemeriksaan();
    if (!mounted) return;
    setState(() {
      pasien = pasienData;
      dokter = dokterData;
      pemeriksaan = pemeriksaanData;
      isLoading = false;
    });
  }

  String getNamaDokter(String id) {
    try {
      return dokter.firstWhere((e) => e.idDokter == id).namaDokter;
    } catch (_) {
      return "-";
    }
  }

  String getNamaPasien() {
    try {
      return pasien.firstWhere((e) => e.idPasien == selectedPasien).namaPasien;
    } catch (_) {
      return "-";
    }
  }

  List<Pemeriksaan> getRiwayat() {
    if (selectedPasien == null) return [];
    return pemeriksaan.where((e) => e.idPasien == selectedPasien).toList();
  }

  Future<Uint8List> generatePdf(List<Pemeriksaan> data) async {
    final pdf = pw.Document();
    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(24),
        build: (context) => [
          pw.Header(
            level: 0,
            child: pw.Text(
              "LAPORAN RIWAYAT MEDIS PASIEN",
              style: pw.TextStyle(fontSize: 20, fontWeight: pw.FontWeight.bold),
            ),
          ),
          pw.SizedBox(height: 10),
          pw.Text("Nama Pasien : ${getNamaPasien()}"),
          pw.Text("ID Pasien : $selectedPasien"),
          pw.Text("Total Kunjungan : ${data.length}"),
          pw.SizedBox(height: 20),
          pw.TableHelper.fromTextArray(
            headers: ["ID", "Dokter", "Keluhan"],
            data: data.map((e) {
              return [e.idPeriksa, getNamaDokter(e.idDokter), e.keluhan];
            }).toList(),
            border: pw.TableBorder.all(),
            headerStyle: pw.TextStyle(fontWeight: pw.FontWeight.bold),
            headerDecoration: const pw.BoxDecoration(color: PdfColors.grey300),
            cellStyle: const pw.TextStyle(fontSize: 10),
            cellAlignment: pw.Alignment.centerLeft,
          ),
          pw.SizedBox(height: 20),
          pw.Align(
            alignment: pw.Alignment.bottomRight,
            child: pw.Text(
              "Dicetak: ${DateTime.now()}",
              style: const pw.TextStyle(fontSize: 10),
            ),
          ),
        ],
      ),
    );
    return pdf.save();
  }

  Future<void> printRiwayat(List<Pemeriksaan> riwayat) async {
    final pdf = await generatePdf(riwayat);
    await Printing.layoutPdf(onLayout: (_) => pdf);
  }

  @override
  Widget build(BuildContext context) {
    final riwayat = getRiwayat();

    return Scaffold(
      backgroundColor: Colors.grey.shade100,
      appBar: AppBar(
        centerTitle: true,
        elevation: 0,
        title: const Text(
          "RIWAYAT PASIEN",
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        actions: [
          if (selectedPasien != null)
            IconButton(
              icon: const Icon(Icons.picture_as_pdf),
              onPressed: riwayat.isEmpty ? null : () => printRiwayat(riwayat),
            ),
        ],
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: loadData,
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  Card(
                    elevation: 4,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Row(
                            children: [
                              Icon(Icons.person_search),
                              SizedBox(width: 10),
                              Text(
                                "Pilih Pasien",
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          DropdownButtonFormField<String>(
                            initialValue: selectedPasien,
                            decoration: const InputDecoration(
                              labelText: "Pasien",
                              border: OutlineInputBorder(),
                            ),
                            items: pasien.map((e) {
                              return DropdownMenuItem(
                                value: e.idPasien,
                                child: Text(e.namaPasien),
                              );
                            }).toList(),
                            onChanged: (value) {
                              setState(() => selectedPasien = value);
                            },
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  if (selectedPasien == null)
                    const Center(child: Text("Silakan pilih pasien"))
                  else if (riwayat.isEmpty)
                    const Center(child: Text("Belum ada riwayat"))
                  else
                    ...riwayat.map((p) {
                      return Card(
                        elevation: 4,
                        margin: const EdgeInsets.only(bottom: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: ListTile(
                          leading: const CircleAvatar(
                            child: Icon(Icons.medical_services),
                          ),
                          title: Text(getNamaDokter(p.idDokter)),
                          subtitle: Text(
                            "Keluhan: ${p.keluhan}\nID: ${p.idPeriksa}",
                          ),
                        ),
                      );
                    }),
                ],
              ),
            ),
      floatingActionButton: selectedPasien == null
          ? null
          : FloatingActionButton.extended(
              icon: const Icon(Icons.picture_as_pdf),
              label: const Text("PDF"),
              onPressed: riwayat.isEmpty ? null : () => printRiwayat(riwayat),
            ),
    );
  }
}
