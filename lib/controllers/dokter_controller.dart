import 'package:flutter/material.dart';
import '../models/dokter_model.dart';
import '../services/api_service.dart';

class DokterController {
  static ValueNotifier<List<Dokter>> dokterList = ValueNotifier([]);
  static Future<void> load() async {
    dokterList.value = await ApiService.getDokter();
  }

  static Future<void> refresh() async {
    await load();
  }

  static Future<bool> add(String id, String nama) async {
    final res = await ApiService.addDokter(id, nama);
    if (res) await load();
    return res;
  }

  static Future<bool> update(String id, String nama) async {
    final res = await ApiService.updateDokter(id, nama);
    if (res) await load();
    return res;
  }

  static Future<bool> delete(String id) async {
    final res = await ApiService.deleteDokter(id);
    if (res) await load();
    return res;
  }
}
