import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:firebase_core/firebase_core.dart';
import 'config/theme.dart';
import 'providers/collection_provider.dart';
import 'screens/home_wrapper.dart';

void main() async {
  // Ensure Flutter binding is initialized
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Firebase (wrapped in try-catch to allow UI to load even if Firebase fails)
  try {
    await Firebase.initializeApp();
  } catch (e) {
    debugPrint("Firebase initialization failed: $e");
    // We continue so the UI can still be rendered
  }

  // Run app
  runApp(const KolektaApp());
}

class KolektaApp extends StatelessWidget {
  const KolektaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        // CollectionProvider manages user's collectibles & app state
        ChangeNotifierProvider(create: (_) => CollectionProvider()),
      ],
      child: MaterialApp(
        title: 'KOLEKTA',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.darkTheme,
        home: const HomeWrapper(),

        // Performance: Disable animations for faster navigation
        debugShowMaterialGrid: false,
      ),
    );
  }
}
