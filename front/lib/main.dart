import 'package:flutter/material.dart';
import 'package:flutter_application_1/pages/login_page.dart';
// import 'package:flutter_application_1/pages/home_page.dart';
import 'package:flutter_application_1/pages/welcome_page.dart';
import 'package:flutter_application_1/services/user_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Charger l'utilisateur connecté s'il existe
  await UserService.loadCurrentUser();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: UserService.isLoggedIn() ? const WelcomePage() : LoginPage(),
      );
    
  }
}
