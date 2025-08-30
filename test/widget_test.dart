// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter_test/flutter_test.dart';
import 'package:quran_hussary_app/services/enhanced_audio_service.dart';

import 'package:quran_hussary_app/main.dart';

void main() {
  testWidgets('App loads correctly', (WidgetTester tester) async {
    // Create a mock audio handler for testing
    final mockAudioHandler = EnhancedAudioService();
    
    // Build our app and trigger a frame.
    await tester.pumpWidget(MyApp());

    // Verify that the app title is present
    expect(find.text('القرآن الكريم'), findsOneWidget);
    
    // Clean up
    mockAudioHandler.dispose();
  });
}
