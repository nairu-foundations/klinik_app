import '../helpers/api_client.dart';
import '../model/jadwal_dokter.dart';

class JadwalDokterService {
  Map<String, dynamic> _firstRow(dynamic raw) {
    if (raw is List && raw.isNotEmpty) {
      return Map<String, dynamic>.from(raw.first as Map);
    }
    throw Exception('Respons data dari Supabase kosong.');
  }

  Future<List<JadwalDokter>> listData() async {
    final response = await ApiClient().get(
      'jadwal_dokter',
      queryParameters: {'select': '*', 'order': 'id.asc'},
    );
    final data = response.data as List;
    return data
        .map(
          (json) =>
          JadwalDokter.fromJson(Map<String, dynamic>.from(json as Map)),
    )
        .toList();
  }

  Future<JadwalDokter> simpan(JadwalDokter item) async {
    final payload = item.toJson()..remove('id');
    final response = await ApiClient().post('jadwal_dokter', payload);
    return JadwalDokter.fromJson(_firstRow(response.data));
  }

  Future<JadwalDokter> ubah(JadwalDokter item, String id) async {
    final payload = item.toJson()..remove('id');
    final response = await ApiClient().patch(
      'jadwal_dokter',
      payload,
      queryParameters: {'id': 'eq.$id'},
    );
    return JadwalDokter.fromJson(_firstRow(response.data));
  }

  Future<JadwalDokter> ubahStatus(String id, bool aktif) async {
    final response = await ApiClient().patch(
      'jadwal_dokter',
      {'aktif': aktif},
      queryParameters: {'id': 'eq.$id'},
    );
    return JadwalDokter.fromJson(_firstRow(response.data));
  }

  Future<void> hapus(String id) async {
    await ApiClient().delete(
      'jadwal_dokter',
      queryParameters: {'id': 'eq.$id'},
    );
  }
}