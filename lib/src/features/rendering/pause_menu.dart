import 'package:flutter/material.dart';
import 'main_menu.dart';

class PauseMenu extends StatelessWidget {
  const PauseMenu({super.key, required this.onResume});

  final VoidCallback onResume;

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.black54,
      child: Center(
        child: Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.grey[900],
            borderRadius: BorderRadius.circular(15),
            border: Border.all(color: Colors.white24),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                "PAUSED",
                style: TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 30),
              ElevatedButton(
                onPressed: onResume,
                child: const Text("RESUME"),
              ),
              const SizedBox(height: 10),
              TextButton(
                onPressed: () {
                   // Quit to Main Menu
                   Navigator.of(context).pushAndRemoveUntil(
                     MaterialPageRoute(builder: (_) => const MainMenu()),
                     (route) => false,
                   );
                },
                child: const Text("QUIT TO MENU", style: TextStyle(color: Colors.redAccent)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
