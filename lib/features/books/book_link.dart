import '../../core/api/json_read.dart';

/// A link from a work page: {"title": "...", "url": "...", "type": {...}}.
class BookLink {
  const BookLink({required this.title, required this.url});

  final String title;
  final String url;

  factory BookLink.fromJson(Map<String, dynamic> j) =>
      BookLink(title: j.str('title'), url: j.str('url'));

  Map<String, dynamic> toJson() => {'title': title, 'url': url};
}
