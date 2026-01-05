import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'screens/main_navigation.dart';
import 'screens/pin_lock_screen.dart';
import 'theme/app_theme.dart';
import 'dart:io';
// import 'services/notification_service.dart';

import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'package:flutter_localizations/flutter_localizations.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  if (Platform.isWindows || Platform.isLinux) {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  }

  // NotificationService removed
  runApp(
    const ProviderScope(
      child: DailyTraceApp(),
    ),
  );
}

class DailyTraceApp extends StatefulWidget {
  const DailyTraceApp({super.key});

  @override
  State<DailyTraceApp> createState() => _DailyTraceAppState();
}

class _DailyTraceAppState extends State<DailyTraceApp> {
  bool _isLocked = true;
  bool _hasPin = false;
  Locale _locale = const Locale('en');
  Map<String, dynamic> _localizedStrings = {};

  @override
  void initState() {
    super.initState();
    _checkPin();
    _loadLocale(_locale);
  }

  Future<void> _loadLocale(Locale locale) async {
    final String jsonString = await rootBundle.loadString('assets/lang.json');
    final Map<String, dynamic> jsonMap = json.decode(jsonString);
    setState(() {
      _locale = locale;
      _localizedStrings = jsonMap[locale.languageCode] ?? {};
    });
  }

  void _changeLanguage(Locale locale) {
    _loadLocale(locale);
  }

  // Removed erroneous inline ProfileScreen and duplicate initState

  Future<void> _checkPin() async {
    final prefs = await SharedPreferences.getInstance();
    final pin = prefs.getString('app_pin');
    setState(() {
      _hasPin = pin != null;
      _isLocked = _hasPin;
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: _localizedStrings['app_title'] ?? 'DailyTrace',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.darkTheme,
      supportedLocales: const [
        Locale('en'),
        Locale('ta'),
      ],
      locale: _locale,
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      home: _isLocked
          ? PinLockScreen(onUnlocked: () => setState(() => _isLocked = false))
          : MainNavigation(
              localizedStrings: _localizedStrings,
              onChangeLanguage: _changeLanguage,
            ),
    );
  }
}
