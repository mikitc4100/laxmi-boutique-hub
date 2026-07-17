import 'package:flutter/material.dart';
import 'package:laxmi_boutique/screens/home_screen.dart';
import 'package:laxmi_boutique/services/backend_service.dart';
import 'package:laxmi_boutique/services/notification_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await BackendService.initialize();

  await NotificationService.instance.init();

  runApp(const LaxmiBoutiqueApp());
}

class LaxmiBoutiqueApp extends StatelessWidget {
  const LaxmiBoutiqueApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Laxmi Boutique',
      theme: ThemeData(
        primarySwatch: Colors.pink,
        scaffoldBackgroundColor: const Color(0xfff8f8f8),
      ),
      home: const HomeScreen(),
    );
  }
}