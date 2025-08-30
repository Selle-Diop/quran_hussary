class PrayerTimes {
  final DateTime fajr;
  final DateTime? sunrise;
  final DateTime dhuhr;
  final DateTime asr;
  final DateTime maghrib;
  final DateTime isha;
  final DateTime date;

  PrayerTimes({
    required this.fajr,
     this.sunrise,
    required this.dhuhr,
    required this.asr,
    required this.maghrib,
    required this.isha,
    required this.date,
  });

  factory PrayerTimes.fromJson(Map<String, dynamic> json, DateTime date) {
    return PrayerTimes(
      fajr: _parseTime(json['Fajr'], date),
      sunrise: _parseTime(json['Sunrise'], date),
      dhuhr: _parseTime(json['Dhuhr'], date),
      asr: _parseTime(json['Asr'], date),
      maghrib: _parseTime(json['Maghrib'], date),
      isha: _parseTime(json['Isha'], date),
      date: date,
    );
  }

  static DateTime _parseTime(String timeString, DateTime date) {
    final parts = timeString.split(':');
    final hour = int.parse(parts[0]);
    final minute = int.parse(parts[1]);
    
    return DateTime(date.year, date.month, date.day, hour, minute);
  }

  Map<String, dynamic> toJson() {
    return {
      'fajr': _formatTime(fajr),
      'sunrise': _formatTime(sunrise!),
      'dhuhr': _formatTime(dhuhr),
      'asr': _formatTime(asr),
      'maghrib': _formatTime(maghrib),
      'isha': _formatTime(isha),
      'date': date.toIso8601String(),
    };
  }

  factory PrayerTimes.fromStoredJson(Map<String, dynamic> json) {
    return PrayerTimes(
      fajr: DateTime.parse(json['fajr']),
      sunrise: DateTime.parse(json['sunrise']),
      dhuhr: DateTime.parse(json['dhuhr']),
      asr: DateTime.parse(json['asr']),
      maghrib: DateTime.parse(json['maghrib']),
      isha: DateTime.parse(json['isha']),
      date: DateTime.parse(json['date']),
    );
  }

  // Créer depuis les données locales de Dakar
  factory PrayerTimes.fromLocalData(Map<String, String> localData, DateTime date) {
    return PrayerTimes(
      fajr: _parseTimeForDate(localData['fajr']!, date),
      sunrise: _parseTimeForDate(localData['sunrise']!, date),
      dhuhr: _parseTimeForDate(localData['dhuhr']!, date),
      asr: _parseTimeForDate(localData['asr']!, date),
      maghrib: _parseTimeForDate(localData['maghrib']!, date),
      isha: _parseTimeForDate(localData['isha']!, date),
      date: date,
    );
  }

  // Fonction utilitaire pour parser l'heure au format HH:MM
  static DateTime _parseTimeForDate(String timeString, DateTime date) {
    final parts = timeString.split(':');
    final hour = int.parse(parts[0]);
    final minute = int.parse(parts[1]);
    
    return DateTime(date.year, date.month, date.day, hour, minute);
  }

  String _formatTime(DateTime time) {
    return time.toIso8601String();
  }

  String getFormattedTime(DateTime time) {
    return '${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}';
  }

  // Obtenir la prochaine prière
  PrayerInfo getNextPrayer() {
    final now = DateTime.now();
    final prayers = [
      PrayerInfo('Fajr', fajr, 'الفجر'),
      PrayerInfo('Sunrise', sunrise!, 'الشروق'),
      PrayerInfo('Dhuhr', dhuhr, 'الظهر'),
      PrayerInfo('Asr', asr, 'العصر'),
      PrayerInfo('Maghrib', maghrib, 'المغرب'),
      PrayerInfo('Isha', isha, 'العشاء'),
    ];

    for (final prayer in prayers) {
      if (prayer.time.isAfter(now)) {
        return prayer;
      }
    }

    // Si aucune prière aujourd'hui, retourner Fajr du lendemain
    final tomorrow = DateTime(now.year, now.month, now.day + 1);
    return PrayerInfo('Fajr', DateTime(tomorrow.year, tomorrow.month, tomorrow.day, fajr.hour, fajr.minute), 'الفجر');
  }

  // Obtenir la prière actuelle
  PrayerInfo? getCurrentPrayer() {
    final now = DateTime.now();
    final prayers = [
      PrayerInfo('Fajr', fajr, 'الفجر'),
      PrayerInfo('Sunrise', sunrise!, 'الشروق'),
      PrayerInfo('Dhuhr', dhuhr, 'الظهر'),
      PrayerInfo('Asr', asr, 'العصر'),
      PrayerInfo('Maghrib', maghrib, 'المغرب'),
      PrayerInfo('Isha', isha, 'العشاء'),
    ];

    for (int i = prayers.length - 1; i >= 0; i--) {
      if (prayers[i].time.isBefore(now) || prayers[i].time.isAtSameMomentAs(now)) {
        return prayers[i];
      }
    }

    return null;
  }
}

class PrayerInfo {
  final String name;
  final DateTime time;
  final String arabicName;

  PrayerInfo(this.name, this.time, this.arabicName);
}
