class Article {
  final String? sourceId;
  final String? sourceName;
  final String? author;
  final String title;
  final String? description;
  final String url;
  final String? urlToImage;
  final DateTime? publishedAt;
  final String? content;

  Article({
    this.sourceId,
    this.sourceName,
    required this.title,
    required this.url,
    this.author,
    this.description,
    this.urlToImage,
    this.publishedAt,
    this.content,
  });

  factory Article.fromJson(Map<String, dynamic> json) {
    final source = json['source'] as Map<String, dynamic>?;
    return Article(
      sourceId: source != null ? (source['id'] as String?) : null,
      sourceName: source != null ? (source['name'] as String?) : null,
      author: json['author'] as String?,
      title: json['title'] ?? '',
      description: json['description'] as String?,
      url: json['url'] ?? '',
      urlToImage: json['urlToImage'] as String?,
      publishedAt: json['publishedAt'] != null ? DateTime.tryParse(json['publishedAt']) : null,
      content: json['content'] as String?,
    );
  }
}
