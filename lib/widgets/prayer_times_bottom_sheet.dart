import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/prayer_times_service.dart';
import '../models/prayer_times.dart';
import '../theme/app_theme.dart';

class PrayerTimesBottomSheet extends StatelessWidget {
  const PrayerTimesBottomSheet({Key? key}) : super(key: key);

  static void show(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => const PrayerTimesBottomSheet(),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: MediaQuery.of(context).size.height * 0.7,
      decoration: const BoxDecoration(
        gradient: AppTheme.primaryGradient,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(20),
          topRight: Radius.circular(20),
        ),
      ),
      child: Column(
        children: [
          // Handle bar
          Container(
            margin: const EdgeInsets.only(top: 12),
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: AppTheme.textLight.withOpacity(0.3),
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          
          // Header
          Padding(
            padding: const EdgeInsets.all(20),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Horaires de Prière',
                  style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                    color: AppTheme.textLight,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(
                    Icons.close,
                    color: AppTheme.textLight,
                  ),
                ),
              ],
            ),
          ),
          
          // Prayer times content
          Expanded(
            child: Consumer<PrayerTimesService>(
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

                return _buildPrayerTimesList(context, prayerTimes);
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLoadingState() {
    return const Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          CircularProgressIndicator(
            valueColor: AlwaysStoppedAnimation<Color>(AppTheme.primaryGold),
          ),
          SizedBox(height: 16),
          Text(
            'Chargement des horaires...',
            style: TextStyle(
              color: AppTheme.textLight,
              fontSize: 16,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorState(String error) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.error_outline,
              color: Colors.red,
              size: 48,
            ),
            const SizedBox(height: 16),
            // Text(
            //   'Erreur lors du chargement',
            //   style: Theme.of(context).textTheme.titleLarge?.copyWith(
            //     color: AppTheme.textLight,
            //   ),
            // ),
            const SizedBox(height: 8),
            Text(
              error,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: Colors.red,
                fontSize: 14,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNoDataState() {
    return const Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.access_time,
            color: AppTheme.primaryGold,
            size: 48,
          ),
          SizedBox(height: 16),
          Text(
            'Aucune donnée disponible',
            style: TextStyle(
              color: AppTheme.textLight,
              fontSize: 16,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPrayerTimesList(BuildContext context, PrayerTimes prayerTimes) {
    final nextPrayer = prayerTimes.getNextPrayer();
    final currentPrayer = prayerTimes.getCurrentPrayer();
    
    final prayers = [
      PrayerInfo('Fajr', prayerTimes.fajr, 'الفجر'),
      PrayerInfo('Sunrise', prayerTimes.sunrise ?? prayerTimes.fajr, 'الشروق'),
      PrayerInfo('Dhuhr', prayerTimes.dhuhr, 'الظهر'),
      PrayerInfo('Asr', prayerTimes.asr, 'العصر'),
      PrayerInfo('Maghrib', prayerTimes.maghrib, 'المغرب'),
      PrayerInfo('Isha', prayerTimes.isha, 'العشاء'),
    ];

    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      itemCount: prayers.length + 1, // +1 for date header
      itemBuilder: (context, index) {
        if (index == 0) {
          return _buildDateHeader(context, prayerTimes.date);
        }
        
        final prayer = prayers[index - 1];
        final isNext = nextPrayer.name == prayer.name;
        final isCurrent = currentPrayer?.name == prayer.name;
        
        return _buildPrayerTimeItem(
          context,
          prayer,
          isNext: isNext,
          isCurrent: isCurrent,
        );
      },
    );
  }

  Widget _buildDateHeader(BuildContext context, DateTime date) {
    final months = [
      'Janvier', 'Février', 'Mars', 'Avril', 'Mai', 'Juin',
      'Juillet', 'Août', 'Septembre', 'Octobre', 'Novembre', 'Décembre'
    ];
    
    final days = [
      'Lundi', 'Mardi', 'Mercredi', 'Jeudi', 'Vendredi', 'Samedi', 'Dimanche'
    ];
    
    final dayName = days[date.weekday - 1];
    final monthName = months[date.month - 1];
    
    return Container(
      margin: const EdgeInsets.only(bottom: 20),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.primaryGold.withOpacity(0.2),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppTheme.primaryGold.withOpacity(0.3)),
      ),
      child: Column(
        children: [
          Text(
            '$dayName ${date.day} $monthName ${date.year}',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
              color: AppTheme.textLight,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Dakar, Sénégal',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: AppTheme.textLight.withOpacity(0.8),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPrayerTimeItem(
    BuildContext context,
    PrayerInfo prayer, {
    bool isNext = false,
    bool isCurrent = false,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isNext || isCurrent 
            ? AppTheme.primaryGold.withOpacity(0.2)
            : Colors.white.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isNext || isCurrent 
              ? AppTheme.primaryGold
              : AppTheme.textLight.withOpacity(0.2),
          width: isNext || isCurrent ? 2 : 1,
        ),
      ),
      child: Row(
        children: [
          // Prayer icon
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: isNext || isCurrent 
                  ? AppTheme.primaryGold.withOpacity(0.3)
                  : AppTheme.textLight.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(
              _getPrayerIcon(prayer.name),
              color: isNext || isCurrent 
                  ? AppTheme.primaryGold
                  : AppTheme.textLight,
              size: 20,
            ),
          ),
          const SizedBox(width: 16),
          
          // Prayer info
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      _getPrayerDisplayName(prayer.name),
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: AppTheme.textLight,
                        fontWeight: isNext || isCurrent 
                            ? FontWeight.bold 
                            : FontWeight.w500,
                      ),
                    ),
                    if (isNext)
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                        decoration: BoxDecoration(
                          color: AppTheme.primaryGold,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          'Suivante',
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: AppTheme.darkGreen,
                            fontWeight: FontWeight.bold,
                            fontSize: 10,
                          ),
                        ),
                      ),
                    if (isCurrent)
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                        decoration: BoxDecoration(
                          color: Colors.green,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          'En cours',
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 10,
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  _formatTime(prayer.time),
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    color: isNext || isCurrent 
                        ? AppTheme.primaryGold
                        : AppTheme.textLight,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  IconData _getPrayerIcon(String prayerName) {
    switch (prayerName.toLowerCase()) {
      case 'fajr':
        return Icons.wb_twilight;
      case 'sunrise':
        return Icons.wb_sunny;
      case 'dhuhr':
        return Icons.wb_sunny_outlined;
      case 'asr':
        return Icons.wb_cloudy;
      case 'maghrib':
        return Icons.wb_twilight;
      case 'isha':
        return Icons.nightlight;
      default:
        return Icons.access_time;
    }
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
