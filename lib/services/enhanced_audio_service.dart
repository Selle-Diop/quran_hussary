import 'package:just_audio/just_audio.dart';
import 'package:audio_service/audio_service.dart';
import 'package:audio_session/audio_session.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_cache_manager/flutter_cache_manager.dart';
import '../models/chapter.dart';
import '../models/verse.dart';
import '../services/quran_api_service.dart';

class EnhancedAudioService extends BaseAudioHandler with ChangeNotifier {
  final AudioPlayer _audioPlayer = AudioPlayer();
  final QuranApiService _apiService = QuranApiService();
  final DefaultCacheManager _cacheManager = DefaultCacheManager();

  bool _isPlaying = false;
  bool _isLoading = false;
  Duration _duration = Duration.zero;
  Duration _position = Duration.zero;
  Chapter? _currentChapter;
  List<Chapter> _chapters = [];
  List<Verse>? _currentVerses;
  int _currentVerseIndex = 0;

  // Mode Muʿallim
  bool _isTeachingMode = false;
  int _verseRepeatCount = 1;
  int _currentRepeat = 0;
  Duration _pauseBetweenVerses = const Duration(seconds: 2);

  // Sleep timer
  Duration? _sleepTimer;
  DateTime? _sleepStartTime;

  // Getters
  bool get isPlaying => _isPlaying;
  bool get isLoading => _isLoading;
  Duration get duration => _duration;
  Duration get position => _position;
  Chapter? get currentChapter => _currentChapter;
  List<Chapter> get chapters => _chapters;
  List<Verse>? get currentVerses => _currentVerses;
  int get currentVerseIndex => _currentVerseIndex;
  bool get isTeachingMode => _isTeachingMode;
  int get verseRepeatCount => _verseRepeatCount;
  Duration? get sleepTimer => _sleepTimer;
  Duration? get remainingSleepTime {
    if (_sleepTimer == null || _sleepStartTime == null) return null;
    final elapsed = DateTime.now().difference(_sleepStartTime!);
    final remaining = _sleepTimer! - elapsed;
    return remaining.isNegative ? Duration.zero : remaining;
  }

  EnhancedAudioService() {
    _init();
  }

  Future<void> _init() async {
    // Initialize audio session
    final session = await AudioSession.instance;
    await session.configure(const AudioSessionConfiguration.music());

    // Initialize API service
    await _apiService.authenticate();

    // Setup audio player listeners
    _audioPlayer.playerStateStream.listen((state) {
      _isPlaying = state.playing;
      _isLoading =
          state.processingState == ProcessingState.loading ||
          state.processingState == ProcessingState.buffering;
      notifyListeners();
      _updateMediaItem();
    });

    _audioPlayer.durationStream.listen((duration) {
      _duration = duration ?? Duration.zero;
      notifyListeners();
    });

    _audioPlayer.positionStream.listen((position) {
      _position = position;
      notifyListeners();
      _checkSleepTimer();
    });

    _audioPlayer.playerStateStream.listen((state) {
      if (state.processingState == ProcessingState.completed) {
        _onTrackCompleted();
      }
    });
  }

  Future<void> playChapter(Chapter chapter, {bool fromCache = false}) async {
    try {
      _isLoading = true;
      _currentChapter = chapter;
      notifyListeners();

      String? audioUrl;
      if (fromCache) {
        // Try to get from cache first
        final cacheFile = await _cacheManager.getFileFromCache(
          'chapter_${chapter.id}',
        );
        if (cacheFile != null) {
          audioUrl = cacheFile.file.path;
        }
      }

      if (audioUrl == null) {
        audioUrl = await _apiService.getChapterAudioUrl(chapter.id);
        if (audioUrl == null) {
          throw Exception('URL audio non disponible');
        }
      }

      if (_isTeachingMode) {
        await _setupTeachingMode(chapter);
      } else {
        await _audioPlayer.setUrl(audioUrl);
        await _audioPlayer.play();
      }

      _updateMediaItem();
    } catch (e) {
      _isLoading = false;
      notifyListeners();
      if (kDebugMode) {
        print('Erreur lors de la lecture: $e');
      }
    }
  }

