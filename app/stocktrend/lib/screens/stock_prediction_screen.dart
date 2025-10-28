// lib/screens/stock_prediction_screen.dart

import 'package:flutter/material.dart';
import 'dart:convert';
import '../models/stock_data.dart';

// --- Simulated JSON Data (Replace with your actual API call) ---
// This data structure assumes the final Python script generated a list of 7 entries:
// [3 previous days, 1 current day, 3 predicted days]
const String simulatedJsonData = """
[
  {
    "Date": "2025-10-25",
    "Close_Price": 500.25,
    "Supertrend": 480.10,
    "Type": "Actual"
  },
  {
    "Date": "2025-10-26",
    "Close_Price": 505.50,
    "Supertrend": 490.50,
    "Type": "Actual"
  },
  {
    "Date": "2025-10-27",
    "Close_Price": 510.00,
    "Supertrend": 500.00,
    "Type": "Actual"
  },
  {
    "Date": "2025-10-28",
    "Close_Price": 512.75,
    "Supertrend": 505.20,
    "Type": "Actual"
  },
  {
    "Date": "2025-10-29",
    "Close_Price": 515.10,
    "Supertrend": 508.50,
    "Type": "Predicted"
  },
  {
    "Date": "2025-10-30",
    "Close_Price": 518.90,
    "Supertrend": 512.00,
    "Type": "Predicted"
  },
  {
    "Date": "2025-10-31",
    "Close_Price": 522.30,
    "Supertrend": 515.50,
    "Type": "Predicted"
  }
]
""";

class StockPredictionScreen extends StatefulWidget {
  const StockPredictionScreen({super.key});

  @override
  State<StockPredictionScreen> createState() => _StockPredictionScreenState();
}

class _StockPredictionScreenState extends State<StockPredictionScreen> {
  late Future<List<StockData>> _dataFuture;

  @override
  void initState() {
    super.initState();
    _dataFuture = fetchStockData();
  }

  // Function to simulate fetching data from a backend API
  Future<List<StockData>> fetchStockData() async {
    // In a real application, you would use http.get(your_api_endpoint)
    // For demonstration, we use the simulated JSON string
    await Future.delayed(const Duration(seconds: 1)); // Simulate network delay

    final List<dynamic> jsonList = jsonDecode(simulatedJsonData);
    return jsonList.map((json) => StockData.fromJson(json)).toList();
  }

  // Helper function to determine the color of the row
  Color _getRowColor(StockData data) {
    if (data.type == 'Predicted') {
      return Colors.lightBlue.shade50;
    } else if (data.date == '2025-10-28') { // Assuming the 4th item is 'Current Day' in the 7-item list
      return Colors.yellow.shade100;
    }
    return Colors.white;
  }

  // Helper function to determine the text style
  TextStyle _getTextStyle(StockData data) {
    if (data.type == 'Predicted') {
      return const TextStyle(fontWeight: FontWeight.bold, color: Colors.blue);
    } else if (data.date == '2025-10-28') {
      return const TextStyle(fontWeight: FontWeight.w900, color: Colors.black);
    }
    return const TextStyle(fontWeight: FontWeight.normal, color: Colors.black87);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Stock Price & Supertrend Prediction'),
        backgroundColor: Colors.teal,
      ),
      body: FutureBuilder<List<StockData>>(
        future: _dataFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          } else if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(child: Text('No stock data available.'));
          }

          final List<StockData> stockDataList = snapshot.data!;

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Predictions for Next 3 Days',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 10),
                _buildDataTable(stockDataList),
                const SizedBox(height: 20),
                _buildLegend(),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildDataTable(List<StockData> data) {
    return Card(
      elevation: 4,
      child: Padding(
        padding: const EdgeInsets.all(8.0),
        child: Table(
          border: TableBorder.all(color: Colors.grey.shade300),
          columnWidths: const {
            0: FlexColumnWidth(2.5), // Date
            1: FlexColumnWidth(2),  // Close Price
            2: FlexColumnWidth(2),  // Supertrend
            3: FlexColumnWidth(1.5), // Type
          },
          children: [
            // Header Row
            const TableRow(
              decoration: BoxDecoration(color: Colors.teal),
              children: [
                Padding(padding: EdgeInsets.all(8.0), child: Text('Date', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white))),
                Padding(padding: EdgeInsets.all(8.0), child: Text('Close Price', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white))),
                Padding(padding: EdgeInsets.all(8.0), child: Text('Supertrend', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white))),
                Padding(padding: EdgeInsets.all(8.0), child: Text('Type', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white))),
              ],
            ),
            // Data Rows
            ...data.map((item) {
              final style = _getTextStyle(item);
              return TableRow(
                decoration: BoxDecoration(color: _getRowColor(item)),
                children: [
                  Padding(padding: const EdgeInsets.all(8.0), child: Text(item.date, style: style)),
                  Padding(padding: const EdgeInsets.all(8.0), child: Text(item.closePrice.toStringAsFixed(2), style: style)),
                  Padding(padding: const EdgeInsets.all(8.0), child: Text(item.supertrend.toStringAsFixed(2), style: style)),
                  Padding(padding: const EdgeInsets.all(8.0), child: Text(
                    item.type == 'Actual' && item.date == '2025-10-28' ? 'Current' : item.type,
                    style: style,
                  )),
                ],
              );
            }).toList(),
          ],
        ),
      ),
    );
  }

  Widget _buildLegend() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Legend:', style: TextStyle(fontWeight: FontWeight.bold)),
        const SizedBox(height: 5),
        Row(
          children: [
            Container(width: 20, height: 20, color: Colors.yellow.shade100),
            const SizedBox(width: 5),
            const Text('Current Day (Actual)'),
          ],
        ),
        const SizedBox(height: 5),
        Row(
          children: [
            Container(width: 20, height: 20, color: Colors.lightBlue.shade50),
            const SizedBox(width: 5),
            const Text('Predicted Day'),
          ],
        ),
        const SizedBox(height: 5),
        Row(
          children: [
            Container(width: 20, height: 20, color: Colors.white),
            const SizedBox(width: 5),
            const Text('Previous Day (Actual)'),
          ],
        ),
      ],
    );
  }
}

// --- Example usage in main.dart ---
/*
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
*/
