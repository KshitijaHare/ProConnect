// import 'package:firebase_core/firebase_core.dart';
// import 'package:flutter/material.dart';
// import 'package:shimmer/main.dart';
// import 'features/splash/splash_screen.dart';

// void main() async {
//   WidgetsFlutterBinding.ensureInitialized();
//   await Firebase.initializeApp(
//     options: const FirebaseOptions(
//       apiKey: "AIzaSyCOt9kDbKEvmQuHwmzba3F9fOkY5ffRHhM",
//       messagingSenderId: "675686276553",
//       appId: "1:675686276553:android:58995b246d48347a255c18",
//       projectId: "supplychain-ed98a",
//       databaseURL: "https://supplychain-ed98a-default-rtdb.firebaseio.com",
//     ),
//   );
//   runApp(const SalesmanApp());
// }

// class SalesmanApp extends StatefulWidget {
//   const SalesmanApp({super.key});

//   @override
//   State<SalesmanApp> createState() => _SalesmanAppState();
// }

// class _SalesmanAppState extends State<SalesmanApp> {
//   bool darkMode = false;

//   void toggleDarkMode(bool value) {
//     setState(() {
//       darkMode = value;
//     });
//   }
// ThemeMode themeMode = ThemeMode.light;
//   @override
//   Widget build(BuildContext context) {
//     return MaterialApp(
//       theme: ThemeData.light(),
//       darkTheme: ThemeData.dark(),
//       themeMode: themeMode,
//       title: 'Salesman App',
//       debugShowCheckedModeBanner: false,
//       // theme: ThemeData(useMaterial3: true, colorSchemeSeed: Colors.cyan),
//       // darkTheme: ThemeData.dark(useMaterial3: true),
//       // themeMode: darkMode ? ThemeMode.dark : ThemeMode.light,
//       // Replace SplashScreen with CompanyDashboardScreen after login
//       // home: SplashScreen(),
//       home: MyApp(),
//     );
//   }
// }

import 'dart:developer';

import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:procopy/forumdemo.dart';
import 'package:shimmer/main.dart';
import 'features/splash/splash_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // ✅ Safe Firebase initialization — prevents duplicate error
  if (Firebase.apps.isEmpty) {
    log("FIREBASE INITIALIZED");
    await Firebase.initializeApp(
      options: const FirebaseOptions(
        apiKey: "AIzaSyCOt9kDbKEvmQuHwmzba3F9fOkY5ffRHhM",
        messagingSenderId: "675686276553",
        appId: "1:675686276553:android:58995b246d48347a255c18",
        projectId: "supplychain-ed98a",
        // databaseURL: "https://supplychain-ed98a-default-rtdb.firebaseio.com",
      ),
    );
  }

  runApp(const SalesmanApp());
}

class SalesmanApp extends StatefulWidget {
  const SalesmanApp({super.key});

  @override
  State<SalesmanApp> createState() => _SalesmanAppState();
}

class _SalesmanAppState extends State<SalesmanApp> {
  ThemeMode themeMode = ThemeMode.light;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      theme: ThemeData.light(),
      darkTheme: ThemeData.dark(),
      themeMode: themeMode,
      title: 'Salesman App',
      debugShowCheckedModeBanner: false,
      home: SplashScreen(), // or SplashScreen()
    );
  }
}
