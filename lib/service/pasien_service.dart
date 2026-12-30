import '../helpers/api_client.dart';
import '../model/pasien.dart';

class PasienService {
  Map<String, dynamic> _firstRow(dynamic raw) {
    if (raw is List && raw.isNotEmpty) {
      return Map<String, dynamic>.from(raw.first as Map);
    }
    throw Exception('Respons data dari Supabase kosong.');
  }

  Future<List<Pasien>> listData() async {
    final response = await ApiClient().get(
      'pasien',
      queryParameters: {'select': '*', 'order': 'id.asc'},
    );
    final data = response.data as List;
    return data
        .map(
          (json) => Pasien.fromJson(Map<String, dynamic>.from(json as Map)),
    )
        .toList();
  }

  Future<Pasien> getById(String id) async {
    final response = await ApiClient().get(
      'pasien',
      queryParameters: {'id': 'eq.$id', 'select': '*'},
    );
    return Pasien.fromJson(_firstRow(response.data));
  }

  Future<Pasien> simpan(Pasien pasien) async {
    final response = await ApiClient().post('pasien', pasien.toJson());
    return Pasien.fromJson(_firstRow(response.data));
  }

  Future<Pasien> ubah(Pasien pasien, String id) async {
    final response = await ApiClient().patch(
      'pasien',
      pasien.toJson(),
      queryParameters: {'id': 'eq.$id'},
    );
    return Pasien.fromJson(_firstRow(response.data));
  }

  Future<void> hapus(String id) async {
    await ApiClient().delete(
      'pasien',
      queryParameters: {'id': 'eq.$id'},
    );
  }
}