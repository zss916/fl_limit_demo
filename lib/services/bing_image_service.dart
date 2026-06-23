import 'dart:convert';
import 'package:http/http.dart' as http;

class BingImageService {
  static const String _baseUrl = 'https://cn.bing.com/HPImageArchive.aspx';

  static Future<List<String>> fetchImages({int count = 10}) async {
    try {
      final response = await http.get(
        Uri.parse('$_baseUrl?format=js&idx=0&n=$count'),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final images = data['images'] as List;

        return images
            .map((image) => 'https://cn.bing.com${image['url']}')
            .toList();
      } else {
        throw Exception('Failed to fetch images');
      }
    } catch (e) {
      return [];
    }
  }

  static Future<String> fetchSingleImage() async {
    final images = await fetchImages(count: 1);
    return images.isNotEmpty ? images.first : '';
  }
}