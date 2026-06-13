import 'dart:io';
import 'dart:convert';
import 'package:excel/excel.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

class ExportService {
  const ExportService();

  Future<String> exportCsv(List<Map<String, dynamic>> rows, String filename) async {
    final headers = rows.isNotEmpty ? rows.first.keys.toList() : <String>[];
    final buffer = StringBuffer();
    buffer.writeln(headers.join(','));
    for (final r in rows) {
      buffer.writeln(headers.map((h) => '"${(r[h] ?? '').toString().replaceAll('"', '""')}"').join(','));
    }
    final dir = await getTemporaryDirectory();
    final file = File('${dir.path}/$filename.csv');
    await file.writeAsString(buffer.toString(), encoding: utf8);
    return file.path;
  }

  Future<String> exportExcel(List<Map<String, dynamic>> rows, String filename) async {
    final excel = Excel.createExcel();
    final sheet = excel['Sheet1'];
    if (rows.isEmpty) {
      sheet.appendRow(['No data']);
    } else {
      final headers = rows.first.keys.toList();
      sheet.appendRow(headers);
      for (final r in rows) {
        sheet.appendRow(headers.map((h) => r[h]?.toString() ?? '').toList());
      }
    }
    final dir = await getTemporaryDirectory();
    final outBytes = excel.encode();
    final file = File('${dir.path}/$filename.xlsx');
    await file.writeAsBytes(outBytes!);
    return file.path;
  }

  Future<void> shareFile(String path) async {
    await Share.shareFiles([path]);
  }
}
