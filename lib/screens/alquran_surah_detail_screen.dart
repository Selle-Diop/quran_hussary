import 'package:flutter/material.dart';
import 'package:just_audio/just_audio.dart';
import '../models/alquran_models.dart';
import '../services/alquran_api_service.dart';
import '../theme/app_theme.dart';

class AlQuranSurahDetailScreen extends StatefulWidget {
  final int surahId;
  final String language;
  final String? title;

  const AlQuranSurahDetailScreen({
    super.key,
    required this.surahId,
    required this.language,
    this.title,
  });

  @override
  State<AlQuranSurahDetailScreen> createState() =>
      _AlQuranSurahDetailScreenState();
}

class _AlQuranSurahDetailScreenState extends State<AlQuranSurahDetailScreen> {
  final AlQuranApiService _api = AlQuranApiService();
  final AudioPlayer _audioPlayer = AudioPlayer();

  Future<AlQuranSurahDetail>? _future;
  String? _selectedAudioId;

  @override
  void initState() {
    super.initState();
    _future = _api.getSurahDetail(widget.surahId, language: widget.language);
  }

  @override
  void dispose() {
    _audioPlayer.dispose();
    super.dispose();
  }

  Future<void> _ensureAudioSource(AlQuranSurahDetail surah) async {
    if (surah.audio.isEmpty) return;

    final selectedId = _selectedAudioId ?? surah.audio.first.id;
    final option = surah.audio.cast<AlQuranAudioOption?>().firstWhere(
      (o) => o?.id == selectedId,
      orElse: () => null,
    );
    final url = option?.url ?? surah.audio.first.url;
    if (url.isEmpty) return;

    if (_selectedAudioId == null) {
      setState(() {
        _selectedAudioId = option?.id ?? surah.audio.first.id;
      });
    }

    final currentUri = _audioPlayer.audioSource is UriAudioSource
        ? (_audioPlayer.audioSource as UriAudioSource).uri.toString()
        : null;
    if (currentUri == url) return;

    await _audioPlayer.setAudioSource(AudioSource.uri(Uri.parse(url)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.title ?? 'Sourate ${widget.surahId}'),
        backgroundColor: AppTheme.darkGreen,
        foregroundColor: Colors.white,
      ),
      body: FutureBuilder<AlQuranSurahDetail>(
        future: _future,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(color: AppTheme.primaryGold),
            );
          }

          if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Text(
                  'Erreur: ${snapshot.error}',
                  textAlign: TextAlign.center,
                ),
              ),
            );
          }

          final surah = snapshot.data;
          if (surah == null) {
            return const Center(child: Text('Aucune donnée'));
          }

          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: surah.verses.length + 1,
            separatorBuilder: (_, __) => const SizedBox(height: 12),
            itemBuilder: (context, index) {
              if (index == 0) {
                return Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.grey.shade100,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.grey.shade300),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        surah.name,
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          color: AppTheme.darkGreen,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        '${surah.transliteration} • ${surah.translation}',
                        style: TextStyle(
                          color: Colors.grey.shade700,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        '${surah.type} • ${surah.totalVerses} versets',
                        style: TextStyle(color: Colors.grey.shade700),
                      ),
                      if (surah.audio.isNotEmpty) ...[
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Expanded(
                              child: DropdownButtonFormField<String>(
                                value:
                                    (_selectedAudioId != null &&
                                        surah.audio.any(
                                          (o) => o.id == _selectedAudioId,
                                        ))
                                    ? _selectedAudioId
                                    : surah.audio.first.id,
                                isExpanded: true,
                                items: surah.audio
                                    .map(
                                      (o) => DropdownMenuItem<String>(
                                        value: o.id,
                                        child: Text(o.reciter),
                                      ),
                                    )
                                    .toList(),
                                onChanged: (v) async {
                                  if (v == null) return;
                                  setState(() {
                                    _selectedAudioId = v;
                                  });
                                  await _audioPlayer.stop();
                                  await _ensureAudioSource(surah);
                                },
                                decoration: const InputDecoration(
                                  labelText: 'Récitateur (audio)',
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            StreamBuilder<PlayerState>(
                              stream: _audioPlayer.playerStateStream,
                              builder: (context, stateSnap) {
                                final state = stateSnap.data;
                                final processing = state?.processingState;
                                final isLoading =
                                    processing == ProcessingState.loading ||
                                    processing == ProcessingState.buffering;
                                final isPlaying = state?.playing == true;

                                return Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    IconButton(
                                      onPressed: isLoading
                                          ? null
                                          : () async {
                                              await _ensureAudioSource(surah);
                                              if (_audioPlayer.playing) {
                                                await _audioPlayer.pause();
                                              } else {
                                                await _audioPlayer.play();
                                              }
                                            },
                                      icon: isLoading
                                          ? const SizedBox(
                                              width: 18,
                                              height: 18,
                                              child: CircularProgressIndicator(
                                                strokeWidth: 2,
                                                color: AppTheme.darkGreen,
                                              ),
                                            )
                                          : Icon(
                                              isPlaying
                                                  ? Icons.pause
                                                  : Icons.play_arrow,
                                              color: AppTheme.darkGreen,
                                            ),
                                    ),
                                    IconButton(
                                      onPressed: () => _audioPlayer.stop(),
                                      icon: const Icon(
                                        Icons.stop,
                                        color: AppTheme.darkGreen,
                                      ),
                                    ),
                                  ],
                                );
                              },
                            ),
                          ],
                        ),
                      ],
                    ],
                  ),
                );
              }

              final v = surah.verses[index - 1];
              return Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.grey.shade200),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.03),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: AppTheme.primaryGold,
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Text(
                            '${v.id}',
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Text(
                          widget.language.toUpperCase(),
                          style: TextStyle(
                            color: Colors.grey.shade600,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Text(
                      v.text,
                      textDirection: TextDirection.rtl,
                      style: const TextStyle(
                        fontSize: 20,
                        height: 1.8,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      v.translation,
                      style: TextStyle(
                        fontSize: 15,
                        height: 1.5,
                        color: Colors.grey.shade800,
                      ),
                    ),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }
}
