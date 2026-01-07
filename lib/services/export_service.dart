import 'dart:io';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:intl/intl.dart';
import 'package:csv/csv.dart';
import '../models/activity_log.dart';

class ExportService {
  // Export activity logs to CSV
  static Future<String?> exportActivityLogsToCSV(
    List<ActivityLog> logs,
    String period, // 'Harian', 'Mingguan', 'Bulanan'
    DateTime date,
  ) async {
    try {
      // Create CSV rows
      final List<List<dynamic>> csvRows = [];
      
      // Header info (as comments in first rows)
      csvRows.add(['Laporan Aktivitas - $period']);
      csvRows.add(['Tanggal', DateFormat('dd MMMM yyyy').format(date)]);
      csvRows.add(['Total Data', logs.length]);
      csvRows.add([]); // Empty row
      
      // CSV Headers (pisahkan Tanggal dan Waktu untuk Excel)
      csvRows.add(['No', 'Tanggal', 'Waktu', 'Nama Bahan', 'Aksi', 'Detail']);
      
      // Data rows
      for (int i = 0; i < logs.length; i++) {
        final log = logs[i];
        // Format tanggal untuk Excel: pisahkan Tanggal dan Waktu agar Excel bisa mengenali
        // Format yyyy-MM-dd adalah format ISO yang dikenali Excel sebagai tanggal
        final dateOnly = DateFormat('yyyy-MM-dd').format(log.timestamp);
        final timeOnly = DateFormat('HH:mm:ss').format(log.timestamp);
        final action = log.action == 'added' ? 'Ditambahkan' : 'Diupdate';
        
        String detail = '';
        if (log.details != null) {
          if (log.action == 'added') {
            detail = '${log.details!['quantity']} ${log.details!['unit']} - ${log.details!['category']}';
          } else {
            final oldQty = log.details!['oldQuantity'];
            final newQty = log.details!['newQuantity'];
            final unit = log.details!['newUnit'];
            detail = '$oldQty → $newQty $unit';
          }
        }
        
        csvRows.add([
          i + 1,
          dateOnly, // Tanggal terpisah untuk Excel
          timeOnly, // Waktu terpisah
          log.ingredientName,
          action,
          detail,
        ]);
      }
      
      // Convert to CSV string
      const converter = ListToCsvConverter();
      final csvString = converter.convert(csvRows);
      
      // Save to file
      final directory = await getApplicationDocumentsDirectory();
      final fileName = 'laporan_aktivitas_${DateFormat('yyyyMMdd_HHmmss').format(DateTime.now())}.csv';
      final file = File('${directory.path}/$fileName');
      await file.writeAsString(csvString);
      
      return file.path;
    } catch (e) {
      print('Error exporting to CSV: $e');
      return null;
    }
  }

  // Export activity logs to PDF (simple text-based)
  static Future<String?> exportActivityLogsToPDF(
    List<ActivityLog> logs,
    String period,
    DateTime date,
  ) async {
    try {
      // Create PDF content (simple text format that can be opened as PDF)
      final pdfContent = StringBuffer();
      
      pdfContent.writeln('LAPORAN AKTIVITAS STOCK BAHAN');
      pdfContent.writeln('=' * 50);
      pdfContent.writeln('Periode: $period');
      pdfContent.writeln('Tanggal: ${DateFormat('dd MMMM yyyy').format(date)}');
      pdfContent.writeln('Total Data: ${logs.length}');
      pdfContent.writeln('');
      pdfContent.writeln('=' * 50);
      pdfContent.writeln('');
      
      // Group by date
      final groupedLogs = <String, List<ActivityLog>>{};
      for (var log in logs) {
        final dateKey = DateFormat('dd MMMM yyyy').format(log.timestamp);
        groupedLogs.putIfAbsent(dateKey, () => []).add(log);
      }
      
      for (var entry in groupedLogs.entries) {
        pdfContent.writeln('Tanggal: ${entry.key}');
        pdfContent.writeln('-' * 50);
        
        for (var log in entry.value) {
          final time = DateFormat('HH:mm').format(log.timestamp);
          final action = log.action == 'added' ? 'Ditambahkan' : 'Diupdate';
          
          pdfContent.writeln('[$time] $action: ${log.ingredientName}');
          
          if (log.details != null) {
            if (log.action == 'added') {
              pdfContent.writeln('  Detail: ${log.details!['quantity']} ${log.details!['unit']} - ${log.details!['category']}');
            } else {
              final oldQty = log.details!['oldQuantity'];
              final newQty = log.details!['newQuantity'];
              final unit = log.details!['newUnit'];
              pdfContent.writeln('  Detail: $oldQty → $newQty $unit');
            }
          }
          pdfContent.writeln('');
        }
        pdfContent.writeln('');
      }
      
      // Save to file
      final directory = await getApplicationDocumentsDirectory();
      final fileName = 'laporan_aktivitas_${DateFormat('yyyyMMdd_HHmmss').format(DateTime.now())}.txt';
      final file = File('${directory.path}/$fileName');
      await file.writeAsString(pdfContent.toString());
      
      return file.path;
    } catch (e) {
      print('Error exporting to PDF: $e');
      return null;
    }
  }

  // Share file
  static Future<void> shareFile(String filePath, String fileName) async {
    try {
      final file = File(filePath);
      if (await file.exists()) {
        await Share.shareXFiles(
          [XFile(filePath)],
          text: 'Laporan Aktivitas Stock Bahan - $fileName',
        );
      }
    } catch (e) {
      print('Error sharing file: $e');
    }
  }
}

