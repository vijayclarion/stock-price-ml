import 'package:flutter/material.dart';
import 'screens/stock_prediction_screen.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      title: 'Stock Prediction App',
      home: StockPredictionScreen(),
    );
  }
}
