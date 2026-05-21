// lib/screens/passenger_screen.dart
import 'package:flutter/material.dart';

class PassengerScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Tela do Passageiro'),
      ),
      body: Center(
        child: Text(
          'Bem-vindo à tela do Passageiro!',
          style: TextStyle(fontSize: 24),
        ),
      ),
    );
  }
}