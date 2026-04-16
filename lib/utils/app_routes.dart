import 'package:flutter/material.dart';
import 'package:hotel_booking/models/room_model.dart';
import 'package:hotel_booking/screens/checkout/presentations/checkout_screen.dart';
import 'package:hotel_booking/screens/home/presentations/home_screen.dart';
import 'package:hotel_booking/screens/auth/presentations/login_screen.dart';
import 'package:hotel_booking/screens/main_screen.dart';
import 'package:hotel_booking/screens/auth/presentations/register_screen.dart';
import 'package:hotel_booking/screens/room/presentations/room_details_screen.dart';
import 'package:hotel_booking/screens/splash_screen.dart';
import 'package:hotel_booking/screens/profile/presentations/profile_screen.dart';
import 'package:hotel_booking/screens/booking/presentations/my_bookings_screen.dart';
import 'package:hotel_booking/screens/settings/presentations/settings_screen.dart';
import 'package:hotel_booking/screens/security/presentations/security_screen.dart';
import 'package:hotel_booking/screens/profile/presentations/edit_profile_screen.dart';

class AppRoutes {
  static const String splash = '/';
  static const String home = '/home';
  static const String login = '/login';
  static const String register = '/register';
  static const String main = '/main';
  static const String roomDetails = '/room-details';
  static const String checkout = '/checkout';
  static const String myBookings = '/my-bookings';
  static const String profile = '/profile';
  static const String settingsPage = '/settings';
  static const String security = '/security';
  static const String editProfile = '/edit-profile';


  static Route<dynamic> generateRoute(RouteSettings routeSettings) {
    switch (routeSettings.name) {
      case splash:
        return MaterialPageRoute(builder: (_) => const SplashScreen());
      case home:
        return MaterialPageRoute(builder: (_) => const HomeScreen());
      case login:
        return MaterialPageRoute(builder: (_) => const LoginScreen());
      case register:
        return MaterialPageRoute(builder: (_) => const RegisterScreen());
      case main:
        return MaterialPageRoute(builder: (_) => const MainScreen());
      case roomDetails:
        final room = routeSettings.arguments as Room;
        return MaterialPageRoute(builder: (_) => RoomDetailsScreen(room: room));
      case checkout:
        final args = routeSettings.arguments as Map<String, dynamic>;
        return MaterialPageRoute(
          builder: (_) => CheckoutScreen(
            room: args['room'],
            checkIn: args['checkIn'],
            checkOut: args['checkOut'],
          ),
        );
      case myBookings:
        return MaterialPageRoute(builder: (_) => const MyBookingsScreen());
      case profile:
        return MaterialPageRoute(builder: (_) => const ProfileScreen());
      case settingsPage:
        return MaterialPageRoute(builder: (_) => const SettingsScreen());
      case security:
        return MaterialPageRoute(builder: (_) => const SecurityScreen());
      case editProfile:
        return MaterialPageRoute(builder: (_) => const EditProfileScreen());
      default:
        return MaterialPageRoute(
          builder: (_) => Scaffold(
            body: Center(child: Text('No route defined for ${routeSettings.name}')),
          ),
        );
    }
  }
}
