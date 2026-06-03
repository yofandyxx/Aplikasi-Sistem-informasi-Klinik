import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../constants/api.dart';
import '../models/dokter_model.dart';
import '../models/pasien_model.dart';
import '../models/pemeriksaan_model.dart';

class ApiService {
  static dynamic _safeDecode(String body) {
    try {
      if (body.trim().startsWith("<")) {
        debugPrint("Google Script mengembalikan HTML. Cek URL deployment.");
        return null;
      }
      return jsonDecode(body);
    } catch (e) {
      debugPrint("JSON error: $e");
      debugPrint("Raw response: $body");
      return null;
    }
  }

  static Uri _uri(String url) => Uri.parse(url);

  static void _log(String title, http.Response res) {
    debugPrint("===== $title =====");
    debugPrint("STATUS: ${res.statusCode}");
    debugPrint("BODY: ${res.body}");
  }

  static bool _isSuccess(dynamic result) {
    if (result is Map<String, dynamic>) {
      return result["status"]?.toString().toLowerCase() == "success";
    }
    return false;
  }

  static Future<bool> _postAction(
    String title,
    Map<String, dynamic> payload,
  ) async {
    final res = await http.post(
      _uri(ApiConfig.baseUrl),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode(payload),
    );
    _log(title, res);
    return _isSuccess(_safeDecode(res.body));
  }

  static Future<List<Dokter>> getDokter() async {
    final res = await http.get(_uri("${ApiConfig.baseUrl}?action=getDokter"));
    _log("GET DOKTER", res);
    final data = _safeDecode(res.body);
    if (data is! List) return [];
    return data
        .whereType<Map>()
        .map((e) => Dokter.fromJson(Map<String, dynamic>.from(e)))
        .toList();
  }

  static Future<bool> addDokter(String id, String nama) {
    return _postAction("ADD DOKTER", {
      "action": "addDokter",
      "id_dokter": id,
      "nama_dokter": nama,
    });
  }

  static Future<bool> updateDokter(String id, String nama) {
    return _postAction("UPDATE DOKTER", {
      "action": "updateDokter",
      "id_dokter": id,
      "nama_dokter": nama,
    });
  }

  static Future<bool> deleteDokter(String id) {
    return _postAction("DELETE DOKTER", {
      "action": "deleteDokter",
      "id_dokter": id,
    });
  }

  static Future<List<Pasien>> getPasien() async {
    final res = await http.get(_uri("${ApiConfig.baseUrl}?action=getPasien"));
    _log("GET PASIEN", res);
    final data = _safeDecode(res.body);
    if (data is! List) return [];
    return data
        .whereType<Map>()
        .map((e) => Pasien.fromJson(Map<String, dynamic>.from(e)))
        .toList();
  }

  static Future<bool> addPasien(String id, String nama) {
    return _postAction("ADD PASIEN", {
      "action": "addPasien",
      "id_pasien": id,
      "nama_pasien": nama,
    });
  }

  static Future<bool> updatePasien(String id, String nama) {
    return _postAction("UPDATE PASIEN", {
      "action": "updatePasien",
      "id_pasien": id,
      "nama_pasien": nama,
    });
  }

  static Future<bool> deletePasien(String id) {
    return _postAction("DELETE PASIEN", {
      "action": "deletePasien",
      "id_pasien": id,
    });
  }

  static Future<List<Pemeriksaan>> getPemeriksaan() async {
    final res = await http.get(
      _uri("${ApiConfig.baseUrl}?action=getPemeriksaan"),
    );
    _log("GET PEMERIKSAAN", res);
    final data = _safeDecode(res.body);
    if (data is! List) return [];
    return data
        .whereType<Map>()
        .map((e) => Pemeriksaan.fromJson(Map<String, dynamic>.from(e)))
        .toList();
  }

  static Future<bool> addPemeriksaan({
    required String idPeriksa,
    required String idPasien,
    required String idDokter,
    required String keluhan,
  }) {
    return _postAction("ADD PEMERIKSAAN", {
      "action": "addPemeriksaan",
      "id_periksa": idPeriksa,
      "id_pasien": idPasien,
      "id_dokter": idDokter,
      "keluhan": keluhan,
    });
  }

  static Future<bool> updatePemeriksaan({
    required String idPeriksa,
    required String idPasien,
    required String idDokter,
    required String keluhan,
  }) {
    return _postAction("UPDATE PEMERIKSAAN", {
      "action": "updatePemeriksaan",
      "id_periksa": idPeriksa,
      "id_pasien": idPasien,
      "id_dokter": idDokter,
      "keluhan": keluhan,
    });
  }

  static Future<bool> deletePemeriksaan(String id) {
    return _postAction("DELETE PEMERIKSAAN", {
      "action": "deletePemeriksaan",
      "id_periksa": id,
    });
  }
}
