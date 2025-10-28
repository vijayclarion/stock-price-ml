// lib/models/stock_data.dart

class StockData {
  final String date;
  final double closePrice;
  final double supertrend;
  final String type; // "Actual" or "Predicted"

  StockData({
    required this.date,
    required this.closePrice,
    required this.supertrend,
    required this.type,
  });

  factory StockData.fromJson(Map<String, dynamic> json) {
    return StockData(
      date: json['Date'] as String,
      // Safely parse Close_Price
      closePrice: (json['Close_Price'] is num)
          ? (json['Close_Price'] as num).toDouble()
          : double.tryParse(json['Close_Price'].toString()) ?? 0.0,
      // Safely parse Supertrend
      supertrend: (json['Supertrend'] is num)
          ? (json['Supertrend'] as num).toDouble()
          : double.tryParse(json['Supertrend'].toString()) ?? 0.0,
      type: json['Type'] as String,
    );
  }
}
