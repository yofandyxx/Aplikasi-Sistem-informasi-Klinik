class Pasien {
  String idPasien;
  String namaPasien;
  Pasien({required this.idPasien, required this.namaPasien});
  factory Pasien.fromJson(Map<String, dynamic> json) {
    return Pasien(
      idPasien: json["id_pasien"].toString(),
      namaPasien: json["nama_pasien"].toString(),
    );
  }
  Map<String, dynamic> toJson() {
    return {"id_pasien": idPasien, "nama_pasien": namaPasien};
  }
}
