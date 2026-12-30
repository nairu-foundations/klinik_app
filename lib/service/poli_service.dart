import '../helpers/api_client.dart';
import '../model/poli.dart';

class PoliService {
  Map<String, dynamic> _firstRow(dynamic raw) {
    if (raw is List && raw.isNotEmpty) {
      return Map<String, dynamic>.from(raw.first as Map);
    }
    throw Exception('Data poli tidak ditemukan di Supabase.');
  }

  Future<List<Poli>> listData() async {
    final response = await ApiClient().get(
      'poli',
      queryParameters: {'select': '*', 'order': 'id.asc'},
    );
    final data = response.data as List;
    return data
        .map((json) => Poli.fromJson(Map<String, dynamic>.from(json as Map)))
        .toList();
  }

  Future<Poli> simpan(Poli poli) async {
    final response = await ApiClient().post('poli', poli.toJson());
    return Poli.fromJson(_firstRow(response.data));
  }

  Future<Poli> ubah(Poli poli, String id) async {
    final response = await ApiClient().patch(
      'poli',
      poli.toJson(),
      queryParameters: {'id': 'eq.$id'},
    );
    return Poli.fromJson(_firstRow(response.data));
  }

  Future<Poli> getById(String id) async {
    final response = await ApiClient().get(
      'poli',
      queryParameters: {'id': 'eq.$id', 'select': '*'},
    );
    return Poli.fromJson(_firstRow(response.data));
  }

  Future<Poli> hapus(Poli poli) async {
    final id = poli.id;
    if (id == null || id.isEmpty) {
      throw Exception('ID poli tidak valid.');
    }
    final response = await ApiClient().delete(
      'poli',
      queryParameters: {'id': 'eq.$id'},
    );
    return Poli.fromJson(_firstRow(response.data));
  }
}