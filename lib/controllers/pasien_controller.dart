import 'package:flutter/material.dart';
import '../models/pasien_model.dart';
import '../services/api_service.dart';

class PasienController {
  static ValueNotifier<List<Pasien>> pasienList = ValueNotifier([]);
  static Future<void> load() async {
    pasienList.value = await ApiService.getPasien();
  }

  static Future<void> refresh() async {
    await load();
  }

  static Future<bool> add(String id, String nama) async {
    final res = await ApiService.addPasien(id, nama);
    if (res) await load();
    return res;
  }

  static Future<bool> update(String id, String nama) async {
    final res = await ApiService.updatePasien(id, nama);
    if (res) await load();
    return res;
  }

  static Future<bool> delete(String id) async {
    final res = await ApiService.deletePasien(id);
    if (res) await load();
    return res;
  }
}
