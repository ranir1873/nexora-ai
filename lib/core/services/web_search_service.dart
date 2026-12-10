import 'package:dio/dio.dart';

/// A single web search result (title, snippet, URL).
class WebSearchResult {
  const WebSearchResult({
    required this.title,
    required this.snippet,
    required this.url,
  });

  final String title;
  final String snippet;
  final String url;
}

/// Free, keyless web search via DuckDuckGo's HTML endpoint — the same
/// provider the Node backend uses. No key, no account, no backend
/// server needed. Results are parsed from the returned HTML; if the
/// provider fails, the caller shows an honest error — never invented
/// results.
class WebSearchService {
  WebSearchService({Dio? dio})
      : _dio = dio ??
            Dio(
              BaseOptions(
                connectTimeout: const Duration(seconds: 15),
                receiveTimeout: const Duration(seconds: 20),
                headers: const {
                  'User-Agent':
                      'Mozilla/5.0 (Linux; Android 13) AppleWebKit/537.36 '
                          '(KHTML, like Gecko) Chrome/120.0 Mobile Safari/537.36',
                },
              ),
            );

  final Dio _dio;

  Future<List<WebSearchResult>> search(String query) async {
    try {
      final response = await _dio.get<String>(
        'https://html.duckduckgo.com/html/',
        queryParameters: {'q': query},
      );
      final html = response.data ?? '';
      final results = parseHtml(html);
      if (results.isEmpty) {
        throw WebSearchException(
          'এই বিষয়ে কিছু পাওয়া যায়নি — অন্য শব্দে খুঁজে দেখো।',
        );
      }
      return results;
    } on DioException {
      throw WebSearchException(
        'সার্চ করা যাচ্ছে না — ইন্টারনেট দেখে আবার চেষ্টা করো।',
      );
    }
  }

  /// Pure parser for DuckDuckGo HTML results. Unit-tested in
  /// test/web_search_test.dart.
  static List<WebSearchResult> parseHtml(String html) {
    final results = <WebSearchResult>[];
    // Each result: <a rel="nofollow" class="result__a" href="...">Title</a>
    // followed somewhere after by <a class="result__snippet" ...>Snippet</a>
    final linkPattern = RegExp(
      r'<a[^>]*class="result__a"[^>]*href="([^"]+)"[^>]*>(.*?)</a>',
      dotAll: true,
    );
    final snippetPattern = RegExp(
      r'<a[^>]*class="result__snippet"[^>]*>(.*?)</a>',
      dotAll: true,
    );
    for (final match in linkPattern.allMatches(html)) {
      final rawHref = match.group(1) ?? '';
      final rawTitle = match.group(2) ?? '';
      final title = _cleanText(rawTitle);
      if (title.isEmpty) continue;
      final url = _realUrl(rawHref);
      if (url.isEmpty) continue;
      // Snippet: the first snippet link after this result link.
      String snippet = '';
      final tail = html.substring(match.end);
      final snippetMatch = snippetPattern.firstMatch(tail);
      // Only take it if it comes before the next result link.
      final nextLink = linkPattern.firstMatch(tail);
      if (snippetMatch != null &&
          (nextLink == null || snippetMatch.start < nextLink.start)) {
        snippet = _cleanText(snippetMatch.group(1) ?? '');
      }
      results.add(
        WebSearchResult(title: title, snippet: snippet, url: url),
      );
      if (results.length >= 10) break;
    }
    return results;
  }

  /// DuckDuckGo wraps result URLs as `//duckduckgo.com/l/?uddg=<encoded>`.
  /// Unwrap to the real destination URL.
  static String _realUrl(String href) {
    var url = href.trim();
    if (url.startsWith('//')) url = 'https:$url';
    final uddg = RegExp(r'[?&]uddg=([^&]+)').firstMatch(url);
    if (uddg != null) {
      try {
        return Uri.decodeFull(uddg.group(1)!);
      } on ArgumentError {
        return '';
      }
    }
    if (url.startsWith('http://') || url.startsWith('https://')) return url;
    return '';
  }

  static String _cleanText(String raw) {
    var text = raw.replaceAll(RegExp(r'<[^>]*>'), '');
    text = text
        .replaceAll('&amp;', '&')
        .replaceAll('&lt;', '<')
        .replaceAll('&gt;', '>')
        .replaceAll('&quot;', '"')
        .replaceAll('&#x27;', "'")
        .replaceAll('&#39;', "'")
        .replaceAll('&nbsp;', ' ');
    // Numeric entities like &#123;
    text = text.replaceAllMapped(
      RegExp(r'&#(\d+);'),
      (m) => String.fromCharCode(int.tryParse(m.group(1)!) ?? 32),
    );
    return text.trim().replaceAll(RegExp(r'\s+'), ' ');
  }
}

class WebSearchException implements Exception {
  WebSearchException(this.userMessage);

  final String userMessage;

  @override
  String toString() => 'WebSearchException: $userMessage';
}
