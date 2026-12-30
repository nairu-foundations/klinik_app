class JadwalDokter {
  final String id;
  final String namaDokter;
  final String spesialisasi;
  final String poli;
  final String hari;
  final String jamMulai;
  final String jamSelesai;
  final String ruangan;
  final int kuota;
  final bool aktif;

  const JadwalDokter({
    required this.id,
    required this.namaDokter,
    required this.spesialisasi,
    required this.poli,
    required this.hari,
    required this.jamMulai,
    required this.jamSelesai,
    required this.ruangan,
    required this.kuota,
    this.aktif = true,
  });

  JadwalDokter copyWith({
    String? id,
    String? namaDokter,
    String? spesialisasi,
    String? poli,
    String? hari,
    String? jamMulai,
    String? jamSelesai,
    String? ruangan,
    int? kuota,
    bool? aktif,
  }) {
    return JadwalDokter(
      id: id ?? this.id,
      namaDokter: namaDokter ?? this.namaDokter,
      spesialisasi: spesialisasi ?? this.spesialisasi,
      poli: poli ?? this.poli,
      hari: hari ?? this.hari,
      jamMulai: jamMulai ?? this.jamMulai,
      jamSelesai: jamSelesai ?? this.jamSelesai,
      ruangan: ruangan ?? this.ruangan,
      kuota: kuota ?? this.kuota,
      aktif: aktif ?? this.aktif,
    );
  }

  factory JadwalDokter.fromJson(Map<String, dynamic> json) {
    return JadwalDokter(
      id: json['id']?.toString() ?? '',
      namaDokter: json['nama_dokter']?.toString() ?? '',
      spesialisasi: json['spesialisasi']?.toString() ?? '',
      poli: json['poli']?.toString() ?? 'Poli Umum',
      hari: json['hari']?.toString() ?? 'Senin',
      jamMulai: json['jam_mulai']?.toString() ?? '08:00',
      jamSelesai: json['jam_selesai']?.toString() ?? '12:00',
      ruangan: json['ruangan']?.toString() ?? '-',
      kuota: int.tryParse(json['kuota']?.toString() ?? '') ?? 0,
      aktif: json['aktif'] == true || json['aktif'] == 1 || json['aktif'] == '1',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'nama_dokter': namaDokter,
      'spesialisasi': spesialisasi,
      'poli': poli,
      'hari': hari,
      'jam_mulai': jamMulai,
      'jam_selesai': jamSelesai,
      'ruangan': ruangan,
      'kuota': kuota,
      'aktif': aktif,
    };
  }
}