  // Gestion de la liste de chapitres (pour suivant / précédent)
  void setChaptersList(List<Chapter> chapters) {
    _chapters = chapters;
    notifyListeners();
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

  Future<void> playNextChapter() async {
    if (_currentChapter == null || _chapters.isEmpty) return;

    final currentIndex = _chapters.indexWhere(
      (chapter) => chapter.id == _currentChapter!.id,
    );
    if (currentIndex != -1 && currentIndex < _chapters.length - 1) {
      final nextChapter = _chapters[currentIndex + 1];
      await playChapter(nextChapter);
    }
  }

  Future<void> playPreviousChapter() async {
    if (_currentChapter == null || _chapters.isEmpty) return;

    final currentIndex = _chapters.indexWhere(
      (chapter) => chapter.id == _currentChapter!.id,
    );
    if (currentIndex > 0) {
      final previousChapter = _chapters[currentIndex - 1];
      await playChapter(previousChapter);
    }
  }

  Future<void> _setupTeachingMode(Chapter chapter) async {
    try {
      _currentVerses = await _apiService.getVersesByChapter(
        chapter.id,
        withAudio: true,
      );
      _currentVerseIndex = 0;
      _currentRepeat = 0;
      await _playCurrentVerse();
    } catch (e) {
      throw Exception(
        'Erreur lors de la configuration du mode enseignement: $e',
      );
    }
  }

  Future<void> _playCurrentVerse() async {
    if (_currentVerses == null ||
        _currentVerseIndex >= _currentVerses!.length) {
      return;
    }

    final verse = _currentVerses![_currentVerseIndex];
    if (verse.audio?.url != null) {
      await _audioPlayer.setUrl(verse.audio!.url);
      await _audioPlayer.play();
    }
  }

  void _onTrackCompleted() {
    if (_isTeachingMode) {
      _handleTeachingModeCompletion();
    } else {
      // Mode normal - arrêter la lecture
      _isPlaying = false;
      _position = Duration.zero;
      notifyListeners();
    }
  }

  Future<void> _handleTeachingModeCompletion() async {
    _currentRepeat++;

    if (_currentRepeat < _verseRepeatCount) {
      // Répéter le même verset
      await Future.delayed(_pauseBetweenVerses);
      await _playCurrentVerse();
    } else {
      // Passer au verset suivant
      _currentRepeat = 0;
      _currentVerseIndex++;

      if (_currentVerseIndex < _currentVerses!.length) {
        await Future.delayed(_pauseBetweenVerses);
        await _playCurrentVerse();
      } else {
        // Fin de la sourate
        _isPlaying = false;
        notifyListeners();
      }
    }
  }

  // Audio Service methods
  @override
  Future<void> play() async {
    await _audioPlayer.play();
  }

  @override
  Future<void> pause() async {
    await _audioPlayer.pause();
  }

  @override
  Future<void> stop() async {
    await _audioPlayer.stop();
    _position = Duration.zero;
    _currentChapter = null;
    _currentVerses = null;
    _sleepTimer = null;
    _sleepStartTime = null;
    notifyListeners();
  }

  @override
  Future<void> seek(Duration position) async {
    await _audioPlayer.seek(position);
  }

  @override
  Future<void> skipToNext() async {
    if (_isTeachingMode && _currentVerses != null) {
      if (_currentVerseIndex < _currentVerses!.length - 1) {
        _currentVerseIndex++;
        _currentRepeat = 0;
        await _playCurrentVerse();
      }
    } else {
      await playNextChapter();
    }
  }

  @override
  Future<void> skipToPrevious() async {
    if (_isTeachingMode && _currentVerses != null) {
      if (_currentVerseIndex > 0) {
        _currentVerseIndex--;
        _currentRepeat = 0;
        await _playCurrentVerse();
      }
    } else {
      await playPreviousChapter();
    }
  }

  // Teaching mode controls
  void setTeachingMode(bool enabled) {
    _isTeachingMode = enabled;
    notifyListeners();
  }

  void setVerseRepeatCount(int count) {
    _verseRepeatCount = count;
    notifyListeners();
  }

  void setPauseBetweenVerses(Duration pause) {
    _pauseBetweenVerses = pause;
    notifyListeners();
  }

  // Sleep timer
  void setSleepTimer(Duration? duration) {
    _sleepTimer = duration;
    _sleepStartTime = duration != null ? DateTime.now() : null;
    notifyListeners();
  }

  void _checkSleepTimer() {
    if (_sleepTimer != null && _sleepStartTime != null) {
      final elapsed = DateTime.now().difference(_sleepStartTime!);
      if (elapsed >= _sleepTimer!) {
        pause();
        _sleepTimer = null;
        _sleepStartTime = null;
        notifyListeners();
      }
    }
  }

  // Cache management
  Future<void> downloadChapter(Chapter chapter) async {
    try {
      final audioUrl = await _apiService.getChapterAudioUrl(chapter.id);
      if (audioUrl != null) {
        await _cacheManager.downloadFile(
          audioUrl,
          key: 'chapter_${chapter.id}',
        );
      }
    } catch (e) {
      throw Exception('Erreur lors du téléchargement: $e');
    }
  }

  Future<bool> isChapterCached(Chapter chapter) async {
    final cacheFile = await _cacheManager.getFileFromCache(
      'chapter_${chapter.id}',
    );
    return cacheFile != null;
  }

  Future<void> clearCache() async {
    await _cacheManager.emptyCache();
  }

  void _updateMediaItem() {
    if (_currentChapter != null) {
      final chapter = _currentChapter!;
      final frenchTitle = chapter.translatedName.isNotEmpty
          ? chapter.translatedName
          : chapter.nameSimple;

      mediaItem.add(
        MediaItem(
          id: chapter.id.toString(),
          // Titre en français pour les contrôles système
          title: frenchTitle,
          artist: 'Mahmoud Khalil Al-Hussary',
          album: 'Coran • Quran',
          duration: _duration,
          artUri: Uri.parse(
            'https://example.com/quran_cover.jpg',
          ), // URL de l'image
          extras: {
            'chapter_id': chapter.id,
            'verses_count': chapter.versesCount,
            'name_english': chapter.nameSimple,
          },
        ),
      );
    }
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
  Future<void> onTaskRemoved() async {
    await stop();
  }

  @override
  void dispose() {
    _audioPlayer.dispose();
    _apiService.dispose();
    super.dispose();
  }
}
