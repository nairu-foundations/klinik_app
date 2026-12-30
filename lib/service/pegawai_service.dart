import '../helpers/api_client.dart';
import '../model/pegawai.dart';

class PegawaiService {
  Map<String, dynamic> _firstRow(dynamic raw) {
    if (raw is List && raw.isNotEmpty) {
      return Map<String, dynamic>.from(raw.first as Map);
    }
    throw Exception('Respons data dari Supabase kosong.');
  }

  Future<List<Pegawai>> listData() async {
    final response = await ApiClient().get(
      'pegawai',
      queryParameters: {'select': '*', 'order': 'id.asc'},
    );
    final data = response.data as List;
    return data
        .map(
          (json) => Pegawai.fromJson(Map<String, dynamic>.from(json as Map)),
    )
        .toList();
  }

  Future<Pegawai> getById(String id) async {
    final response = await ApiClient().get(
      'pegawai',
      queryParameters: {'id': 'eq.$id', 'select': '*'},
    );
    return Pegawai.fromJson(_firstRow(response.data));
  }

  Future<Pegawai> simpan(Pegawai pegawai) async {
    final response = await ApiClient().post('pegawai', pegawai.toJson());
    return Pegawai.fromJson(_firstRow(response.data));
  }

  Future<Pegawai> ubah(Pegawai pegawai, String id) async {
    final response = await ApiClient().patch(
      'pegawai',
      pegawai.toJson(),
      queryParameters: {'id': 'eq.$id'},
    );
    return Pegawai.fromJson(_firstRow(response.data));
  }

  Future<void> hapus(String id) async {
    await ApiClient().delete(
      'pegawai',
      queryParameters: {'id': 'eq.$id'},
    );
  }
}