import 'package:flutter/foundation.dart';
import 'package:just_audio/just_audio.dart';
import 'package:path_provider/path_provider.dart';
import 'dart:io';
import 'package:dio/dio.dart';
import 'package:audio_session/audio_session.dart';
import '../models/chapter.dart';
import '../services/quran_api_service.dart';
import '../config/api_config.dart';

class SimpleAudioService extends ChangeNotifier {
  final AudioPlayer _audioPlayer = AudioPlayer();
  final QuranApiService _apiService = QuranApiService();
  final Dio _downloadDio = Dio();

  bool _isPlaying = false;
  bool _isLoading = false;
  Duration _duration = Duration.zero;
  Duration _position = Duration.zero;
  Chapter? _currentChapter;
  List<Chapter> _chapters = [];
  String? _selectedServer;
  String? _selectedReciterName;

  // Getters
  bool get isPlaying => _isPlaying;
  bool get isLoading => _isLoading;
  Duration get duration => _duration;
  Duration get position => _position;
  Chapter? get currentChapter => _currentChapter;
  List<Chapter> get chapters => _chapters;
  String? get selectedServer => _selectedServer;
  String? get selectedReciterName => _selectedReciterName;

  SimpleAudioService() {
    _init();
  }

  Future<void> _init() async {
    // Initialize audio session first
    try {
      final session = await AudioSession.instance;
      await session.configure(const AudioSessionConfiguration.music());

      // Handle noisy events (e.g., headphones unplugged)
      session.becomingNoisyEventStream.listen((_) {
        _audioPlayer.pause();
      });

      // Handle interruptions (phone calls, other audio apps)
      session.interruptionEventStream.listen((event) {
        if (event.begin) {
          _audioPlayer.pause();
        }
      });

      // Warm-up player with a dummy source to ensure initialization
      await _audioPlayer.setAudioSource(
        AudioSource.uri(
          Uri.parse('https://www.soundjay.com/misc/sounds/bell-ringing-05.wav'),
        ),
      );
      await _audioPlayer.stop();

      if (kDebugMode) {
        print('🔊 Audio session et player initialisés');
      }
    } catch (e) {
      if (kDebugMode) {
        print('⚠️ Erreur initialisation audio/session: $e');
      }
    }

    // Initialize API service
    await _apiService.authenticate();

    // Setup audio player listeners
    _audioPlayer.playerStateStream.listen((state) {
      _isPlaying = state.playing;
      _isLoading =
          state.processingState == ProcessingState.loading ||
          state.processingState == ProcessingState.buffering;

      if (kDebugMode) {
        print(
          '🎵 État audio: playing=${state.playing}, processing=${state.processingState}',
        );
      }

      // Lorsque la sourate est terminée, lancer automatiquement la suivante
      if (state.processingState == ProcessingState.completed) {
        // Ne pas await pour ne pas bloquer le stream
        playNext();
      }

      notifyListeners();
    });

    _audioPlayer.durationStream.listen((duration) {
      _duration = duration ?? Duration.zero;
      if (kDebugMode && duration != null) {
        print('⏱️ Durée audio: ${formatDuration(duration)}');
      }
      notifyListeners();
    });

    _audioPlayer.positionStream.listen((position) {
      _position = position;
      notifyListeners();
    });
  }

  Future<void> playChapter(Chapter chapter) async {
    _currentChapter = chapter;
    _isLoading = true;
    notifyListeners();

    try {
      if (kDebugMode) {
        print('🎵 Tentative de lecture du chapitre: ${chapter.nameSimple}');
      }

      final localPath = await getLocalChapterPath(chapter);
      final localFile = localPath != null ? File(localPath) : null;

      if (localFile != null && await localFile.exists()) {
        if (kDebugMode) {
          print('📁 Lecture locale: ${localFile.path}');
        }
        await _audioPlayer.setAudioSource(AudioSource.file(localFile.path));
      } else {
        final audioUrl = _getAudioUrl(chapter.id);

        if (kDebugMode) {
          print('🔗 URL audio obtenue: $audioUrl');
        }

        await _audioPlayer.setAudioSource(AudioSource.uri(Uri.parse(audioUrl)));
      }

      if (kDebugMode) {
        print('🎶 Source audio définie, volume: ${_audioPlayer.volume}');
      }

      // S'assurer que le volume est correct
      if (_audioPlayer.volume == 0.0) {
        await _audioPlayer.setVolume(1.0);
        if (kDebugMode) {
          print('🔊 Volume ajusté à 1.0');
        }
      }

      _isLoading = false;
      notifyListeners();

      // Attendre que l'audio soit prêt
      await Future.delayed(Duration(milliseconds: 500));

      await _audioPlayer.play();

      if (kDebugMode) {
        print('🎶 Commande play envoyée');
      }
    } catch (e) {
      _isLoading = false;
      notifyListeners();
      if (kDebugMode) {
        print('❌ Erreur lors de la lecture: $e');
      }
      rethrow;
    }
  }

