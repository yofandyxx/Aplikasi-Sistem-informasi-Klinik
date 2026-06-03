class Pemeriksaan {
  String idPeriksa;
  String idPasien;
  String idDokter;
  String keluhan;
  Pemeriksaan({
    required this.idPeriksa,
    required this.idPasien,
    required this.idDokter,
    required this.keluhan,
  });
  factory Pemeriksaan.fromJson(Map<String, dynamic> json) {
    return Pemeriksaan(
      idPeriksa: json["id_periksa"].toString(),
      idPasien: json["id_pasien"].toString(),
      idDokter: json["id_dokter"].toString(),
      keluhan: json["keluhan"].toString(),
    );
  }
  Map<String, dynamic> toJson() {
    return {
      "id_periksa": idPeriksa,
      "id_pasien": idPasien,
      "id_dokter": idDokter,
      "keluhan": keluhan,
    };
  }
}
