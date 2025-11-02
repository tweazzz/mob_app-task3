import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:flutter/services.dart';
import '../models/article.dart';
import 'package:cached_network_image/cached_network_image.dart';

class ArticleDetail extends StatelessWidget {
  final Article article;
  const ArticleDetail({super.key, required this.article});

  String _formatDateTime(DateTime? dt) {
    if (dt == null) return '';
    return DateFormat.yMMMMd().add_jm().format(dt.toLocal());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Article', style: TextStyle(color: Colors.black)),
        centerTitle: true,
        elevation: 0,
        backgroundColor: Colors.white,
        iconTheme: const IconThemeData(color: Colors.black),
        actions: [
          IconButton(
            tooltip: 'Copy link',
            icon: const Icon(Icons.link),
            onPressed: () {
              Clipboard.setData(ClipboardData(text: article.url));
              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Link copied to clipboard')));
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Image
            if (article.urlToImage != null)
              CachedNetworkImage(
                imageUrl: article.urlToImage!,
                width: double.infinity,
                height: 260,
                fit: BoxFit.cover,
                placeholder: (c, s) => Container(height: 260, child: const Center(child: CircularProgressIndicator())),
                errorWidget: (c, s, e) => Image.asset('assets/placeholder.png', width: double.infinity, height: 260, fit: BoxFit.cover),
              )
            else
              Image.asset('assets/placeholder.png', width: double.infinity, height: 260, fit: BoxFit.cover),

            // Meta + title + description + content
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                // Source chip + source id (if any) + publishedAt
                Row(
                  children: [
                    if (article.sourceName != null)
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                        decoration: BoxDecoration(
                          color: Colors.blue.shade50,
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Text(article.sourceName!, style: const TextStyle(fontWeight: FontWeight.w600)),
                      ),
                    const SizedBox(width: 8),
                    if (article.sourceId != null)
                      Text('id: ${article.sourceId!}', style: const TextStyle(color: Colors.grey, fontSize: 12)),
                    const Spacer(),
                    if (article.publishedAt != null) Text(_formatDateTime(article.publishedAt), style: const TextStyle(color: Colors.grey, fontSize: 12)),
                  ],
                ),

                const SizedBox(height: 12),

                // Title
                Text(article.title, style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),

                const SizedBox(height: 8),

                // Author
                if (article.author != null) Text('By ${article.author!}', style: const TextStyle(fontStyle: FontStyle.italic, color: Colors.black54)),

                const SizedBox(height: 12),

                // Description (short summary)
                if (article.description != null)
                  Text(article.description!, style: Theme.of(context).textTheme.bodyMedium),

                const SizedBox(height: 14),

                // Content (long)
                if (article.content != null)
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Divider(),
                      Text('Full text', style: Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600)),
                      const SizedBox(height: 8),
                      SelectableText(article.content!),
                    ],
                  ),

                const SizedBox(height: 18),

                // Buttons: open original
                Row(
                  children: [
                    ElevatedButton.icon(
                      onPressed: () async {
                        final uri = Uri.parse(article.url);
                        if (await canLaunchUrl(uri)) {
                          await launchUrl(uri, mode: LaunchMode.externalApplication);
                        } else {
                          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Could not open link')));
                        }
                      },
                      icon: const Icon(Icons.open_in_new),
                      label: const Text('Read original'),
                    ),
                    const SizedBox(width: 12),
                    OutlinedButton.icon(
                      onPressed: () {
                        Clipboard.setData(ClipboardData(text: article.url));
                        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Link copied to clipboard')));
                      },
                      icon: const Icon(Icons.copy),
                      label: const Text('Copy link'),
                    ),
                  ],
                ),

                const SizedBox(height: 24),
              ]),
            )
          ],
        ),
      ),
    );
  }
}
