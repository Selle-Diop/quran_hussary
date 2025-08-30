class AppConstants {
  static const String appName = 'Quran Hussary';
  static const String appVersion = '1.0.0';
  
  // UI Constants
  static const double defaultPadding = 16.0;
  static const double smallPadding = 8.0;
  static const double largePadding = 24.0;
  
  // Audio Constants
  static const Duration seekDuration = Duration(seconds: 10);
  static const double defaultVolume = 0.8;
  
  // Cache Settings
  static const String cacheKeyPrefix = 'chapter_';
  static const int maxCacheSize = 1024 * 1024 * 1024; // 1GB
  
  // Sleep Timer Options (in minutes)
  static const List<int> sleepTimerOptions = [15, 30, 60, 90, 120];
  
  // Tanzil Credit
  static const String tanzilCredit = 'Source: Tanzil.net – CC-BY 3.0';
  
  // Notification Settings
  static const String notificationChannelId = 'com.quran.hussary.audio';
  static const String notificationChannelName = 'Quran Audio';
  
  // Récitateurs Al-Hussary disponibles
  static const Map<String, ReciterInfo> hussaryReciters = {
    'hussary_64': ReciterInfo(
      id: 'hussary_64',
      name: 'Mahmoud Khalil Al-Hussary',
      description: 'Récitation classique (64kbps)',
      baseUrl: 'https://download.quranicaudio.com/quran/mahmood_khaleel_al-husaree',
    ),
    'hussary_128': ReciterInfo(
      id: 'hussary_128',
      name: 'Al-Hussary Haute Qualité',
      description: 'Haute qualité (128kbps)',
      baseUrl: 'https://server8.mp3quran.net/bna',
    ),
    'hussary_murattal': ReciterInfo(
      id: 'hussary_murattal',
      name: 'Al-Hussary Murattal',
      description: 'Style Murattal (lent et clair)',
      baseUrl: 'https://server11.mp3quran.net/husary',
    ),
    'hussary_mujawwad': ReciterInfo(
      id: 'hussary_mujawwad',
      name: 'Al-Hussary Mujawwad',
      description: 'Style Mujawwad (mélodique)',
      baseUrl: 'https://server6.mp3quran.net/husary_mujawwad',
    ),
  };
}

class ReciterInfo {
  final String id;
  final String name;
  final String description;
  final String baseUrl;
  
  const ReciterInfo({
    required this.id,
    required this.name,
    required this.description,
    required this.baseUrl,
  });
}
