import 'package:flutter/material.dart';
import 'screens/home_screen.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'CRUD Tareas Flutter',
      theme: ThemeData(primarySwatch: Colors.teal),
      builder: (context, child) {
        return ScaffoldMessenger(child: child!);
      },
      home: const HomeScreen(),
    );
  }
}
