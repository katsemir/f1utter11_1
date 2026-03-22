import 'package:flutter/material.dart';

import 'screens/list_screen.dart';
import 'services/api_service.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const UserManagerApp());
}

class UserManagerApp extends StatefulWidget {
  const UserManagerApp({super.key});

  @override
  State<UserManagerApp> createState() => _UserManagerAppState();
}

class _UserManagerAppState extends State<UserManagerApp> {
  late final ApiService _apiService;

  @override
  void initState() {
    super.initState();
    _apiService = ApiService();
  }

  @override
  void dispose() {
    _apiService.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'User Manager',
      theme: ThemeData(
        colorSchemeSeed: Colors.indigo,
        useMaterial3: true,
        inputDecorationTheme: const InputDecorationTheme(
          filled: true,
        ),
      ),
      home: ListScreen(apiService: _apiService),
    );
  }
}
