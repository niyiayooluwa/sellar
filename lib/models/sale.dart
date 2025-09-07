class Sale {
  final String productName;
  final double price;
  final DateTime date;

  Sale({
    required this.productName,
    required this.price,
    required this.date,
  });

  factory Sale.fromJson(Map<String, dynamic> json) {
    return Sale(
      productName: json['productName'],
      price: json['price'],
      date: DateTime.parse(json['date']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'productName': productName,
      'price': price,
      'date': date.toIso8601String(),
    };
  }
}