import 'dart:convert';
import 'package:http/http.dart' as http;

const unsplashAccessKey = 'TOZwQ6AtWmP1bvR-7I0gdQpUn9UG7c68e88De-w4Y6k';

class ApiService {
  static Future<List<Map<String, dynamic>>> fetchQuestions({
    int amount = 5,
    int? categoryId,
  }) async {
    final url = Uri.parse('https://opentdb.com/api.php').replace(queryParameters: {
      'amount': amount.toString(),
      'type': 'multiple',
      'encode': 'url3986',
      if (categoryId != null) 'category': categoryId.toString(),
    });

    final res = await http.get(url);
    if (res.statusCode != 200) throw Exception('Failed to fetch questions');

    final data = jsonDecode(res.body) as Map<String, dynamic>;
    if (data['response_code'] != 0) throw Exception('Question API error');

    return (data['results'] as List).cast<Map<String, dynamic>>();
  }

  static Future<List<Map<String, dynamic>>> searchImages({
    String query = 'nature',
    int count = 9,
  }) async {
    final url = Uri.parse('https://api.unsplash.com/photos/random').replace(queryParameters: {
      'query': query,
      'count': count.toString(),
    });

    final res = await http.get(url, headers: {
      'Authorization': 'Client-ID $unsplashAccessKey',
    });

    if (res.statusCode != 200) throw Exception('Failed to fetch images');

    final data = jsonDecode(res.body) as List;
    return data.map((p) => {
      'id': p['id'],
      'url': p['urls']?['regular'],
      'thumb': p['urls']?['thumb'],
      'alt': p['alt_description'] ?? 'Unsplash image',
      'author': p['user']?['name'],
      'authorUrl': p['user']?['links']?['html'],
    }).toList();
  }
}
