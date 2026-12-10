import 'package:flutter_test/flutter_test.dart';
import 'package:nexora_ai/core/services/web_search_service.dart';

const String _sampleHtml = '''
<div class="result">
  <a rel="nofollow" class="result__a" href="//duckduckgo.com/l/?uddg=https%3A%2F%2Fflutter.dev%2F&amp;rut=abc">Flutter &amp; Dart</a>
  <a class="result__snippet" href="https://flutter.dev/">Build apps for any screen &lt;fast&gt;.</a>
</div>
<div class="result">
  <a rel="nofollow" class="result__a" href="https://example.com/tools">Top 10 AI Tools</a>
  <a class="result__snippet" href="https://example.com/tools">Boost your productivity today.</a>
</div>
''';

void main() {
  group('WebSearchService.parseHtml', () {
    test('parses titles, unwraps uddg links and cleans snippets', () {
      final results = WebSearchService.parseHtml(_sampleHtml);
      expect(results, hasLength(2));

      expect(results[0].title, 'Flutter & Dart');
      expect(results[0].url, 'https://flutter.dev/');
      expect(results[0].snippet, 'Build apps for any screen <fast>.');

      expect(results[1].title, 'Top 10 AI Tools');
      expect(results[1].url, 'https://example.com/tools');
      expect(results[1].snippet, 'Boost your productivity today.');
    });

    test('returns an empty list for HTML without results', () {
      expect(WebSearchService.parseHtml('<html><body>no results</body></html>'), isEmpty);
      expect(WebSearchService.parseHtml(''), isEmpty);
    });

    test('skips results with an empty title', () {
      const html = '''
<a rel="nofollow" class="result__a" href="https://example.com/"></a>
<a rel="nofollow" class="result__a" href="https://example.com/ok">OK result</a>
<a class="result__snippet" href="https://example.com/ok">snippet</a>
''';
      final results = WebSearchService.parseHtml(html);
      expect(results, hasLength(1));
      expect(results[0].title, 'OK result');
    });
  });
}
