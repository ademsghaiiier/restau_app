import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:provider/provider.dart';

import 'providers/cart_provider.dart';
import 'providers/theme_provider.dart';    // 🔥 AJOUT
import 'screens/home_page.dart';

String? currentTable;

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => CartProvider()),
        ChangeNotifierProvider(create: (_) => ThemeProvider()),   // 🔥 AJOUT
      ],
      child: Consumer<ThemeProvider>(
        builder: (context, themeProvider, child) {
          return MaterialApp(
            debugShowCheckedModeBanner: false,
            title: 'Restaurant App',

            // 🌞 Light mode
            theme: ThemeData(
              brightness: Brightness.light,
              primaryColor: const Color(0xFF2E7D32),
              colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF2E7D32)),
              useMaterial3: true,
            ),

            // 🌙 Dark mode
            darkTheme: ThemeData(
              brightness: Brightness.dark,
              colorScheme: ColorScheme.fromSeed(
                seedColor: const Color(0xFF2E7D32),
                brightness: Brightness.dark,
              ),
              useMaterial3: true,
            ),

            // 🔥 Mode actif selon SharedPreferences
            themeMode: themeProvider.isDarkMode ? ThemeMode.dark : ThemeMode.light,

            home: const HomePage(),
          );
        },
      ),
    );
  }
}
