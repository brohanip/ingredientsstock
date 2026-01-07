import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/stock_transaction.dart';

class StockService {
  static const String _transactionsKey = 'stock_transactions';

  // Save transaction
  static Future<bool> saveTransaction(StockTransaction transaction) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final transactions = await getTransactions();
      transactions.add(transaction);
      
      final jsonList = transactions.map((t) => t.toJson()).toList();
      return await prefs.setString(_transactionsKey, jsonEncode(jsonList));
    } catch (e) {
      print('Error saving transaction: $e');
      return false;
    }
  }

  // Get all transactions
  static Future<List<StockTransaction>> getTransactions() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final jsonString = prefs.getString(_transactionsKey);
      
      if (jsonString == null || jsonString.isEmpty) {
        return [];
      }
      
      final jsonList = jsonDecode(jsonString) as List;
      return jsonList.map((json) => StockTransaction.fromJson(json as Map<String, dynamic>)).toList();
    } catch (e) {
      print('Error getting transactions: $e');
      return [];
    }
  }

  // Get transactions by type
  static Future<List<StockTransaction>> getTransactionsByType(String type) async {
    final transactions = await getTransactions();
    return transactions.where((t) => t.type == type).toList();
  }

  // Get transactions by date range
  static Future<List<StockTransaction>> getTransactionsByDateRange(
    DateTime startDate,
    DateTime endDate,
  ) async {
    final transactions = await getTransactions();
    return transactions.where((t) {
      return t.date.isAfter(startDate.subtract(const Duration(days: 1))) &&
             t.date.isBefore(endDate.add(const Duration(days: 1)));
    }).toList();
  }

  // Get daily transactions
  static Future<List<StockTransaction>> getDailyTransactions(DateTime date) async {
    final startDate = DateTime(date.year, date.month, date.day);
    final endDate = DateTime(date.year, date.month, date.day, 23, 59, 59);
    return getTransactionsByDateRange(startDate, endDate);
  }

  // Get weekly transactions
  static Future<List<StockTransaction>> getWeeklyTransactions(DateTime date) async {
    final weekday = date.weekday;
    final startDate = date.subtract(Duration(days: weekday - 1));
    final endDate = startDate.add(const Duration(days: 6));
    return getTransactionsByDateRange(
      DateTime(startDate.year, startDate.month, startDate.day),
      DateTime(endDate.year, endDate.month, endDate.day, 23, 59, 59),
    );
  }

  // Get monthly transactions
  static Future<List<StockTransaction>> getMonthlyTransactions(DateTime date) async {
    final startDate = DateTime(date.year, date.month, 1);
    final endDate = DateTime(date.year, date.month + 1, 0, 23, 59, 59);
    return getTransactionsByDateRange(startDate, endDate);
  }

  // Delete transaction
  static Future<bool> deleteTransaction(String id) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final transactions = await getTransactions();
      transactions.removeWhere((t) => t.id == id);
      
      final jsonList = transactions.map((t) => t.toJson()).toList();
      return await prefs.setString(_transactionsKey, jsonEncode(jsonList));
    } catch (e) {
      print('Error deleting transaction: $e');
      return false;
    }
  }

  // Get summary for reports
  static Future<Map<String, dynamic>> getSummary(List<StockTransaction> transactions) async {
    int totalMasuk = 0;
    int totalKeluar = 0;
    Map<String, int> masukByIngredient = {};
    Map<String, int> keluarByIngredient = {};

    for (var transaction in transactions) {
      if (transaction.type == 'masuk') {
        totalMasuk += transaction.quantity;
        masukByIngredient[transaction.ingredientName] = 
            (masukByIngredient[transaction.ingredientName] ?? 0) + transaction.quantity;
      } else {
        totalKeluar += transaction.quantity;
        keluarByIngredient[transaction.ingredientName] = 
            (keluarByIngredient[transaction.ingredientName] ?? 0) + transaction.quantity;
      }
    }

    return {
      'totalMasuk': totalMasuk,
      'totalKeluar': totalKeluar,
      'masukByIngredient': masukByIngredient,
      'keluarByIngredient': keluarByIngredient,
      'totalTransactions': transactions.length,
    };
  }
}

