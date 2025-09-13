import 'package:flutter/material.dart';
import 'screens/splash_screen.dart';
import 'screens/calculator_screen.dart';
import 'screens/pin_entry_screen.dart';
import 'screens/hidden_menu_screen.dart';
import 'screens/settings_screen.dart';
import 'screens/about_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  runApp(CalcVaultApp());
}

class CalcVaultApp extends StatefulWidget {
  const CalcVaultApp({super.key});

  @override
  State<CalcVaultApp> createState() => _CalcVaultAppState();
}

class _CalcVaultAppState extends State<CalcVaultApp> {
  ThemeMode _themeMode = ThemeMode.system;

  @override
  void initState() {
    super.initState();
    _loadThemeMode();
  }

  Future<void> _loadThemeMode() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _themeMode = (prefs.getBool('isDarkMode') ?? false) ? ThemeMode.dark : ThemeMode.light;
    });
  }

  void _handleThemeChanged(ThemeMode newThemeMode) {
    setState(() {
      _themeMode = newThemeMode;
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'CalcVault',
      debugShowCheckedModeBanner: false, // Remove the debug banner
      theme: ThemeData(
        primarySwatch: Colors.blue,
        brightness: Brightness.light,
      ),
      darkTheme: ThemeData(
        primarySwatch: Colors.blue,
        brightness: Brightness.dark,
      ),
      themeMode: _themeMode,
      initialRoute: SplashScreen.routeName,
      routes: {
        SplashScreen.routeName: (context) => const SplashScreen(),
        CalculatorScreen.routeName: (context) => const CalculatorScreen(),
        PinEntryScreen.routeName: (context) => const PinEntryScreen(),
        HiddenMenuScreen.routeName: (context) => const HiddenMenuScreen(),
        SettingsScreen.routeName: (context) => SettingsScreen(onThemeChanged: _handleThemeChanged),
        AboutScreen.routeName: (context) => const AboutScreen(),
      },
    );
  }
}
