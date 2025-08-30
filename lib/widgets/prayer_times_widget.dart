import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/prayer_times_service.dart';
import '../theme/app_theme.dart';
import '../models/prayer_times.dart';

class PrayerTimesWidget extends StatelessWidget {
  const PrayerTimesWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<PrayerTimesService>(
      builder: (context, prayerService, child) {
        if (prayerService.isLoading) {
          return const _LoadingWidget();
        }

        if (prayerService.error != null) {
          return _ErrorWidget(
            error: prayerService.error!,
            onRetry: () => prayerService.forceUpdate(),
          );
        }

        if (prayerService.currentPrayerTimes == null) {
          return const _NoDataWidget();
        }

        return _PrayerTimesDisplay(
          prayerTimes: prayerService.currentPrayerTimes!,
          city: prayerService.city,
        );
      },
    );
  }
}

class _LoadingWidget extends StatelessWidget {
  const _LoadingWidget();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: AppTheme.cardDecoration,
      child: const Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          CircularProgressIndicator(
            color: AppTheme.primaryGold,
          ),
          SizedBox(height: 12),
          Text(
            'تحميل أوقات الصلاة...',
            style: TextStyle(
              fontSize: 16,
              color: AppTheme.textPrimary,
              fontFamily: 'Amiri',
            ),
          ),
        ],
      ),
    );
  }
}

class _ErrorWidget extends StatelessWidget {
  final String error;
  final VoidCallback onRetry;

  const _ErrorWidget({
    required this.error,
    required this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: AppTheme.cardDecoration,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(
            Icons.error_outline,
            color: Colors.red,
            size: 32,
          ),
          const SizedBox(height: 8),
          const Text(
            'خطأ في تحميل أوقات الصلاة',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: AppTheme.textPrimary,
              fontFamily: 'Amiri',
            ),
          ),
          const SizedBox(height: 8),
          ElevatedButton.icon(
            onPressed: onRetry,
            icon: const Icon(Icons.refresh),
            label: const Text('إعادة المحاولة'),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.primaryGold,
              foregroundColor: Colors.white,
            ),
          ),
        ],
      ),
    );
  }
}

class _NoDataWidget extends StatelessWidget {
  const _NoDataWidget();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: AppTheme.cardDecoration,
      child: const Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.access_time,
            color: AppTheme.textSecondary,
            size: 32,
          ),
          SizedBox(height: 8),
          Text(
            'لا توجد بيانات أوقات الصلاة',
            style: TextStyle(
              fontSize: 16,
              color: AppTheme.textPrimary,
              fontFamily: 'Amiri',
            ),
          ),
        ],
      ),
    );
  }
}

class _PrayerTimesDisplay extends StatelessWidget {
  final PrayerTimes prayerTimes;
  final String city;

  const _PrayerTimesDisplay({
    required this.prayerTimes,
    required this.city,
  });

