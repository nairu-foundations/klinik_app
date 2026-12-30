class Pasien {
  final String? id;
  final String nomorRm;
  final String nama;
  final String tanggalLahir;
  final String nomorTelepon;
  final String alamat;

  const Pasien({
    this.id,
    required this.nomorRm,
    required this.nama,
    required this.tanggalLahir,
    required this.nomorTelepon,
    required this.alamat,
  });

  factory Pasien.fromJson(Map<String, dynamic> json) => Pasien(
    id: json['id']?.toString(),
    nomorRm: json['nomor_rm']?.toString() ?? '',
    nama: json['nama']?.toString() ?? '',
    tanggalLahir: json['tanggal_lahir']?.toString() ?? '',
    nomorTelepon: json['nomor_telepon']?.toString() ?? '',
    alamat: json['alamat']?.toString() ?? '',
  );

  Map<String, dynamic> toJson() => {
    'nomor_rm': nomorRm,
    'nama': nama,
    'tanggal_lahir': tanggalLahir,
    'nomor_telepon': nomorTelepon,
    'alamat': alamat,
  };
}