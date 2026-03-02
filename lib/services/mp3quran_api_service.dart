import 'package:dio/dio.dart';
import '../models/mp3quran_reciter.dart';
import '../models/mp3quran_riwaya.dart';

class Mp3QuranApiService {
  final Dio _dio;

  Mp3QuranApiService()
    : _dio = Dio(
        BaseOptions(
          baseUrl: 'https://www.mp3quran.net/api/v3',
          connectTimeout: const Duration(seconds: 30),
          receiveTimeout: const Duration(seconds: 30),
          headers: {
            'Accept': 'application/json',
            'Content-Type': 'application/json',
          },
        ),
      );

  Future<List<Mp3QuranReciter>> getReciters({String language = 'fr'}) async {
    final response = await _dio.get(
      '/reciters',
      queryParameters: {'language': language},
    );

    final data = response.data;
    final recitersJson = (data is Map<String, dynamic>)
        ? data['reciters']
        : null;

    if (recitersJson is! List) {
      return [];
    }

    return recitersJson
        .whereType<Map<String, dynamic>>()
        .map(Mp3QuranReciter.fromJson)
        .toList();
  }

  Future<List<Mp3QuranRiwaya>> getRiwayat({String language = 'eng'}) async {
    final response = await _dio.get(
      '/riwayat',
      queryParameters: {'language': language},
    );

    final data = response.data;
    final riwayatJson = (data is Map<String, dynamic>) ? data['riwayat'] : null;

    if (riwayatJson is! List) {
      return [];
    }

    return riwayatJson
        .whereType<Map<String, dynamic>>()
        .map(Mp3QuranRiwaya.fromJson)
        .toList();
  }
}