  Future<void> play() async {
    try {
      if (kDebugMode) {
        print('🎵 SimpleAudioService: Tentative de lecture...');
        print('🎵 État actuel: ${_audioPlayer.playerState}');
        print('🎵 Volume: ${_audioPlayer.volume}');
        print('🎵 Position: ${_audioPlayer.position}');
        print('🎵 Durée: ${_audioPlayer.duration}');
      }

      // Vérifier et ajuster le volume
      if (_audioPlayer.volume == 0.0) {
        await _audioPlayer.setVolume(1.0);
        if (kDebugMode) {
          print('🔊 Volume ajusté à 1.0');
        }
      }

      await _audioPlayer.play();
      _isPlaying = true;
      notifyListeners();

      if (kDebugMode) {
        print('✅ SimpleAudioService: Lecture démarrée');
        print('🎵 Nouvel état: ${_audioPlayer.playerState}');
      }
    } catch (e) {
      if (kDebugMode) {
        print('❌ SimpleAudioService: Erreur lecture: $e');
      }
      rethrow;
    }
  }

  Future<void> pause() async {
    if (kDebugMode) {
      print('⏸️ Pause demandé');
    }
    await _audioPlayer.pause();
  }

  Future<void> stop() async {
    await _audioPlayer.stop();
    _position = Duration.zero;
    _currentChapter = null;
    notifyListeners();
  }

  Future<void> seek(Duration position) async {
    await _audioPlayer.seek(position);
  }

  void setChaptersList(List<Chapter> chapters) {
    _chapters = chapters;
    notifyListeners();
  }

  Future<void> playNext() async {
    if (_currentChapter == null || _chapters.isEmpty) return;

    final currentIndex = _chapters.indexWhere(
      (chapter) => chapter.id == _currentChapter!.id,
    );
    if (currentIndex != -1 && currentIndex < _chapters.length - 1) {
      final nextChapter = _chapters[currentIndex + 1];
      await playChapter(nextChapter);
    }
  }

  Future<void> playPrevious() async {
    if (_currentChapter == null || _chapters.isEmpty) return;

    final currentIndex = _chapters.indexWhere(
      (chapter) => chapter.id == _currentChapter!.id,
    );
    if (currentIndex > 0) {
      final previousChapter = _chapters[currentIndex - 1];
      await playChapter(previousChapter);
    }
  }

  bool get canPlayNext {
    if (_currentChapter == null || _chapters.isEmpty) return false;
    final currentIndex = _chapters.indexWhere(
      (chapter) => chapter.id == _currentChapter!.id,
    );
    return currentIndex != -1 && currentIndex < _chapters.length - 1;
  }

  bool get canPlayPrevious {
    if (_currentChapter == null || _chapters.isEmpty) return false;
    final currentIndex = _chapters.indexWhere(
      (chapter) => chapter.id == _currentChapter!.id,
    );
    return currentIndex > 0;
  }

  // Cache management (simplified - no actual cache for now)
  Future<void> clearCache() async {
    // Placeholder for cache clearing functionality
    // In the simple version, we don't have actual caching
  }

  Future<void> downloadChapter(Chapter chapter) async {
    final url = _getAudioUrl(chapter.id);
    final path = await getLocalChapterPath(chapter);
    if (path == null) {
      throw Exception('Serveur audio non défini');
    }

    final file = File(path);
    if (await file.exists()) {
      return;
    }

    final partialFile = File('$path.part');

    await file.parent.create(recursive: true);
    if (await partialFile.exists()) {
      await partialFile.delete();
    }

    await _downloadDio.download(url, partialFile.path);

    if (await file.exists()) {
      await file.delete();
    }
    await partialFile.rename(file.path);
  }

  Future<bool> isChapterCached(Chapter chapter) async {
    final path = await getLocalChapterPath(chapter);
    if (path == null) return false;
    return File(path).exists();
  }

  Future<String?> getLocalChapterPath(Chapter chapter) async {
    final server = _selectedServer;
    if (server == null || server.isEmpty) return null;

    final normalized = server.endsWith('/') ? server : '$server/';
    final serverKey = _sanitizeForPath(normalized);
    final dir = await getApplicationDocumentsDirectory();

    final chapterString = chapter.id.toString().padLeft(3, '0');
    return '${dir.path}/downloads/$serverKey/$chapterString.mp3';
  }

  String _sanitizeForPath(String input) {
    final encoded = Uri.encodeComponent(input);
    return encoded.replaceAll('%', '_');
  }

  String _getAudioUrl(int chapterId) {
    final chapterString = chapterId.toString().padLeft(3, '0');

    final server = _selectedServer;
    if (server != null && server.isNotEmpty) {
      final normalized = server.endsWith('/') ? server : '$server/';
      return '${normalized}$chapterString.mp3';
    }

    return '${ApiConfig.everyAyahBaseUrl}/$chapterString.mp3';
  }

  void setReciterServer({required String server, String? reciterName}) {
    _selectedServer = server;
    _selectedReciterName = reciterName;
    notifyListeners();
  }

  String formatDuration(Duration duration) {
    String twoDigits(int n) => n.toString().padLeft(2, '0');
    final hours = duration.inHours;
    final minutes = duration.inMinutes.remainder(60);
    final seconds = duration.inSeconds.remainder(60);

    if (hours > 0) {
      return '${twoDigits(hours)}:${twoDigits(minutes)}:${twoDigits(seconds)}';
    } else {
      return '${twoDigits(minutes)}:${twoDigits(seconds)}';
    }
  }

  @override
  void dispose() {
    _audioPlayer.dispose();
    _apiService.dispose();
    super.dispose();
  }
}
