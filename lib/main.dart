import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'services/simple_audio_service.dart';
import 'services/reciters_service.dart';
import 'services/prayer_times_service.dart';
import 'screens/new_home_screen.dart';
import 'theme/app_theme.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (context) => SimpleAudioService()),
        ChangeNotifierProvider(create: (context) => RecitersService()),
        ChangeNotifierProvider(create: (context) => PrayerTimesService()),
      ],
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'Quran Hussary',
        theme: AppTheme.lightTheme,
        home: const NewHomeScreen(),
      ),
    );
  }
}
