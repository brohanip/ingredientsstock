import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/activity_log.dart';

class ActivityService {
  static const String _logsKey = 'activity_logs';

  // Save activity log
  static Future<bool> saveLog(ActivityLog log) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final logs = await getLogs();
      logs.add(log);
      
      // Keep only last 1000 logs to prevent storage issues
      if (logs.length > 1000) {
        logs.removeRange(0, logs.length - 1000);
      }
      
      final jsonList = logs.map((l) => l.toJson()).toList();
      return await prefs.setString(_logsKey, jsonEncode(jsonList));
    } catch (e) {
      print('Error saving activity log: $e');
      return false;
    }
  }

  // Get all logs
  static Future<List<ActivityLog>> getLogs() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final jsonString = prefs.getString(_logsKey);
      
      if (jsonString == null || jsonString.isEmpty) {
        return [];
      }
      
      final jsonList = jsonDecode(jsonString) as List;
      return jsonList.map((json) => ActivityLog.fromJson(json as Map<String, dynamic>)).toList();
    } catch (e) {
      print('Error loading activity logs: $e');
      return [];
    }
  }

  // Get logs by date range
  static Future<List<ActivityLog>> getLogsByDateRange(
    DateTime startDate,
    DateTime endDate,
  ) async {
    final logs = await getLogs();
    return logs.where((log) {
      return log.timestamp.isAfter(startDate.subtract(const Duration(days: 1))) &&
             log.timestamp.isBefore(endDate.add(const Duration(days: 1)));
    }).toList()
      ..sort((a, b) => b.timestamp.compareTo(a.timestamp));
  }

  // Get daily logs
  static Future<List<ActivityLog>> getDailyLogs(DateTime date) async {
    final startDate = DateTime(date.year, date.month, date.day);
    final endDate = DateTime(date.year, date.month, date.day, 23, 59, 59);
    return getLogsByDateRange(startDate, endDate);
  }

  // Get weekly logs
  static Future<List<ActivityLog>> getWeeklyLogs(DateTime date) async {
    final weekday = date.weekday;
    final startDate = date.subtract(Duration(days: weekday - 1));
    final endDate = startDate.add(const Duration(days: 6));
    return getLogsByDateRange(
      DateTime(startDate.year, startDate.month, startDate.day),
      DateTime(endDate.year, endDate.month, endDate.day, 23, 59, 59),
    );
  }

  // Get monthly logs
  static Future<List<ActivityLog>> getMonthlyLogs(DateTime date) async {
    final startDate = DateTime(date.year, date.month, 1);
    final endDate = DateTime(date.year, date.month + 1, 0, 23, 59, 59);
    return getLogsByDateRange(startDate, endDate);
  }

  // Clear all logs
  static Future<bool> clearLogs() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return await prefs.remove(_logsKey);
    } catch (e) {
      print('Error clearing logs: $e');
      return false;
    }
  }
}

