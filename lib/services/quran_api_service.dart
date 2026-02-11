import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import '../config/api_config.dart';
import '../models/chapter.dart';
import '../models/recitation.dart';
import '../models/verse.dart';

class QuranApiService {
  late Dio _dio;

  QuranApiService() {
    _dio = Dio(
      BaseOptions(
        baseUrl: ApiConfig.baseUrl,
        connectTimeout: const Duration(seconds: 30),
        receiveTimeout: const Duration(seconds: 30),
        headers: {
          'Accept': 'application/json',
          'Content-Type': 'application/json',
        },
      ),
    );
  }

  // Plus besoin d'authentification pour les endpoints publics
  Future<void> authenticate() async {
    // Les endpoints publics de Quran.com ne nécessitent pas d'authentification
    return;
  }

  Future<List<Chapter>> getChapters() async {
    try {
      // Récupérer les chapitres avec les noms traduits en français
      final response = await _dio.get(
        ApiConfig.chaptersEndpoint,
        queryParameters: {'language': 'fr'},
      );
      final List<dynamic> chaptersData = response.data['chapters'];

      return chaptersData.map((json) => Chapter.fromJson(json)).toList();
    } catch (e) {
      throw Exception('Erreur lors de la récupération des sourates: $e');
    }
  }

  Future<List<Recitation>> getRecitations() async {
    try {
      final response = await _dio.get(ApiConfig.recitationsEndpoint);
      final List<dynamic> recitationsData = response.data['recitations'];

      return recitationsData.map((json) => Recitation.fromJson(json)).toList();
    } catch (e) {
      throw Exception('Erreur lors de la récupération des récitations: $e');
    }
  }

  Future<String?> getChapterAudioUrl(int chapterId) async {
    try {
      if (kDebugMode) {
        print('🔍 Recherche URL audio pour sourate $chapterId...');
      }

      // Utiliser l'endpoint public de chapter_recitations
      final response = await _dio.get(
        '${ApiConfig.chapterRecitationsEndpoint}/${ApiConfig.hussaryRecitationId}',
        queryParameters: {'chapter_number': chapterId},
      );

      if (kDebugMode) {
        print('📡 Réponse API: ${response.statusCode}');
      }

      final audioFiles = response.data['audio_files'];
      if (audioFiles != null && audioFiles.isNotEmpty) {
        final url = audioFiles[0]['audio_url'];
        if (kDebugMode) {
          print('✅ URL Quran.com trouvée: $url');
        }
        return url;
      }

      // Fallback vers EveryAyah si l'API Quran.com ne retourne pas d'URL
      final fallbackUrl = _getEveryAyahUrl(chapterId);
      if (kDebugMode) {
        print('🔄 Fallback vers EveryAyah: $fallbackUrl');
      }
      return fallbackUrl;
    } catch (e) {
      if (kDebugMode) {
        print('❌ Erreur API Quran.com: $e');
      }
      // En cas d'erreur, utiliser EveryAyah comme fallback
      final fallbackUrl = _getEveryAyahUrl(chapterId);
      if (kDebugMode) {
        print('🔄 Fallback vers EveryAyah après erreur: $fallbackUrl');
      }
      return fallbackUrl;
    }
  }

  String _getEveryAyahUrl(int chapterId) {
    // Format QuranicAudio: https://download.quranicaudio.com/quran/mahmood_khaleel_al-husaree/001.mp3
    final chapterString = chapterId.toString().padLeft(3, '0');
    return '${ApiConfig.everyAyahBaseUrl}/$chapterString.mp3';
  }

  Future<List<Verse>> getVersesByChapter(
    int chapterId, {
    bool withAudio = false,
  }) async {
    try {
      final queryParams = <String, dynamic>{
        'language': 'ar',
        'words': true,
        'translations': '131', // French translation
      };

      if (withAudio) {
        queryParams['audio'] = ApiConfig.hussaryRecitationId;
      }

      final response = await _dio.get(
        '${ApiConfig.versesEndpoint}/$chapterId',
        queryParameters: queryParams,
      );

      final List<dynamic> versesData = response.data['verses'];
      return versesData.map((json) => Verse.fromJson(json)).toList();
    } catch (e) {
      throw Exception('Erreur lors de la récupération des versets: $e');
    }
  }

  Future<Map<String, dynamic>> getChapterInfo(int chapterId) async {
    try {
      final response = await _dio.get(
        '${ApiConfig.chaptersEndpoint}/$chapterId',
      );
      return response.data['chapter'];
    } catch (e) {
      throw Exception('Erreur lors de la récupération des informations: $e');
    }
  }

  void dispose() {
    // Plus de client OAuth à fermer
  }
}
