import 'package:flutter/material.dart';

class ExistingProductScreen extends StatelessWidget {
  const ExistingProductScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Existing Products")),
      body: Center(
        child: Text(
          "Existing Product Screen - Work in Progress",
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
      ),
    );
  }
}
