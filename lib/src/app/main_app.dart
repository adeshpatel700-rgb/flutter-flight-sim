import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../features/rendering/main_menu.dart';

class MainApp extends StatelessWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const ProviderScope(
      child: MaterialApp(
        title: 'Flight Simulator',
        debugShowCheckedModeBanner: false,
        home: MainMenu(),
      ),
    );
  }
}
