// lib/screens/driver_screen.dart
import 'package:flutter/material.dart';

class DriverScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Tela do Motorista'),
      ),
      body: Center(
        child: Text(
          'Bem-vindo à tela do Motorista!',
          style: TextStyle(fontSize: 24),
        ),
      ),
    );
  }
}