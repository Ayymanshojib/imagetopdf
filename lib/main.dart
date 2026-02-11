import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';
import 'presentation/theme/app_theme.dart';
import 'presentation/screens/splash_screen.dart';
import 'core/services/storage_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize services
  await StorageService.instance.init();

  // Request permissions
  await _requestPermissions();

  runApp(const PictoPdfApp());
}

Future<void> _requestPermissions() async {
  await [Permission.storage, Permission.photos].request();
}

class PictoPdfApp extends StatelessWidget {
  const PictoPdfApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'PictoPDF',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      home: const SplashScreen(),
    );
  }
}
