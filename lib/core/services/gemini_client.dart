import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';

import '../config/app_config.dart';

/// Honest Bengali message shown whenever AI needs a Gemini key and none
/// is saved in Settings. The app NEVER invents an AI answer — it says
/// this instead.
const String kGeminiKeyNeededMessage =
    '⚠️ AI চালু করতে Settings-এ Gemini Key বসাও।\n\n'
    'Settings → AI সেটআপ → Gemini API Key-তে তোমার ফ্রি key বসাও।\n'
    'ফ্রি key পাওয়া যায় Google AI Studio থেকে (aistudio.google.com → '
    'Get API Key)। Key শুধু এই ফোনে থাকে, কোথাও পাঠানো হয় না।\n\n'
    'Key ছাড়া আসল AI উত্তর দেওয়া যায় না, তাই ভুল উত্তর না দিয়ে এটা জানাচ্ছি।';

/// Honest Bengali message shown when Build Hub needs a GitHub token.
const String kGithubNeededMessage =
    'GitHub-এ push করতে Settings → AI সেটআপ-এ GitHub Token আর Username বসাও।\n'
    'তবে চিন্তা নেই — Token ছাড়াও পুরো অ্যাপের কোড বানানো আর ZIP ডাউনলোড করা যাবে।';

/// Bengali-friendly system prompt used for chat + general answers.
const String kNexoraSystemPrompt =
    'You are NEXORA, a helpful AI assistant inside the NEXORA AI app. '
    'The user speaks Bengali, Hindi or English — always answer in the '
    'same language the user wrote in. Answer clearly and honestly. '
    'If you do not know something, say so instead of guessing. '
    'Use markdown for formatting when it helps.';

/// Error thrown when the Gemini API call fails. [userMessage] is safe
/// to show in the UI (Bengali/English, never contains the API key).
class GeminiException implements Exception {
  GeminiException(this.userMessage, {this.statusCode});

  final String userMessage;
  final int? statusCode;

  @override
  String toString() => 'GeminiException($statusCode): $userMessage';
}

/// Minimal Gemini client (Google Generative Language API, v1beta).
///
/// The API key comes from Settings on the user's phone — it is NEVER
/// hardcoded, never logged, and only sent to Google's API over HTTPS.
/// No key is bundled in the app.
class GeminiClient {
  GeminiClient({required this.apiKey, Dio? dio})
      : _dio = dio ??
            Dio(
              BaseOptions(
                connectTimeout: const Duration(seconds: 20),
                receiveTimeout: const Duration(seconds: 120),
                headers: const {'Content-Type': 'application/json'},
              ),
            );

  final String apiKey;
  final Dio _dio;

  static const String _base =
      'https://generativelanguage.googleapis.com/v1beta/models';

  /// Generate a text reply with [AppConfig.defaultGeminiModel].
  /// [history] is prior chat turns as {'role': 'user'|'assistant',
  /// 'content': ...} — only the last few are sent.
  Future<String> generateText(
    String prompt, {
    String? systemPrompt,
    List<Map<String, String>>? history,
    int maxOutputTokens = 4096,
  }) async {
    final contents = <Map<String, dynamic>>[];
    for (final turn in (history ?? []).take(10)) {
      contents.add({
        'role': turn['role'] == 'assistant' ? 'model' : 'user',
        'parts': [
          {'text': turn['content']},
        ],
      });
    }
    contents.add({
      'parts': [
        {'text': prompt},
      ],
    });
    final data = await _generateContent(
      AppConfig.defaultGeminiModel,
      {
        'contents': contents,
        if (systemPrompt != null)
          'systemInstruction': {
            'parts': [
              {'text': systemPrompt},
            ],
          },
        'generationConfig': {
          'temperature': 0.7,
          'maxOutputTokens': maxOutputTokens,
        },
      },
    );
    final text = extractText(data);
    if (text == null || text.trim().isEmpty) {
      throw GeminiException(
        'Gemini খালি উত্তর দিলো — আবার চেষ্টা করো।',
      );
    }
    return text;
  }

