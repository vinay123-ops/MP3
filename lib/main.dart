import 'package:flutter/material.dart';
import 'package:just_audio_background/just_audio_background.dart';

import 'services/audio_manager.dart'; 
import 'services/local_data_service.dart'; // NEW IMPORT
import 'screens/music_screen.dart'; 

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  await JustAudioBackground.init(
    androidNotificationChannelId: 'com.vibe.app.audio',
    androidNotificationChannelName: 'Vibe Playback',
    androidNotificationOngoing: true,
    androidShowNotificationBadge: true,
  );

  await LocalDataService.init(); // INITIALIZE LOCAL DATABASE
  AudioManager.instance.init();

  runApp(const VibeApp());
}

class VibeApp extends StatelessWidget {
  const VibeApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Vibe',
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark().copyWith(
        scaffoldBackgroundColor: const Color(0xFF09090B),
        primaryColor: const Color(0xFFF43F5E),
        colorScheme: const ColorScheme.dark(
          primary: Color(0xFFF43F5E),
          secondary: Color(0xFFFB7185),
        ),
      ),
      // Set the Music Screen as the only screen in the app
      home: const MusicScreen(), 
    );
  }
}