  @override
  Widget build(BuildContext context) {
    final nextPrayer = prayerTimes.getNextPrayer();
    final currentPrayer = prayerTimes.getCurrentPrayer();

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: AppTheme.cardDecoration,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // En-tête
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: AppTheme.goldDecoration,
                child: const Icon(
                  Icons.access_time,
                  color: Colors.white,
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'أوقات الصلاة',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: AppTheme.textPrimary,
                        fontFamily: 'Amiri',
                      ),
                    ),
                    Text(
                      city,
                      style: const TextStyle(
                        fontSize: 14,
                        color: AppTheme.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          
          const SizedBox(height: 16),
          
          // Prochaine prière
          if (nextPrayer != null) ...[
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                gradient: AppTheme.primaryGradient,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.notifications_active,
                    color: AppTheme.textLight,
                    size: 20,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'الصلاة القادمة: ${nextPrayer.arabicName}',
                    style: const TextStyle(
                      fontSize: 14,
                      color: AppTheme.textLight,
                      fontWeight: FontWeight.w500,
                      fontFamily: 'Amiri',
                    ),
                  ),
                  const Spacer(),
                  Text(
                    prayerTimes.getFormattedTime(nextPrayer.time),
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.textLight,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
          ],
          
          // Liste des prières
          _PrayerTimeItem(
            arabicName: 'Fadjar',
            englishName: 'Fajr',
            time: prayerTimes.fajr,
            isNext: nextPrayer?.name == 'Fajr',
            isCurrent: currentPrayer?.name == 'Fajr',
          ),
          // _PrayerTimeItem(
          //   arabicName: 'الشروق',
          //   englishName: 'Sunrise',
          //   time: prayerTimes.sunrise,
          //   isNext: nextPrayer?.name == 'Sunrise',
          //   isCurrent: currentPrayer?.name == 'Sunrise',
          // ),
          _PrayerTimeItem(
            arabicName: 'Tisbar',
            englishName: 'Dhuhr',
            time: prayerTimes.dhuhr,
            isNext: nextPrayer?.name == 'Dhuhr',
            isCurrent: currentPrayer?.name == 'Dhuhr',
          ),
          _PrayerTimeItem(
            arabicName: 'Takussan',
            englishName: 'Asr',
            time: prayerTimes.asr,
            isNext: nextPrayer?.name == 'Asr',
            isCurrent: currentPrayer?.name == 'Asr',
          ),
          _PrayerTimeItem(
            arabicName: 'Timis',
            englishName: 'Maghrib',
            time: prayerTimes.maghrib,
            isNext: nextPrayer?.name == 'Maghrib',
            isCurrent: currentPrayer?.name == 'Maghrib',
          ),
          _PrayerTimeItem(
            arabicName: 'Gewe',
            englishName: 'Isha',
            time: prayerTimes.isha,
            isNext: nextPrayer?.name == 'Isha',
            isCurrent: currentPrayer?.name == 'Isha',
          ),
        ],
      ),
    );
  }
}

class _PrayerTimeItem extends StatelessWidget {
  final String arabicName;
  final String englishName;
  final DateTime time;
  final bool isNext;
  final bool isCurrent;

  const _PrayerTimeItem({
    required this.arabicName,
    required this.englishName,
    required this.time,
    this.isNext = false,
    this.isCurrent = false,
  });

  @override
  Widget build(BuildContext context) {
    final formattedTime = '${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}';
    
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 4),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: isNext 
            ? AppTheme.primaryGold.withOpacity(0.1)
            : isCurrent 
                ? AppTheme.darkGreen.withOpacity(0.1)
                : Colors.transparent,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: isNext 
              ? AppTheme.primaryGold
              : isCurrent 
                  ? AppTheme.darkGreen
                  : Colors.transparent,
          width: 1,
        ),
      ),
      child: Row(
        children: [
          if (isNext) ...[
            const Icon(
              Icons.schedule,
              color: AppTheme.primaryGold,
              size: 16,
            ),
            const SizedBox(width: 8),
          ] else if (isCurrent) ...[
            const Icon(
              Icons.circle,
              color: AppTheme.darkGreen,
              size: 16,
            ),
            const SizedBox(width: 8),
          ],
          Expanded(
            child: Text(
              arabicName,
              style: TextStyle(
                fontSize: 16,
                fontWeight: isNext || isCurrent ? FontWeight.bold : FontWeight.normal,
                color: isNext 
                    ? AppTheme.primaryGold
                    : isCurrent 
                        ? AppTheme.darkGreen
                        : AppTheme.textPrimary,
                fontFamily: 'Amiri',
              ),
            ),
          ),
          Text(
            formattedTime,
            style: TextStyle(
              fontSize: 16,
              fontWeight: isNext || isCurrent ? FontWeight.bold : FontWeight.normal,
              color: isNext 
                  ? AppTheme.primaryGold
                  : isCurrent 
                      ? AppTheme.darkGreen
                      : AppTheme.textPrimary,
            ),
          ),
        ],
      ),
    );
  }
}
