import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'screens/new_home_screen.dart';
import 'services/simple_audio_service.dart';
import 'theme/app_theme.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (context) => SimpleAudioService(),
      child: MaterialApp(
        title: 'Quran Hussary',
        theme: AppTheme.lightTheme,
        home: const NewHomeScreen(),
      ),
    );
  }
}
