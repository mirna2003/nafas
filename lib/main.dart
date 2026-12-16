// import 'package:firebase_core/firebase_core.dart';
// import 'package:flutter/material.dart';
// import 'constants.dart';
// import 'screens/splash_screen.dart';

// // void main() => runApp(const MindPlayApp());
// void main() async {
//   WidgetsFlutterBinding.ensureInitialized();
//   await Firebase.initializeApp();
//   runApp(const MindPlayApp());
// }

// class MindPlayApp extends StatelessWidget {
//   const MindPlayApp({super.key});
//   @override
//   Widget build(BuildContext context) => MaterialApp(
//         title: 'NAFAS',
//         debugShowCheckedModeBanner: false,
//         theme: ThemeData(
//           useMaterial3: true,
//           colorScheme: ColorScheme.fromSeed(seedColor: kPrimary),
//           scaffoldBackgroundColor: const Color(0xFFF7F4FF),
//         ),
//         home: const SplashScreen(),
//       );
// }
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'constants.dart';
import 'firebase_options.dart';
import 'screens/splash_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  runApp(const MindPlayApp());
}

class MindPlayApp extends StatelessWidget {
  const MindPlayApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
        title: 'NAFAS',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          useMaterial3: true,
          colorScheme: ColorScheme.fromSeed(seedColor: kPrimary),
          scaffoldBackgroundColor: const Color(0xFFF7F4FF),
        ),
        home: const SplashScreen(),
      );
}
