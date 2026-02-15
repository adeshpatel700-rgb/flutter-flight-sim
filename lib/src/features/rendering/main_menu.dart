import 'package:flutter/material.dart';
import 'sim_view.dart';

class MainMenu extends StatelessWidget {
  const MainMenu({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.flight_takeoff, size: 100, color: Colors.blueAccent),
            const SizedBox(height: 20),
            const Text(
              "FLIGHT SIMULATOR",
              style: TextStyle(
                color: Colors.white,
                fontSize: 32,
                fontWeight: FontWeight.bold,
                letterSpacing: 2,
              ),
            ),
            const SizedBox(height: 50),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 50, vertical: 20),
                backgroundColor: Colors.blueAccent,
                foregroundColor: Colors.white,
              ),
              onPressed: () {
                Navigator.of(context).pushReplacement(
                  MaterialPageRoute(builder: (_) => const SimView()),
                );
              },
              child: const Text("START FLIGHT", style: TextStyle(fontSize: 20)),
            ),
            const SizedBox(height: 20),
            TextButton(
              onPressed: () {},
              child: const Text("SETTINGS (Coming Soon)", style: TextStyle(color: Colors.white54)),
            ),
          ],
        ),
      ),
    );
  }
}
