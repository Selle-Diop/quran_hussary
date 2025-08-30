import 'package:flutter/material.dart';

class AppUtils {
  static void showSnackBar(BuildContext context, String message, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? Colors.red : Colors.green,
        behavior: SnackBarBehavior.floating,
        margin: const EdgeInsets.all(16),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
        ),
      ),
    );
  }

  static String formatFileSize(int bytes) {
    if (bytes < 1024) return '$bytes B';
    if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(1)} KB';
    if (bytes < 1024 * 1024 * 1024) return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
    return '${(bytes / (1024 * 1024 * 1024)).toStringAsFixed(1)} GB';
  }

  static String formatDuration(Duration duration) {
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

  static Color getChapterColor(int chapterNumber) {
    // Different colors for different parts of the Quran
    if (chapterNumber <= 30) return Colors.green.shade600;
    if (chapterNumber <= 60) return Colors.blue.shade600;
    if (chapterNumber <= 90) return Colors.purple.shade600;
    return Colors.orange.shade600;
  }

  static String getChapterDescription(int versesCount) {
    if (versesCount == 1) return '1 verset';
    return '$versesCount versets';
  }

  static IconData getPlayIcon(bool isPlaying, bool isLoading) {
    if (isLoading) return Icons.hourglass_empty;
    return isPlaying ? Icons.pause_circle_filled : Icons.play_circle_filled;
  }
}
