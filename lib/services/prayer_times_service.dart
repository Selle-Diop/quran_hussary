import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../models/prayer_times.dart';
import '../data/dakar_prayer_times_2025.dart';

class PrayerTimesService extends ChangeNotifier {
  static const String _baseUrl = 'http://api.aladhan.com/v1';
  static const String _storageKey = 'prayer_times_data';
  static const String _lastUpdateKey = 'last_prayer_update';
  
  PrayerTimes? _currentPrayerTimes;
  bool _isLoading = false;
  String? _error;
  
  // Coordonnées par défaut (Dakar, Sénégal)
  double _latitude = 14.6928;
  double _longitude = -17.4467;
  String _city = 'Dakar';
  String _country = 'Senegal';

  // Getters
  PrayerTimes? get currentPrayerTimes => _currentPrayerTimes;
  bool get isLoading => _isLoading;
  String? get error => _error;
  String get city => _city;
  String get country => _country;

  PrayerTimesService() {
    _init();
  }

  Future<void> _init() async {
    await _loadStoredPrayerTimes();
    await _checkAndUpdateIfNeeded();
  }

  // Vérifier si une mise à jour est nécessaire (chaque jeudi)
  Future<void> _checkAndUpdateIfNeeded() async {
    final prefs = await SharedPreferences.getInstance();
    final lastUpdateString = prefs.getString(_lastUpdateKey);
    
    if (lastUpdateString == null) {
      // Première utilisation, récupérer les horaires
      await fetchPrayerTimes();
      return;
    }

    final lastUpdate = DateTime.parse(lastUpdateString);
    final now = DateTime.now();
    
    // Vérifier si c'est jeudi et si la dernière mise à jour était avant ce jeudi
    final lastThursday = _getLastThursday(now);
    
    if (lastUpdate.isBefore(lastThursday)) {
      if (kDebugMode) {
        print('🕌 Mise à jour des horaires de prière nécessaire (dernier jeudi: $lastThursday)');
      }
      await fetchPrayerTimes();
    }
  }

  // Obtenir le dernier jeudi
  DateTime _getLastThursday(DateTime date) {
    final daysSinceThursday = (date.weekday - DateTime.thursday) % 7;
    return DateTime(date.year, date.month, date.day - daysSinceThursday);
  }

  // Récupérer les horaires de prière depuis les données locales
  Future<void> fetchPrayerTimes({DateTime? date}) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final targetDate = date ?? DateTime.now();
      
      if (kDebugMode) {
        print('🕌 Récupération des horaires de prière pour: ${targetDate.day}/${targetDate.month}/${targetDate.year}');
      }

      // Utiliser les données locales de Dakar 2025
      final localData = DakarPrayerTimes2025.getPrayerTimesForDate(targetDate);
      
