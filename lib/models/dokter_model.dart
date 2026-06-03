class Dokter {
  String idDokter;
  String namaDokter;
  Dokter({required this.idDokter, required this.namaDokter});
  factory Dokter.fromJson(Map<String, dynamic> json) {
    return Dokter(
      idDokter: json["id_dokter"].toString(),
      namaDokter: json["nama_dokter"].toString(),
    );
  }
  Map<String, dynamic> toJson() {
    return {"id_dokter": idDokter, "nama_dokter": namaDokter};
  }
}
