import 'package:http/http.dart' as http;
import 'dart:convert';

class WikipediaService {
  Future<String?> fetchBio(String artistName) async {
    final response = await http.get(
      Uri.parse(
        'https://en.wikipedia.org/api/rest_v1/page/summary/${Uri.encodeComponent(artistName)}',
      ),
    );

    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      return data['extract'] ?? '';
    }
    return null;
  }
}