import 'package:flutter/material.dart';
import '../models/pemeriksaan_model.dart';
import '../services/api_service.dart';

class PemeriksaanController {
  static ValueNotifier<List<Pemeriksaan>> pemeriksaanList = ValueNotifier([]);
  static Future<void> load() async {
    pemeriksaanList.value = await ApiService.getPemeriksaan();
  }

  static Future<void> refresh() async {
    await load();
  }

  static Future<bool> add({
    required String idPeriksa,
    required String idPasien,
    required String idDokter,
    required String keluhan,
  }) async {
    final res = await ApiService.addPemeriksaan(
      idPeriksa: idPeriksa,
      idPasien: idPasien,
      idDokter: idDokter,
      keluhan: keluhan,
    );
    if (res) await load();
    return res;
  }

  static Future<bool> update({
    required String idPeriksa,
    required String idPasien,
    required String idDokter,
    required String keluhan,
  }) async {
    final res = await ApiService.updatePemeriksaan(
      idPeriksa: idPeriksa,
      idPasien: idPasien,
      idDokter: idDokter,
      keluhan: keluhan,
    );
    if (res) await load();
    return res;
  }

  static Future<bool> delete(String id) async {
    final res = await ApiService.deletePemeriksaan(id);
    if (res) await load();
    return res;
  }
}
