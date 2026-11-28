import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'data/app_repository.dart';
import 'firebase_options.dart';
import 'views/splash_screen.dart';
import 'widgets/widgets.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  await FirebaseMessaging.instance.requestPermission(
    alert: true,
    badge: true,
    sound: true,
  );

  String? token = await FirebaseMessaging.instance.getToken();

  debugPrint('TOKEN FCM: $token');

  runApp(const SplitFlowApp());
}

class SplitFlowApp extends StatelessWidget {
  const SplitFlowApp({super.key});

  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: AppRepository.instance,
        builder: (context, _) => MaterialApp(
          title: 'SplitFlow',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light,
          darkTheme: AppTheme.dark,
          themeMode: AppRepository.instance.themeMode,
          home: const SplashScreen(),
        ),
      );
}
