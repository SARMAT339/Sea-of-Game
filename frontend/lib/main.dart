
import 'package:flutter/material.dart';
import 'screens/store_screen.dart';

void main() {
  runApp(const SeaOfGamesApp());
}

class SeaOfGamesApp extends StatelessWidget {
  const SeaOfGamesApp({super.key});

  @override
  Widget build(BuildContext context) {
    const background = Color(0xFF171717);
    const surface = Color(0xFF242424);
    const accent = Color(0xFFB52B32);

    return MaterialApp(
      title: 'Sea of Games',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        scaffoldBackgroundColor: background,
        colorScheme: const ColorScheme.dark(
          primary: accent,
          secondary: accent,
          surface: surface,
          onSurface: Colors.white,
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: background,
          foregroundColor: Colors.white,
          elevation: 0,
        ),
        cardTheme: CardThemeData(
          color: surface,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
      home: const StoreScreen(),
    );
  }
}
