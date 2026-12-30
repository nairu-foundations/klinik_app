import 'package:dio/dio.dart';

class ApiClient {
  static const String _supabaseUrl = String.fromEnvironment('SUPABASE_URL');
  static const String _supabaseKey = String.fromEnvironment('SUPABASE_KEY');

  static final Dio dio = Dio(
    BaseOptions(
      baseUrl: '$_supabaseUrl/rest/v1/',
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 10),
      headers: {
        'apikey': _supabaseKey,
        // Key anon lama (eyJ...) butuh Bearer token;
        // publishable key (sb_publishable_...) cukup lewat header 'apikey'.
        if (_supabaseKey.isNotEmpty && !_supabaseKey.startsWith('sb_publishable_'))
          'Authorization': 'Bearer $_supabaseKey',
        'Content-Type': 'application/json',
        'Prefer': 'return=representation',
      },
    ),
  );

  String _formatError(DioException e) {
    final data = e.response?.data;
    if (data is Map && data['message'] != null) {
      return data['message'].toString();
    }
    return data?.toString() ?? e.message ?? 'Terjadi kesalahan koneksi API.';
  }

  Future<Response> get(
      String path, {
        Map<String, dynamic>? queryParameters,
      }) async {
    try {
      return await dio.get(path, queryParameters: queryParameters);
    } on DioException catch (e) {
      throw Exception(_formatError(e));
    }
  }

  Future<Response> post(String path, dynamic data) async {
    try {
      return await dio.post(path, data: data);
    } on DioException catch (e) {
      throw Exception(_formatError(e));
    }
  }

  Future<Response> patch(
      String path,
      dynamic data, {
        Map<String, dynamic>? queryParameters,
      }) async {
    try {
      return await dio.patch(
        path,
        data: data,
        queryParameters: queryParameters,
      );
    } on DioException catch (e) {
      throw Exception(_formatError(e));
    }
  }

  // Tetap disediakan agar kode lama yang memanggil .put(...) tidak langsung error kompilasi
  Future<Response> put(
      String path,
      dynamic data, {
        Map<String, dynamic>? queryParameters,
      }) async {
    try {
      return await dio.put(
        path,
        data: data,
        queryParameters: queryParameters,
      );
    } on DioException catch (e) {
      throw Exception(_formatError(e));
    }
  }

  Future<Response> delete(
      String path, {
        Map<String, dynamic>? queryParameters,
      }) async {
    try {
      return await dio.delete(path, queryParameters: queryParameters);
    } on DioException catch (e) {
      throw Exception(_formatError(e));
    }
  }
}