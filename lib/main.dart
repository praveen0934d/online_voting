import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'providers/user_provider.dart';
import 'services/auth_storage.dart';
import 'screens/home_screen.dart';
import 'screens/login_screen.dart';
import 'screens/splash_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  runApp(
    ChangeNotifierProvider(create: (_) => UserProvider(), child: const MyApp()),
  );
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  Widget _startScreen = const SplashScreen();

  @override
  void initState() {
    super.initState();
    _loadUserAndRedirect();
  }

  Future<void> _loadUserAndRedirect() async {
  final user = await AuthStorage.getUser();

  WidgetsBinding.instance.addPostFrameCallback((_) {
    final userProvider = Provider.of<UserProvider>(context, listen: false);
    
    if (user != null) {
      userProvider.setUser(user);
      setState(() {
        _startScreen = const HomeScreen();
      });
    } else {
      setState(() {
        _startScreen = const LoginScreen();
      });
    }
  });
}


  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Election App',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(primarySwatch: Colors.indigo),
      home: _startScreen,
    );
  }
}
