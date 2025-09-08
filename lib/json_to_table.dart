import 'dart:convert';
import 'dart:io';

import 'package:csv/csv.dart';

void main() async {
  List<String> listFile = [
    'compatibility_aries_full_en.json',
    'compatibility_taurus_full_en.json',
    'compatibility_gemini_full_en.json',
    'compatibility_cancer_full_en.json',
    'compatibility_leo_full_en.json',
    'compatibility_virgo_full_en_done.json',
    'compatibility_libra_full_en.json',
    'compatibility_scorpio_full_en.json',
    'compatibility_sagittarius_full_en.json',
    'compatibility_capricorn_full_en.json',
    'compatibility_aquarius_full_en.json',
    'compatibility_pisces_full_en.json',
  ];

  List<String> headers = [];
  List<List<String>> rows = [];

  for (var file in listFile) {
    final String rawFileName = file;
    final String fileName = rawFileName.split('.').first;

    // Đọc file JSON gốc
    final jsonFile = File('asset/json/$fileName.json');
    final jsonData = jsonDecode(await jsonFile.readAsString(encoding: utf8));

    // Lấy danh sách items
    final List items = jsonData['items'];

    // Dùng danh sách chứa các map đã flatten
    List<Map<String, dynamic>> flattenedItems = [];

    for (var item in items) {
      flattenedItems.add(flattenJson(item));
    }

    // Lấy headers từ tất cả các key
    final headersItem = flattenedItems
        .expand((item) => item.keys)
        .toSet()
        .toList();

    headers= headersItem;

    // Chuẩn bị dữ liệu các hàng
    final rowsItem = flattenedItems.map((item) {
      return headers.map((h) => (item[h] ?? '').toString().replaceAll(',', ' ')).toList();
    }).toList();

    rows.addAll(rowsItem);


  }

  // Tạo CSV
  final csvData = const ListToCsvConverter().convert([headers, ...rows]);

  // Ghi file
  final outputFile = File('output/compatibility_full_en_${DateTime.now().millisecondsSinceEpoch}.csv');
  await outputFile.writeAsString(csvData);

  print('CSV exported to ${outputFile.path}');
}

// Hàm flatten cho map lồng nhau
Map<String, dynamic> flattenJson(Map<String, dynamic> json, [String prefix = '']) {
  final Map<String, dynamic> result = {};

  json.forEach((key, value) {
    final newKey = prefix.isEmpty ? key : '${prefix}_$key';
    if (value is Map<String, dynamic>) {
      result.addAll(flattenJson(value, newKey));
    } else {
      result[newKey] = value;
    }
  });

  return result;
}
