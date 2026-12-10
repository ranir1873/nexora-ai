import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:nexora_ai/core/services/gemini_client.dart';

void main() {
  group('GeminiClient.extractText', () {
    test('returns the first text part', () {
      final json = {
        'candidates': [
          {
            'content': {
              'parts': [
                {'text': 'Hello from Gemini'},
                {'text': 'second part'},
              ],
            },
          },
        ],
      };
      expect(GeminiClient.extractText(json), 'Hello from Gemini');
    });

    test('returns null when there are no candidates', () {
      expect(GeminiClient.extractText({}), isNull);
      expect(GeminiClient.extractText({'candidates': []}), isNull);
    });

    test('returns null when parts have no text', () {
      final json = {
        'candidates': [
          {
            'content': {
              'parts': [
                {'inlineData': {'mimeType': 'image/png', 'data': 'AAA='}},
              ],
            },
          },
        ],
      };
      expect(GeminiClient.extractText(json), isNull);
    });
  });

  group('GeminiClient.extractImageBytes', () {
    test('decodes the first inline image part', () {
      final raw = utf8.encode('fake-image-bytes');
      final json = {
        'candidates': [
          {
            'content': {
              'parts': [
                {'text': 'Here is your image'},
                {
                  'inlineData': {
                    'mimeType': 'image/jpeg',
                    'data': base64Encode(raw),
                  },
                },
              ],
            },
          },
        ],
      };
      expect(GeminiClient.extractImageBytes(json), raw);
    });

    test('returns null when no image part exists', () {
      final json = {
        'candidates': [
          {
            'content': {
              'parts': [
                {'text': 'no image here'},
              ],
            },
          },
        ],
      };
      expect(GeminiClient.extractImageBytes(json), isNull);
    });

    test('returns null on malformed base64', () {
      final json = {
        'candidates': [
          {
            'content': {
              'parts': [
                {
                  'inlineData': {
                    'mimeType': 'image/png',
                    'data': '!!!not-base64!!!',
                  },
                },
              ],
            },
          },
        ],
      };
      expect(GeminiClient.extractImageBytes(json), isNull);
    });
  });

  group('GeminiClient.extractApiErrorMessage', () {
    test('reads error.message from an API error body', () {
      expect(
        GeminiClient.extractApiErrorMessage({
          'error': {'message': 'API key not valid.', 'status': 'INVALID_ARGUMENT'},
        }),
        'API key not valid.',
      );
    });

    test('returns null for bodies without an error message', () {
      expect(GeminiClient.extractApiErrorMessage({}), isNull);
      expect(GeminiClient.extractApiErrorMessage('plain string'), isNull);
      expect(GeminiClient.extractApiErrorMessage(null), isNull);
    });
  });

  test('no-key message is honest Bengali, never a fake answer', () {
    expect(kGeminiKeyNeededMessage, contains('Gemini Key'));
    expect(kGeminiKeyNeededMessage, contains('Settings'));
    expect(kGeminiKeyNeededMessage, isNot(contains('foundation build')));
  });
}
