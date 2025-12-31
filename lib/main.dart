/// Main entry point for the application.
library main;

import 'package:flutter/material.dart';

/// The main application entry point.
void main() {
  runApp(const MyApp());
}

/// Root widget of the application.
class MyApp extends StatelessWidget {
  /// Creates the root widget.
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Personal Finance',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
        useMaterial3: true,
      ),
      home: const HomePlaceholder(),
    );
  }
}

/// A placeholder home screen.
class HomePlaceholder extends StatelessWidget {
  /// Creates a placeholder screen.
  const HomePlaceholder({super.key});

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(child: Text('Personal Finance App')),
    );
  }
}
