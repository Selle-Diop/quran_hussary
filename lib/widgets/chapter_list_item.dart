import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/chapter.dart';
import '../services/simple_audio_service.dart';

class ChapterListItem extends StatefulWidget {
  final Chapter chapter;

  const ChapterListItem({super.key, required this.chapter});

  @override
  State<ChapterListItem> createState() => _ChapterListItemState();
}

class _ChapterListItemState extends State<ChapterListItem> {
  bool _isDownloaded = false;
  bool _isDownloading = false;
  String? _lastServer;

  @override
  void initState() {
    super.initState();
    _checkDownloadStatus();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final audioService = context.read<SimpleAudioService>();
    final server = audioService.selectedServer;
    if (server != _lastServer) {
      _lastServer = server;
      _checkDownloadStatus();
    }
  }

  Future<void> _checkDownloadStatus() async {
    final audioService = context.read<SimpleAudioService>();
    final isDownloaded = await audioService.isChapterCached(widget.chapter);
    if (mounted) {
      setState(() {
        _isDownloaded = isDownloaded;
      });
    }
  }

  Future<void> _downloadChapter() async {
    setState(() {
      _isDownloading = true;
    });

    try {
      final audioService = context.read<SimpleAudioService>();
      await audioService.downloadChapter(widget.chapter);
      setState(() {
        _isDownloaded = true;
        _isDownloading = false;
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('${widget.chapter.translatedName} téléchargée'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      setState(() {
        _isDownloading = false;
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Erreur de téléchargement: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<SimpleAudioService>(
      builder: (context, audioService, child) {
        final server = audioService.selectedServer;
        if (server != _lastServer) {
          _lastServer = server;
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (!mounted) return;
            _checkDownloadStatus();
          });
        }

        final isCurrentChapter =
            audioService.currentChapter?.id == widget.chapter.id;
        final isPlaying = isCurrentChapter && audioService.isPlaying;

        return Card(
          margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
          elevation: isCurrentChapter ? 4 : 2,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
            side: isCurrentChapter
                ? BorderSide(color: Colors.green.shade300, width: 2)
                : BorderSide.none,
          ),
          child: InkWell(
            borderRadius: BorderRadius.circular(12),
            onTap: () async {
              if (!isCurrentChapter) {
                try {
                  await audioService.playChapter(widget.chapter);
                } catch (e) {
                  if (mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('Erreur de lecture: $e'),
                        backgroundColor: Colors.red,
                      ),
                    );
                  }
                }
              }
            },
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  // Chapter number
                  Container(
                    width: 50,
                    height: 50,
                    decoration: BoxDecoration(
                      color: isCurrentChapter ? Colors.green : Colors.grey[200],
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Center(
                      child: Text(
                        widget.chapter.id.toString(),
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: isCurrentChapter
                              ? Colors.white
                              : Colors.grey[700],
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(width: 16),

                  // Chapter info
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Français en haut
                        Text(
                          widget.chapter.translatedName.isNotEmpty
                              ? widget.chapter.translatedName
                              : widget.chapter.nameSimple,
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: isCurrentChapter
                                ? Colors.green
                                : Colors.black87,
                          ),
                        ),
                        const SizedBox(height: 4),
                        // Anglais / translittération en dessous
                        Text(
                          widget.chapter.nameSimple,
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.grey[600],
                          ),
                        ),
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            Icon(
                              Icons.format_list_numbered,
                              size: 14,
                              color: Colors.grey[500],
                            ),
                            const SizedBox(width: 4),
                            Text(
                              '${widget.chapter.versesCount} versets',
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.grey[500],
                              ),
                            ),
                            if (_isDownloaded) ...[
                              const SizedBox(width: 12),
                              Icon(
                                Icons.download_done,
                                size: 14,
                                color: Colors.green[600],
                              ),
                              const SizedBox(width: 4),
                              Text(
                                'Hors ligne',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: Colors.green[600],
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ],
                    ),
                  ),

                  // Action buttons
                  Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Play/Pause button
                      IconButton(
                        onPressed: () async {
                          try {
                            if (isCurrentChapter && isPlaying) {
                              await audioService.pause();
                            } else if (isCurrentChapter && !isPlaying) {
                              await audioService.play();
                            } else {
                              await audioService.playChapter(widget.chapter);
                            }
                          } catch (e) {
                            if (mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text('Erreur de lecture: $e'),
                                  backgroundColor: Colors.red,
                                ),
                              );
                            }
                          }
                        },
                        icon: Icon(
                          isCurrentChapter && isPlaying
                              ? Icons.pause_circle_filled
                              : Icons.play_circle_filled,
                          color: Colors.green,
                          size: 36,
                        ),
                      ),

                      // Download button
                      if (!_isDownloaded)
                        IconButton(
                          onPressed: _isDownloading ? null : _downloadChapter,
                          icon: _isDownloading
                              ? const SizedBox(
                                  width: 20,
                                  height: 20,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                  ),
                                )
                              : Icon(
                                  Icons.download,
                                  color: Colors.grey[600],
                                  size: 20,
                                ),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
