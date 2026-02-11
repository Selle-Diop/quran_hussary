import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/simple_audio_service.dart';
import '../theme/app_theme.dart';

class SimpleAudioPlayer extends StatelessWidget {
  const SimpleAudioPlayer({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<SimpleAudioService>(
      builder: (context, audioService, child) {
        final currentChapter = audioService.currentChapter;

        if (currentChapter == null) {
          return const SizedBox.shrink();
        }

        return Container(
          padding: const EdgeInsets.all(20),
          decoration: const BoxDecoration(
            gradient: AppTheme.primaryGradient,
            borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Chapter info
              Row(
                children: [
                  Container(
                    width: 60,
                    height: 60,
                    decoration: AppTheme.goldDecoration,
                    child: const Icon(
                      Icons.menu_book,
                      color: Colors.white,
                      size: 30,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Nom français en haut
                        Text(
                          currentChapter.translatedName.isNotEmpty
                              ? currentChapter.translatedName
                              : currentChapter.nameSimple,
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: AppTheme.textLight,
                          ),
                        ),
                        const SizedBox(height: 4),
                        // Nom anglais (translittération) en bas
                        Text(
                          currentChapter.nameSimple,
                          style: const TextStyle(
                            fontSize: 14,
                            color: AppTheme.textLight,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 20),

              // Progress bar
              Column(
                children: [
                  SliderTheme(
                    data: AppTheme.sliderTheme,
                    child: Slider(
                      value: audioService.duration.inMilliseconds > 0
                          ? audioService.position.inMilliseconds
                                .toDouble()
                                .clamp(
                                  0.0,
                                  audioService.duration.inMilliseconds
                                      .toDouble(),
                                )
                          : 0.0,
                      max: audioService.duration.inMilliseconds > 0
                          ? audioService.duration.inMilliseconds.toDouble()
                          : 1.0,
                      onChanged: (value) {
                        audioService.seek(
                          Duration(milliseconds: value.toInt()),
                        );
                      },
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          audioService.formatDuration(audioService.position),
                          style: const TextStyle(
                            fontSize: 12,
                            color: AppTheme.textLight,
                          ),
                        ),
                        Text(
                          audioService.formatDuration(audioService.duration),
                          style: const TextStyle(
                            fontSize: 12,
                            color: AppTheme.textLight,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 20),

              // Controls
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  // Previous button
                  IconButton(
                    onPressed: audioService.canPlayPrevious
                        ? () => audioService.playPrevious()
                        : null,
                    icon: const Icon(Icons.skip_previous),
                    iconSize: 32,
                    color: audioService.canPlayPrevious
                        ? AppTheme.textLight
                        : AppTheme.textLight.withOpacity(0.3),
                  ),

                  // Stop button
                  IconButton(
                    onPressed: () => audioService.stop(),
                    icon: const Icon(Icons.stop),
                    iconSize: 28,
                    color: AppTheme.textLight,
                  ),

                  // Play/Pause button
                  Container(
                    decoration: const BoxDecoration(
                      gradient: AppTheme.goldGradient,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: Color(0x4DD4AF37),
                          blurRadius: 8,
                          offset: Offset(0, 3),
                        ),
                      ],
                    ),
                    child: IconButton(
                      onPressed: audioService.isLoading
                          ? null
                          : () {
                              if (audioService.isPlaying) {
                                audioService.pause();
                              } else {
                                audioService.play();
                              }
                            },
                      icon: audioService.isLoading
                          ? const SizedBox(
                              width: 24,
                              height: 24,
                              child: CircularProgressIndicator(
                                color: Colors.white,
                                strokeWidth: 2,
                              ),
                            )
                          : Icon(
                              audioService.isPlaying
                                  ? Icons.pause
                                  : Icons.play_arrow,
                              color: Colors.white,
                            ),
                      iconSize: 32,
                    ),
                  ),

                  // Volume button
                  IconButton(
                    onPressed: () {
                      // Volume control placeholder
                    },
                    icon: const Icon(Icons.volume_up),
                    iconSize: 28,
                    color: AppTheme.textLight,
                  ),

                  // Next button
                  IconButton(
                    onPressed: audioService.canPlayNext
                        ? () => audioService.playNext()
                        : null,
                    icon: const Icon(Icons.skip_next),
                    iconSize: 32,
                    color: audioService.canPlayNext
                        ? AppTheme.textLight
                        : AppTheme.textLight.withOpacity(0.3),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}
