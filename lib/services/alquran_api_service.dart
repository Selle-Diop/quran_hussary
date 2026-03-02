import 'package:dio/dio.dart';
import '../models/alquran_models.dart';

class AlQuranApiService {
  final Dio _dio;

  AlQuranApiService({Dio? dio})
    : _dio = dio ?? Dio(BaseOptions(baseUrl: 'https://alquran-api.pages.dev'));

  Future<AlQuranQuranResponse> getQuran({String language = 'en'}) async {
    final response = await _dio.get(
      '/api/quran',
      queryParameters: {'lang': language},
    );
    return AlQuranQuranResponse.fromJson(response.data as Map<String, dynamic>);
  }

  Future<AlQuranSurahDetail> getSurahDetail(
    int surahId, {
    String language = 'en',
  }) async {
    final response = await _dio.get(
      '/api/quran/surah/$surahId',
      queryParameters: {'lang': language},
    );
    return AlQuranSurahDetail.fromJson(response.data as Map<String, dynamic>);
  }

  Future<List<AlQuranLanguage>> getLanguages() async {
    final response = await _dio.get('/api/quran/languages');
    final json = response.data as Map<String, dynamic>;
    final list = (json['languages'] as List<dynamic>? ?? const []);
    return list
        .map((e) => AlQuranLanguage.fromJson(e as Map<String, dynamic>))
        .toList();
  }
}
