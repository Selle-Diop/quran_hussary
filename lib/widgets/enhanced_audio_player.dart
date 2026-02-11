import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:quran_hussary_app/services/enhanced_audio_service.dart';
import '../services/simple_audio_service.dart';

class EnhancedAudioPlayer extends StatelessWidget {
  const EnhancedAudioPlayer({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<EnhancedAudioService>(
      builder: (context, audioService, child) {
        final currentChapter = audioService.currentChapter;

        if (currentChapter == null) {
          return const SizedBox.shrink();
        }

        return Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Colors.green.shade50, Colors.white],
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.1),
                blurRadius: 10,
                offset: const Offset(0, -3),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Chapter info with teaching mode indicator
              Row(
                children: [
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
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            color: Colors.green,
                          ),
                        ),
                        const SizedBox(height: 4),
                        // Nom anglais / translittération en bas
                        Text(
                          currentChapter.nameSimple,
                          style: const TextStyle(
                            fontSize: 16,
                            color: Colors.grey,
                          ),
                        ),
                        if (audioService.isTeachingMode) ...[
                          const SizedBox(height: 4),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.orange.shade100,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              'Mode Muʿallim - Verset ${audioService.currentVerseIndex + 1}',
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.orange.shade800,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  // Sleep timer indicator
                  if (audioService.remainingSleepTime != null)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.blue.shade100,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.timer,
                            size: 16,
                            color: Colors.blue.shade700,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            audioService.formatDuration(
                              audioService.remainingSleepTime!,
                            ),
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.blue.shade700,
                              fontWeight: FontWeight.w500,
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
                    data: SliderTheme.of(context).copyWith(
                      thumbShape: const RoundSliderThumbShape(
                        enabledThumbRadius: 8,
                      ),
                      trackHeight: 6,
                      overlayShape: const RoundSliderOverlayShape(
                        overlayRadius: 16,
                      ),
                    ),
                    child: Slider(
                      value: audioService.duration.inMilliseconds > 0
                          ? audioService.position.inMilliseconds.toDouble()
                          : 0,
                      max: audioService.duration.inMilliseconds.toDouble(),
                      activeColor: Colors.green,
                      inactiveColor: Colors.grey[300],
                      onChanged: (value) {
                        audioService.seek(
                          Duration(milliseconds: value.toInt()),
                        );
                      },
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          audioService.formatDuration(audioService.position),
                          style: const TextStyle(
                            fontSize: 14,
                            color: Colors.grey,
                          ),
                        ),
                        Text(
                          audioService.formatDuration(audioService.duration),
                          style: const TextStyle(
                            fontSize: 14,
                            color: Colors.grey,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 20),

              // Control buttons
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  // Previous/Skip back
                  IconButton(
                    onPressed: audioService.isTeachingMode
                        ? () => audioService.skipToPrevious()
                        : () => audioService.seek(
                            Duration(
                              seconds: (audioService.position.inSeconds - 10)
                                  .clamp(0, audioService.duration.inSeconds),
                            ),
                          ),
                    icon: Icon(
                      audioService.isTeachingMode
                          ? Icons.skip_previous
                          : Icons.replay_10,
                    ),
                    iconSize: 32,
                    color: Colors.grey[600],
                  ),

                  // Stop
                  IconButton(
                    onPressed: () => audioService.stop(),
                    icon: const Icon(Icons.stop),
                    iconSize: 32,
                    color: Colors.grey[600],
                  ),

                  // Play/Pause
                  Container(
                    decoration: const BoxDecoration(
                      color: Colors.green,
                      shape: BoxShape.circle,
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
                              width: 28,
                              height: 28,
                              child: CircularProgressIndicator(
                                strokeWidth: 3,
                                valueColor: AlwaysStoppedAnimation<Color>(
                                  Colors.white,
                                ),
                              ),
                            )
                          : Icon(
                              audioService.isPlaying
                                  ? Icons.pause
                                  : Icons.play_arrow,
                              color: Colors.white,
                            ),
                      iconSize: 36,
                    ),
                  ),

                  // Next/Skip forward
                  IconButton(
                    onPressed: audioService.isTeachingMode
                        ? () => audioService.skipToNext()
                        : () => audioService.seek(
                            Duration(
                              seconds: (audioService.position.inSeconds + 10)
                                  .clamp(0, audioService.duration.inSeconds),
                            ),
                          ),
                    icon: Icon(
                      audioService.isTeachingMode
                          ? Icons.skip_next
                          : Icons.forward_10,
                    ),
                    iconSize: 32,
                    color: Colors.grey[600],
                  ),

                  // Settings menu
                  PopupMenuButton<String>(
                    icon: Icon(Icons.more_vert, color: Colors.grey[600]),
                    onSelected: (value) =>
                        _handleMenuAction(context, audioService, value),
                    itemBuilder: (context) => [
                      PopupMenuItem(
                        value: 'teaching_mode',
                        child: Row(
                          children: [
                            Icon(
                              audioService.isTeachingMode
                                  ? Icons.school
                                  : Icons.school_outlined,
                              color: audioService.isTeachingMode
                                  ? Colors.orange
                                  : Colors.grey,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              audioService.isTeachingMode
                                  ? 'Mode Normal'
                                  : 'Mode Muʿallim',
                            ),
                          ],
                        ),
                      ),
                      const PopupMenuItem(
                        value: 'sleep_timer',
                        child: Row(
                          children: [
                            Icon(Icons.timer, color: Colors.blue),
                            SizedBox(width: 8),
                            Text('Minuteur d\'arrêt'),
                          ],
                        ),
                      ),
                      if (audioService.isTeachingMode)
                        const PopupMenuItem(
                          value: 'repeat_settings',
                          child: Row(
                            children: [
                              Icon(Icons.repeat, color: Colors.purple),
                              SizedBox(width: 8),
                              Text('Paramètres répétition'),
                            ],
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  void _handleMenuAction(
    BuildContext context,
    EnhancedAudioService audioService,
    String action,
  ) {
    switch (action) {
      case 'teaching_mode':
        audioService.setTeachingMode(!audioService.isTeachingMode);
        break;
      case 'sleep_timer':
        _showSleepTimerDialog(context, audioService);
        break;
      case 'repeat_settings':
        _showRepeatSettingsDialog(context, audioService);
        break;
    }
  }

  void _showSleepTimerDialog(
    BuildContext context,
    EnhancedAudioService audioService,
  ) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Minuteur d\'arrêt'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              title: const Text('15 minutes'),
              onTap: () {
                audioService.setSleepTimer(const Duration(minutes: 15));
                Navigator.pop(context);
              },
            ),
            ListTile(
              title: const Text('30 minutes'),
              onTap: () {
                audioService.setSleepTimer(const Duration(minutes: 30));
                Navigator.pop(context);
              },
            ),
            ListTile(
              title: const Text('1 heure'),
              onTap: () {
                audioService.setSleepTimer(const Duration(hours: 1));
                Navigator.pop(context);
              },
            ),
            ListTile(
              title: const Text('Désactiver'),
              onTap: () {
                audioService.setSleepTimer(null);
                Navigator.pop(context);
              },
            ),
          ],
        ),
      ),
    );
  }

  void _showRepeatSettingsDialog(
    BuildContext context,
    EnhancedAudioService audioService,
  ) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Paramètres de répétition'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Répéter chaque verset: ${audioService.verseRepeatCount} fois',
            ),
            Slider(
              value: audioService.verseRepeatCount.toDouble(),
              min: 1,
              max: 10,
              divisions: 9,
              onChanged: (value) {
                audioService.setVerseRepeatCount(value.toInt());
              },
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Fermer'),
          ),
        ],
      ),
    );
  }
}
