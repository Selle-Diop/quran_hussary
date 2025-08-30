import 'package:dio/dio.dart';
import '../config/api_config.dart';

class TanzilService {
  late Dio _dio;

  TanzilService() {
    _dio = Dio(BaseOptions(
      baseUrl: ApiConfig.tanzilBaseUrl,
      connectTimeout: const Duration(seconds: 30),
      receiveTimeout: const Duration(seconds: 30),
    ));
  }

  Future<String> getChapterText(int chapterId, {String textType = 'uthmani'}) async {
    try {
      final response = await _dio.get(
        '${textType}_$chapterId.txt',
      );
      
      return response.data as String;
    } catch (e) {
      throw Exception('Erreur lors de la récupération du texte Tanzil: $e');
    }
  }

  Future<List<String>> getVerseTexts(int chapterId, {String textType = 'uthmani'}) async {
    try {
      final chapterText = await getChapterText(chapterId, textType: textType);
      return chapterText.split('\n').where((line) => line.trim().isNotEmpty).toList();
    } catch (e) {
      throw Exception('Erreur lors de la récupération des versets: $e');
    }
  }

  String getTanzilCredit() {
    return 'Source: Tanzil.net – CC-BY 3.0';
  }
}
