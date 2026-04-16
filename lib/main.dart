import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:provider/provider.dart';
import 'package:hotel_booking/theme/app_theme.dart';
import 'package:hotel_booking/providers/auth_provider.dart';
import 'package:hotel_booking/providers/room_provider.dart';
import 'package:hotel_booking/providers/booking_provider.dart';
import 'package:hotel_booking/providers/review_provider.dart';
import 'package:hotel_booking/providers/payment_provider.dart';
import 'package:hotel_booking/providers/favorite_provider.dart';
import 'package:hotel_booking/providers/settings_provider.dart';
import 'package:hotel_booking/utils/constants.dart';
import 'package:hotel_booking/utils/app_routes.dart';
import 'package:hotel_booking/l10n/app_localizations.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  try {
    // Supabase initialization using constants
    await Supabase.initialize(
      url: AppConstants.supabaseUrl,
      anonKey: AppConstants.supabaseAnonKey,
    );
    debugPrint('✅ Supabase initialized successfully!');
  } catch (e) {
    debugPrint('❌ Supabase initialization failed: $e');
  }

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => RoomProvider()),
        ChangeNotifierProvider(create: (_) => BookingProvider()),
        ChangeNotifierProvider(create: (_) => ReviewProvider()),
        ChangeNotifierProvider(create: (_) => PaymentProvider()),
        ChangeNotifierProvider(create: (_) => FavoriteProvider()),
        ChangeNotifierProvider(create: (_) => SettingsProvider()),
      ],
      child: const TraveluxeApp(),
    ),
  );
}

class TraveluxeApp extends StatelessWidget {
  const TraveluxeApp({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<SettingsProvider>(
      builder: (context, settingsProvider, child) {
        return MaterialApp(
          title: AppConstants.appName,
          theme: AppTheme.lightTheme,
          darkTheme: AppTheme.darkTheme,
          themeMode: settingsProvider.darkMode ? ThemeMode.dark : ThemeMode.light,
          debugShowCheckedModeBanner: false,
          initialRoute: AppRoutes.splash,
          onGenerateRoute: AppRoutes.generateRoute,
          locale: _getLocaleFromLanguage(settingsProvider.language),
          localizationsDelegates: const [
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          supportedLocales: const [
            Locale('en'), // English
            Locale('es'), // Spanish
            Locale('fil'), // Filipino/Tagalog
          ],
        );
      },
    );
  }

  Locale _getLocaleFromLanguage(String language) {
    switch (language) {
      case 'English':
        return const Locale('en');
      case 'Spanish':
        return const Locale('es');
      case 'Tagalog':
        return const Locale('fil');
      default:
        return const Locale('en');
    }
  }
}
