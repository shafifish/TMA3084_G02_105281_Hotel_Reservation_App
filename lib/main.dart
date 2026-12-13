import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

import 'ai/firebase_ai_service.dart';
import 'app_theme.dart';
import 'auth/auth_service.dart';
import 'data/hotel_repository.dart';
import 'firebase_options.dart';
import 'screens/home_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // The MapTiler key comes from .env, which git ignores.
  await dotenv.load(fileName: '.env');

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  runApp(const HotelApp());
}

class HotelApp extends StatelessWidget {
  const HotelApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Hotel Seri Pandan',
      debugShowCheckedModeBanner: false,
      theme: buildHotelTheme(),
      home: HomeScreen(
        auth: FirebaseAuthService(),
        repository: FirestoreHotelRepository(),
        ai: FirebaseAiService(),
      ),
    );
  }
}
