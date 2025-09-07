import 'dart:convert';

import 'package:sellar/models/product.dart';
import 'package:sellar/models/sale.dart';
import 'package:shared_preferences/shared_preferences.dart';

class DataService {
  Future<void> saveProducts(List<Product> products) async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final List<Map<String, dynamic>> productMaps = products
        .map((product) => product.toJson())
        .toList();
    final String jsonString = jsonEncode(productMaps);
    await prefs.setString('products', jsonString);
  }

  Future<List<Product>> loadProducts() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final String? jsonString = prefs.getString('products');
    if (jsonString == null) {
      return [];
    }
    final List<dynamic> productMaps = jsonDecode(jsonString);
    return productMaps.map((jsonMap) => Product.fromJson(jsonMap)).toList();
  }

  Future<void> saveSales(List<Sale> sales) async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final List<Map<String, dynamic>> saleMap = sales
        .map((product) => product.toJson())
        .toList();
    final String jsonString = jsonEncode(saleMap);
    await prefs.setString('sales', jsonString);
  }

  Future<List<Sale>> loadSales() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final String? jsonString = prefs.getString('sales');
    if (jsonString == null) {
      return [];
    }
    final List<dynamic> saleMaps = jsonDecode(jsonString);
    return saleMaps.map((jsonMap) => Sale.fromJson(jsonMap)).toList();
  }
}
