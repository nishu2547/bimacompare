import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';

import 'app_language.dart';
import 'firebase_options.dart';
import 'screens/splash_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  runApp(const BimaCompareApp());
}

class BimaCompareApp extends StatelessWidget {
  const BimaCompareApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<String>(
      valueListenable: AppLanguage.selectedCode,
      builder: (context, languageCode, child) {
        return MaterialApp(
          debugShowCheckedModeBanner: false,
          title: 'BimaCompare',
          locale: Locale(languageCode),
          theme: ThemeData(
            colorScheme: ColorScheme.fromSeed(
              seedColor: Colors.blue,
            ),
          ),
          home: const SplashScreen(),
        );
      },
    );
  }
}