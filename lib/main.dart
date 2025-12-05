import 'package:flutter/material.dart';
import 'screens/splash_redirect.dart';
import 'screens/UI/app_theme.dart';

void main() {
  runApp(const VetWebApp());
}

class VetWebApp extends StatelessWidget {
  const VetWebApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Veterinaria DB (Mock)',
      theme: buildVetTheme(),
      home: const SplashRedirect(), // main solo redirige
    );
  }
}
