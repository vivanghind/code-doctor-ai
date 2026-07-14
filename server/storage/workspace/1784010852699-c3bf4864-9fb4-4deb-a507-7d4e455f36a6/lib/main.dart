import 'package:flutter/material.dart';
import 'ui.dart'; // Ensure the correct path to ui.dart is specified.

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Chat App',
      theme: ThemeData(primarySwatch: Colors.blue),
      home: const ChatScreen(
        roomId: 1, // Example roomId
        roomName: "General Chat", // Example roomName
      ),
    );
  }
}
