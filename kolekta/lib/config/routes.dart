import 'package:flutter/material.dart';
import '../screens/home_wrapper.dart';
import '../screens/unlock_screen.dart';

// Named routes for navigation (easy to manage as app scales)
class AppRoutes {
  static const String home = '/';
  static const String unlock = '/unlock';
  static const String vault = '/vault';
  static const String dropz = '/dropz';

  // Generate routes map
  static Map<String, WidgetBuilder> get routes => {
    home: (_) => const HomeWrapper(),
    unlock: (_) => const UnlockScreen(),
    // vault and dropz are handled by HomeWrapper tabs
  };

  // Navigation helper (to prevent context issues)
  static void pushNamed(BuildContext context, String routeName, {Object? arguments}) {
    Navigator.of(context).pushNamed(routeName, arguments: arguments);
  }

  static void pop(BuildContext context) {
    Navigator.of(context).pop();
  }
}