import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/prayer_times_service.dart';
import '../models/prayer_times.dart';
import '../theme/app_theme.dart';

class NextPrayerWidget extends StatelessWidget {
  const NextPrayerWidget({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Consumer<PrayerTimesService>(
      builder: (context, prayerService, child) {
        if (prayerService.isLoading) {
          return _buildLoadingState();
        }

        if (prayerService.error != null) {
          return _buildErrorState(prayerService.error!);
        }

        final prayerTimes = prayerService.currentPrayerTimes;
        if (prayerTimes == null) {
          return _buildNoDataState();
        }

        final nextPrayer = prayerTimes.getNextPrayer();
        if (nextPrayer.name.isEmpty) {
          return _buildNoNextPrayerState();
        }

        return _buildNextPrayerCard(context, nextPrayer, prayerTimes);
      },
    );
  }

  Widget _buildLoadingState() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppTheme.primaryGold.withOpacity(0.3)),
      ),
      child: const Row(
        children: [
          SizedBox(
            width: 20,
            height: 20,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              valueColor: AlwaysStoppedAnimation<Color>(AppTheme.primaryGold),
            ),
          ),
          SizedBox(width: 12),
          Text(
            'Chargement des horaires...',
            style: TextStyle(
              color: AppTheme.textLight,
              fontSize: 14,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorState(String error) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.red.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.red.withOpacity(0.3)),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.error_outline,
            color: Colors.red,
            size: 20,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              'Erreur: $error',
              style: const TextStyle(
                color: Colors.red,
                fontSize: 14,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNoDataState() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppTheme.primaryGold.withOpacity(0.3)),
      ),
      child: const Row(
        children: [
          Icon(
            Icons.access_time,
            color: AppTheme.primaryGold,
            size: 20,
          ),
          SizedBox(width: 12),
          Text(
            'Aucune donnée disponible',
            style: TextStyle(
              color: AppTheme.textLight,
              fontSize: 14,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNoNextPrayerState() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppTheme.primaryGold.withOpacity(0.3)),
      ),
      child: const Row(
        children: [
          Icon(
            Icons.check_circle,
            color: AppTheme.primaryGold,
            size: 20,
          ),
          SizedBox(width: 12),
          Text(
            'Toutes les prières sont terminées',
            style: TextStyle(
              color: AppTheme.textLight,
              fontSize: 14,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNextPrayerCard(BuildContext context, PrayerInfo nextPrayer, PrayerTimes prayerTimes) {
    final timeUntil = nextPrayer.time.difference(DateTime.now());
    final hours = timeUntil.inHours;
    final minutes = timeUntil.inMinutes % 60;
    
    String timeUntilText;
    if (hours > 0) {
      timeUntilText = '${hours}h ${minutes}min';
    } else if (minutes > 0) {
      timeUntilText = '${minutes}min';
    } else {
      timeUntilText = 'Maintenant';
    }

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            AppTheme.primaryGold.withOpacity(0.2),
            AppTheme.darkGreen.withOpacity(0.1),
          ],
        ),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppTheme.primaryGold.withOpacity(0.5)),
      ),
      child: Row(
        children: [
          // Icône de prière
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: AppTheme.primaryGold.withOpacity(0.2),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.access_time,
              color: AppTheme.primaryGold,
              size: 20,
            ),
          ),
          const SizedBox(width: 16),
          // Informations de la prière
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Prochaine prière',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: AppTheme.textLight.withOpacity(0.8),
                      ),
                    ),
                    Text(
                      timeUntilText,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: AppTheme.primaryGold,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      _getPrayerDisplayName(nextPrayer.name),
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: AppTheme.textLight,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      _formatTime(nextPrayer.time),
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: AppTheme.primaryGold,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _getPrayerDisplayName(String prayerName) {
    switch (prayerName.toLowerCase()) {
      case 'fajr':
        return 'Fajr';
      case 'sunrise':
        return 'Lever du soleil';
      case 'dhuhr':
        return 'Dhuhr';
      case 'asr':
        return 'Asr';
      case 'maghrib':
        return 'Maghrib';
      case 'isha':
        return 'Isha';
      default:
        return prayerName;
    }
  }

  String _formatTime(DateTime time) {
    return '${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}';
  }
}