      if (localData != null) {
        // Créer l'objet PrayerTimes à partir des données locales
        _currentPrayerTimes = PrayerTimes.fromLocalData(localData, targetDate);
        
        // Sauvegarder les données
        await _storePrayerTimes();
        await _updateLastUpdateTime();
        
        if (kDebugMode) {
          print('✅ Horaires de prière chargés depuis les données locales');
        }
      } else {
        // Fallback vers l'API si les données locales ne sont pas disponibles
        await _fetchFromApi(targetDate);
      }
    } catch (e) {
      _error = e.toString();
      if (kDebugMode) {
        print('❌ Erreur lors de la récupération des horaires: $e');
      }
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Fallback vers l'API externe
  Future<void> _fetchFromApi(DateTime targetDate) async {
    final formattedDate = '${targetDate.day.toString().padLeft(2, '0')}-${targetDate.month.toString().padLeft(2, '0')}-${targetDate.year}';
    
    final url = '$_baseUrl/timings/$formattedDate?latitude=$_latitude&longitude=$_longitude&method=2';
    
    if (kDebugMode) {
      print('🔄 Fallback vers API: $url');
    }

    final response = await http.get(Uri.parse(url));
    
    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      
      if (data['code'] == 200) {
        final timings = data['data']['timings'];
        _currentPrayerTimes = PrayerTimes.fromJson(timings, targetDate);
        
        if (kDebugMode) {
          print('✅ Horaires récupérés depuis l\'API');
        }
      } else {
        throw Exception('Erreur API: ${data['status']}');
      }
    } else {
      throw Exception('Erreur HTTP: ${response.statusCode}');
    }
  }

  // Sauvegarder les horaires dans le stockage local
  Future<void> _storePrayerTimes() async {
    if (_currentPrayerTimes == null) return;
    
    final prefs = await SharedPreferences.getInstance();
    final jsonString = json.encode(_currentPrayerTimes!.toJson());
    await prefs.setString(_storageKey, jsonString);
  }

  // Charger les horaires depuis le stockage local
  Future<void> _loadStoredPrayerTimes() async {
    final prefs = await SharedPreferences.getInstance();
    final jsonString = prefs.getString(_storageKey);
    
    if (jsonString != null) {
      try {
        final jsonData = json.decode(jsonString);
        _currentPrayerTimes = PrayerTimes.fromStoredJson(jsonData);
        notifyListeners();
        
        if (kDebugMode) {
          print('📱 Horaires de prière chargés depuis le stockage local');
        }
      } catch (e) {
        if (kDebugMode) {
          print('⚠️ Erreur lors du chargement des horaires stockés: $e');
        }
      }
    }
  }

  // Mettre à jour l'heure de la dernière mise à jour
  Future<void> _updateLastUpdateTime() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_lastUpdateKey, DateTime.now().toIso8601String());
  }

  // Définir la localisation
  Future<void> setLocation(double latitude, double longitude, String city, String country) async {
    _latitude = latitude;
    _longitude = longitude;
    _city = city;
    _country = country;
    
    // Récupérer les nouveaux horaires pour cette localisation
    await fetchPrayerTimes();
  }

  // Forcer la mise à jour des horaires
  Future<void> forceUpdate() async {
    await fetchPrayerTimes();
  }

  // Obtenir les horaires pour une semaine
  Future<List<PrayerTimes>> getWeeklyPrayerTimes() async {
    final List<PrayerTimes> weeklyTimes = [];
    final now = DateTime.now();
    
    for (int i = 0; i < 7; i++) {
      final date = DateTime(now.year, now.month, now.day + i);
      
      try {
        final formattedDate = '${date.day.toString().padLeft(2, '0')}-${date.month.toString().padLeft(2, '0')}-${date.year}';
        final url = '$_baseUrl/timings/$formattedDate?latitude=$_latitude&longitude=$_longitude&method=2';
        
        final response = await http.get(Uri.parse(url));
        
        if (response.statusCode == 200) {
          final data = json.decode(response.body);
          
          if (data['code'] == 200) {
            final timings = data['data']['timings'];
            weeklyTimes.add(PrayerTimes.fromJson(timings, date));
          }
        }
      } catch (e) {
        if (kDebugMode) {
          print('❌ Erreur pour le jour ${date.day}: $e');
        }
      }
    }
    
    return weeklyTimes;
  }

  // Vérifier si c'est l'heure de la prière
  bool isTimeForPrayer() {
    if (_currentPrayerTimes == null) return false;
    
    final now = DateTime.now();
    final prayers = [
      _currentPrayerTimes!.fajr,
      _currentPrayerTimes!.dhuhr,
      _currentPrayerTimes!.asr,
      _currentPrayerTimes!.maghrib,
      _currentPrayerTimes!.isha,
    ];

    for (final prayerTime in prayers) {
      final diff = now.difference(prayerTime).inMinutes.abs();
      if (diff <= 5) { // Dans les 5 minutes de l'heure de prière
        return true;
      }
    }

    return false;
  }

  @override
  void dispose() {
    super.dispose();
  }
}