  /// Generate an image with the Gemini image model. Returns raw image
  /// bytes (JPEG/PNG) the UI can show, download and share.
  Future<Uint8List> generateImage(
    String prompt, {
    String aspectRatio = '16:9',
  }) async {
    final data = await _generateContent(
      AppConfig.defaultGeminiImageModel,
      {
        'contents': [
          {
            'parts': [
              {
                'text': '$prompt (aspect ratio $aspectRatio)',
              },
            ],
          },
        ],
        'generationConfig': {
          'responseModalities': ['TEXT', 'IMAGE'],
        },
      },
    );
    final bytes = extractImageBytes(data);
    if (bytes == null) {
      throw GeminiException(
        'ছবি বানানো যায়নি — প্রম্পট বদলে আবার চেষ্টা করো।',
      );
    }
    return bytes;
  }

  Future<Map<String, dynamic>> _generateContent(
    String model,
    Map<String, dynamic> body,
  ) async {
    try {
      final response = await _dio.post<Map<String, dynamic>>(
        '$_base/$model:generateContent',
        queryParameters: {'key': apiKey},
        data: body,
      );
      return response.data ?? {};
    } on DioException catch (e) {
      throw _friendlyError(e);
    }
  }

  GeminiException _friendlyError(DioException e) {
    final status = e.response?.statusCode;
    final apiMessage = extractApiErrorMessage(e.response?.data);
    if (status == 400 || status == 403) {
      return GeminiException(
        'Gemini Key-টি ঠিক নয় বা এই মডেলের অনুমতি নেই। Settings-এ সঠিক '
        'ফ্রি key বসাও।${apiMessage != null ? '\n($apiMessage)' : ''}',
        statusCode: status,
      );
    }
    if (status == 429) {
      return GeminiException(
        'ফ্রি লিমিট শেষ — একটু পরে আবার চেষ্টা করো।',
        statusCode: status,
      );
    }
    if (e.type == DioExceptionType.connectionTimeout ||
        e.type == DioExceptionType.receiveTimeout ||
        e.type == DioExceptionType.connectionError) {
      return GeminiException(
        'ইন্টারনেট পাওয়া যাচ্ছে না — সংযোগ দেখে আবার চেষ্টা করো।',
      );
    }
    return GeminiException(
      'Gemini-তে সমস্যা হয়েছে${status != null ? ' (HTTP $status)' : ''} — '
      'আবার চেষ্টা করো।',
      statusCode: status,
    );
  }

  /// Pure parser: first text part of the first candidate, or null.
  /// Unit-tested in test/gemini_client_test.dart.
  static String? extractText(Map<String, dynamic> json) {
    final parts = _candidateParts(json);
    for (final part in parts) {
      final text = part['text'];
      if (text is String && text.isNotEmpty) return text;
    }
    return null;
  }

  /// Pure parser: first inline image part (base64) of the first
  /// candidate, decoded to bytes, or null.
  static Uint8List? extractImageBytes(Map<String, dynamic> json) {
    final parts = _candidateParts(json);
    for (final part in parts) {
      final inline = part['inlineData'];
      if (inline is Map<String, dynamic>) {
        final data = inline['data'];
        if (data is String && data.isNotEmpty) {
          try {
            return base64Decode(data);
          } on FormatException {
            return null;
          }
        }
      }
    }
    return null;
  }

  /// Pure parser: the API's error message, if the error body has one.
  static String? extractApiErrorMessage(dynamic errorBody) {
    if (errorBody is Map<String, dynamic>) {
      final error = errorBody['error'];
      if (error is Map<String, dynamic>) {
        final message = error['message'];
        if (message is String && message.isNotEmpty) return message;
      }
    }
    return null;
  }

  static List<Map<String, dynamic>> _candidateParts(
    Map<String, dynamic> json,
  ) {
    final candidates = json['candidates'];
    if (candidates is! List || candidates.isEmpty) return const [];
    final first = candidates.first;
    if (first is! Map<String, dynamic>) return const [];
    final content = first['content'];
    if (content is! Map<String, dynamic>) return const [];
    final parts = content['parts'];
    if (parts is! List) return const [];
    return parts.whereType<Map<String, dynamic>>().toList();
  }
}
