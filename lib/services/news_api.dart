// lib/services/news_api.dart
import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/article.dart';

class NewsApi {
  static const String _baseHost = 'newsapi.org';
  // Заменил ключ на тот, что ты используешь в Postman/curl (обрати внимание на последний символ 'c').
  // НЕ хранить так в публичных репозиториях — ниже покажу, как вынести в .env.
  static const String _apiKey = 'cfdc941672e14fed8eef9a2d131c176c';

  Future<http.Response> _getResponse(Uri uri) {
    // Отправляем и X-Api-Key в заголовке (стандартный способ) — но также код добавляет apiKey в query.
    return http.get(uri, headers: {'X-Api-Key': _apiKey});
  }

  Future<List<Article>> fetchTopHeadlines({String country = 'us', String? category, int pageSize = 50}) async {
    final params = <String, String>{
      'country': country,
      'pageSize': pageSize.toString(),
      // добавляем apiKey в query — иногда удобнее тестировать именно так
      'apiKey': _apiKey,
    };
    if (category != null && category.isNotEmpty && category.toLowerCase() != 'all') {
      params['category'] = category.toLowerCase();
    }

    final uri = Uri.https(_baseHost, '/v2/top-headlines', params);
    final resp = await _getResponse(uri);

    // Логируем код и обрезанную часть тела для дебага
    final bodyPreview = resp.body.length > 800 ? resp.body.substring(0, 800) + '... (truncated)' : resp.body;
    print('NewsAPI fetchTopHeadlines ${resp.statusCode}: $bodyPreview');

    if (resp.statusCode == 200) {
      final Map<String, dynamic> data = json.decode(resp.body);
      final List items = data['articles'] ?? [];
      return items.map((e) => Article.fromJson(e as Map<String, dynamic>)).toList();
    }

    // если код 401/403/4xx — пробрасываем текст ошибки для отображения в UI
    throw Exception('NewsAPI fetchTopHeadlines failed: ${resp.statusCode} ${resp.body}');
  }

  Future<List<Article>> fetchEverything({
    required String query,
    String? from,
    String? to,
    String sortBy = 'publishedAt',
    int pageSize = 50,
  }) async {
    final params = <String, String>{
      'q': query,
      'sortBy': sortBy,
      'pageSize': pageSize.toString(),
      'apiKey': _apiKey,
    };
    if (from != null) params['from'] = from;
    if (to != null) params['to'] = to;

    final uri = Uri.https(_baseHost, '/v2/everything', params);
    final resp = await _getResponse(uri);

    final bodyPreview = resp.body.length > 800 ? resp.body.substring(0, 800) + '... (truncated)' : resp.body;
    print('NewsAPI fetchEverything ${resp.statusCode}: $bodyPreview');

    if (resp.statusCode == 200) {
      final Map<String, dynamic> data = json.decode(resp.body);
      final List items = data['articles'] ?? [];
      return items.map((e) => Article.fromJson(e as Map<String, dynamic>)).toList();
    }

    throw Exception('NewsAPI fetchEverything failed: ${resp.statusCode} ${resp.body}');
  }
}
