import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/article.dart';
import '../services/news_api.dart';
import '../widgets/article_tile.dart';
import 'article_detail.dart';
import 'package:cached_network_image/cached_network_image.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});
  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final NewsApi _api = NewsApi();
  List<Article> _articles = [];
  bool _loading = true;
  String _error = '';
  final TextEditingController _searchController = TextEditingController();

  final List<String> _categories = ['All','Business','Sports','Politics','Health','Travel','Science','Technology','Entertainment','Money'];
  String _selectedCategory = 'All';
  int _bottomIndex = 0;

  @override
  void initState() {
    super.initState();
    _loadHeadlines();
  }

  Future<void> _loadHeadlines({String category = 'All'}) async {
    setState(() {
      _loading = true;
      _error = '';
      _selectedCategory = category;
    });
    try {
      final list = await _api.fetchTopHeadlines(country: 'us', category: category.toLowerCase());
      setState(() {
        _articles = list;
      });
    } catch (e) {
      setState(() {
        _error = e.toString();
        _articles = [];
      });
    } finally {
      setState(() {
        _loading = false;
      });
    }
  }

  Future<void> _search(String q) async {
    setState(() {
      _loading = true;
      _error = '';
    });
    try {
      if (q.trim().isEmpty) {
        await _loadHeadlines(category: _selectedCategory);
      } else {
        final list = await _api.fetchEverything(
          query: q,
          sortBy: 'popularity',
          pageSize: 50,
        );
        setState(() {
          _articles = list;
        });
      }
    } catch (e) {
      setState(() {
        _error = e.toString();
      });
    } finally {
      setState(() {
        _loading = false;
      });
    }
  }

  String _timeAgo(DateTime? dt) {
    if (dt == null) return '';
    final now = DateTime.now().toUtc();
    final diff = now.difference(dt.toUtc());
    if (diff.inMinutes < 60) return '${diff.inMinutes}m';
    if (diff.inHours < 24) return '${diff.inHours}h';
    return DateFormat.yMMMd().format(dt);
  }

  @override
  Widget build(BuildContext context) {
    final trending = _articles.isNotEmpty ? _articles.first : null;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Kablear', style: TextStyle(color: Colors.blue, fontWeight: FontWeight.bold)),
        centerTitle: false,
        actions: [
          IconButton(onPressed: () {}, icon: const Icon(Icons.notifications_none))
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            // Search
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _searchController,
                      textInputAction: TextInputAction.search,
                      onSubmitted: (v) => _search(v),
                      decoration: InputDecoration(
                        hintText: 'Search',
                        prefixIcon: const Icon(Icons.search),
                        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton(
                    tooltip: 'Reset',
                    icon: const Icon(Icons.refresh),
                    onPressed: () {
                      _searchController.clear();
                      _loadHeadlines(category: _selectedCategory);
                    },
                  )
                ],
              ),
            ),

            // Trending big card
            if (trending != null)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Trending', style: TextStyle(fontWeight: FontWeight.w600)),
                    const SizedBox(height: 8),
                    GestureDetector(
                      onTap: () {
                        Navigator.push(context, MaterialPageRoute(builder: (_) => ArticleDetail(article: trending)));
                      },
                      child: Container(
                        height: 180,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(14),
                          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 8, offset: const Offset(0,3))],
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              flex: 2,
                              child: Padding(
                                padding: const EdgeInsets.all(12.0),
                                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                                  Text(trending.title, maxLines: 3, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                                  const Spacer(),
                                  Row(children: [
                                    if (trending.sourceName != null) Text(trending.sourceName!, style: const TextStyle(fontSize: 12)),
                                    const Spacer(),
                                    Text(_timeAgo(trending.publishedAt), style: const TextStyle(fontSize: 12, color: Colors.grey))
                                  ])
                                ]),
                              ),
                            ),
                            Expanded(
                              flex: 1,
                              child: ClipRRect(
                                borderRadius: const BorderRadius.only(topRight: Radius.circular(14), bottomRight: Radius.circular(14)),
                                child: trending.urlToImage != null
                                    ? CachedNetworkImage(
                                        imageUrl: trending.urlToImage!,
                                        fit: BoxFit.cover,
                                        height: double.infinity,
                                        width: double.infinity,
                                        placeholder: (c, s) => Container(color: Colors.grey[200]),
                                        errorWidget: (c, s, e) => Image.asset('assets/placeholder.png', fit: BoxFit.cover),
                                      )
                                    : Image.asset('assets/placeholder.png', fit: BoxFit.cover),
                              ),
                            )
                          ],
                        ),
                      ),
                    )
                  ],
                ),
              ),

            // Categories (tabs horizontally)
            SizedBox(
              height: 50,
              child: ListView.separated(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                scrollDirection: Axis.horizontal,
                itemCount: _categories.length,
                separatorBuilder: (_, __) => const SizedBox(width: 8),
                itemBuilder: (context, idx) {
                  final c = _categories[idx];
                  final selected = c == _selectedCategory;
                  return GestureDetector(
                    onTap: () => _loadHeadlines(category: c),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                      decoration: BoxDecoration(
                        color: selected ? Colors.blue.shade50 : Colors.white,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: selected ? Colors.blue : Colors.grey.shade200),
                        boxShadow: selected ? [BoxShadow(color: Colors.blue.withOpacity(0.08), blurRadius: 8)] : null,
                      ),
                      child: Center(child: Text(c, style: TextStyle(color: selected ? Colors.blue : Colors.black87))),
                    ),
                  );
                },
              ),
            ),

            // Articles list
            Expanded(
              child: RefreshIndicator(
                onRefresh: () => _loadHeadlines(category: _selectedCategory),
                child: _loading
                    ? const Center(child: CircularProgressIndicator())
                    : _error.isNotEmpty
                        ? Center(child: Text('Error: $_error'))
                        : _articles.isEmpty
                            ? const Center(child: Text('No articles'))
                            : ListView.separated(
                                padding: const EdgeInsets.fromLTRB(12, 12, 12, 12),
                                itemCount: _articles.length,
                                separatorBuilder: (_, __) => const SizedBox(height: 12),
                                itemBuilder: (context, idx) {
                                  final a = _articles[idx];
                                  return GestureDetector(
                                    onTap: () {
                                      Navigator.push(context, MaterialPageRoute(builder: (_) => ArticleDetail(article: a)));
                                    },
                                    child: ArticleTile(article: a, timeAgo: _timeAgo(a.publishedAt)),
                                  );
                                },
                              ),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _bottomIndex,
        onTap: (i) {
          setState(() => _bottomIndex = i);
          // Можно добавить навигацию на Explore/Bookmark/Profile
        },
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'),
          BottomNavigationBarItem(icon: Icon(Icons.explore_outlined), label: 'Explore'),
          BottomNavigationBarItem(icon: Icon(Icons.bookmark_border), label: 'Bookmark'),
          BottomNavigationBarItem(icon: Icon(Icons.person_outline), label: 'Profile'),
        ],
        selectedItemColor: Colors.blue,
        unselectedItemColor: Colors.grey,
        showUnselectedLabels: true,
        type: BottomNavigationBarType.fixed,
      ),
    );
  }
}
