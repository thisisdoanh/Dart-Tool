import 'dart:convert';
import 'dart:io';

void main() async {
  final List<String> supportedLanguages = [
    'de',
    'en',
    'es',
    'fr',
    'hi',
    'id',
    'it',
    'ja',
    'ko',
    'pt',
    'pt_br',
    'ru',
    'tr',
    'vi',
    'zh',
  ];
  // final List<String> supportedLanguages = ['zh'];

  for (var lang in supportedLanguages) {
    // Đọc dữ liệu gốc từ file
    final file = File('asset/json/data_quote_$lang.json');
    final outputFile = File('asset/json/data_quote_$lang.json');

    final content = await file.readAsString();
    final List<dynamic> originalData = jsonDecode(content);

    final List<Map<String, dynamic>> result = [];
    print('Đang chuyển đổi dữ liệu...: ${originalData.length}');
    Map<String, dynamic>? currentGroup;

    for (var item in originalData) {
      final zodiac = item['zodiac']?.toString().trim() ?? '';

      // Nếu gặp zodiac mới (không rỗng) => tạo group mới
      if (zodiac.isNotEmpty) {
        currentGroup = {
          'zodiac': zodiac,
          'items': [item..remove('zodiac')],
          // thêm item đầu tiên, bỏ key zodiac
        };
        result.add(currentGroup);
      } else {
        // Nếu đang trong group => thêm tiếp các item vào group hiện tại
        currentGroup?['items'].add(item..remove('zodiac'));
      }
    }

    // Ghi ra file JSON theo format mới
    await outputFile.writeAsString(
      const JsonEncoder.withIndent('  ').convert(result),
    );

    print('Đã chuyển đổi xong -> ${outputFile.path}');
  }
}
