import 'package:diary_app/firebase_options.dart';
import 'package:diary_app/screens/auth_screen.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:diary_app/utils/app_themes.dart'; // Import your new theme file
import 'package:provider/provider.dart'; // Import the provider package
import 'package:diary_app/utils/themes_provider.dart'; // Import the ThemeProvider

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  runApp(
    ChangeNotifierProvider(
      create: (context) => ThemeProvider(), // Provide the ThemeProvider
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    // Watch the ThemeProvider to react to theme changes
    final themeProvider = Provider.of<ThemeProvider>(context);

    return MaterialApp(
      title: 'My Journal', // Updated title
      theme: AppThemes.lightTheme, // Use your defined light theme
      darkTheme: AppThemes.darkTheme, // Use your defined dark theme
      themeMode: themeProvider.themeMode, // Control theme mode via ThemeProvider
      // Pass the toggleTheme function to AuthScreen
      home: AuthScreen(onToggleTheme: themeProvider.toggleTheme),
      debugShowCheckedModeBanner: false,
    );
  }
}
