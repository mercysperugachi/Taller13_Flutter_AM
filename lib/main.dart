import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart'; 
import 'features/matches/presentation/pages/home_page.dart';

void main() {
  runApp(const MundialApp());
}

class MundialApp extends StatelessWidget {
  const MundialApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Mundial 2026',
      debugShowCheckedModeBanner: false, 
      theme: ThemeData(
        scaffoldBackgroundColor: const Color(0xFFF4F6F9),
        primaryColor: const Color(0xFF38003C),
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF38003C),
          secondary: const Color(0xFF00FF87), 
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFF38003C),
          foregroundColor: Colors.white,
          centerTitle: true,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.vertical(
              bottom: Radius.circular(20),
            ),
          ),
        ),
        // AQUÍ ESTÁ LA CORRECCIÓN: Usamos CardThemeData
        cardTheme: CardThemeData(
          elevation: 4,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          color: Colors.white,
        ),
        useMaterial3: true,
      ),
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: const [
        Locale('es', ''),
      ],
      home: const HomePage(),
    );
  }
}