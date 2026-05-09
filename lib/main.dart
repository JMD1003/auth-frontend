import 'package:flutter/material.dart';
import 'screens/sign_in_screen.dart';
import 'screens/sign_up_screen.dart';
import 'screens/home_screen.dart';

void main() {
  runApp(const AuthApp());
}

class AuthApp extends StatelessWidget {
  const AuthApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Auth App',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF4F46E5),
          brightness: Brightness.light,
        ),
        useMaterial3: true,
      ),
      darkTheme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF4F46E5),
          brightness: Brightness.dark,
        ),
        useMaterial3: true,
      ),
      themeMode: ThemeMode.system,
      home: const AuthNavigator(),
    );
  }
}

class AuthNavigator extends StatefulWidget {
  const AuthNavigator({super.key});

  @override
  State<AuthNavigator> createState() => _AuthNavigatorState();
}

class _AuthNavigatorState extends State<AuthNavigator> {
  _Screen _current = _Screen.signIn;
  Map<String, dynamic> _user = {};

  @override
  Widget build(BuildContext context) {
    return switch (_current) {
      _Screen.signUp => SignUpScreen(
          onSignInTap: () => setState(() => _current = _Screen.signIn),
        ),
      _Screen.signIn => SignInScreen(
          onSignUpTap: () => setState(() => _current = _Screen.signUp),
          onSignedIn: (user) => setState(() {
            _user = user;
            _current = _Screen.home;
          }),
        ),
      _Screen.home => HomeScreen(
          user: _user,
          onSignOut: () => setState(() {
            _user = {};
            _current = _Screen.signIn;
          }),
        ),
    };
  }
}

enum _Screen { signUp, signIn, home }