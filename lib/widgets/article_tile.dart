import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../models/article.dart';

class ArticleTile extends StatelessWidget {
  final Article article;
  final String timeAgo;
  const ArticleTile({super.key, required this.article, required this.timeAgo});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 6, offset: const Offset(0,2))],
      ),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: const BorderRadius.only(topLeft: Radius.circular(12), bottomLeft: Radius.circular(12)),
            child: SizedBox(
              width: 96,
              height: 86,
              child: article.urlToImage != null
                  ? CachedNetworkImage(
                      imageUrl: article.urlToImage!,
                      fit: BoxFit.cover,
                      placeholder: (c, s) => Container(color: Colors.grey[200]),
                      errorWidget: (c, s, e) => Image.asset('assets/placeholder.png', fit: BoxFit.cover),
                    )
                  : Image.asset('assets/placeholder.png', fit: BoxFit.cover),
            ),
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(12.0),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(
                  article.title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                Row(children: [
                  if (article.sourceName != null) Text(article.sourceName!, style: const TextStyle(fontSize: 12, color: Colors.grey)),
                  const Spacer(),
                  Text(timeAgo, style: const TextStyle(fontSize: 12, color: Colors.grey)),
                  const SizedBox(width: 8),
                  const Icon(Icons.more_horiz, size: 18, color: Colors.grey)
                ])
              ]),
            ),
          )
        ],
      ),
    );
  }
}
