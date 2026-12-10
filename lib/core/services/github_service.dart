import 'dart:convert';

import 'package:dio/dio.dart';

/// Minimal GitHub REST client for Build Hub's optional "push to GitHub"
/// step. The token comes from Settings on the user's phone — never
/// hardcoded, never logged. Without a token Build Hub still generates
/// the full code + ZIP export; GitHub push is only an extra option.
class GitHubService {
  GitHubService({required this.token, Dio? dio})
      : _dio = dio ??
            Dio(
              BaseOptions(
                baseUrl: 'https://api.github.com',
                connectTimeout: const Duration(seconds: 20),
                receiveTimeout: const Duration(seconds: 60),
                headers: {
                  'Content-Type': 'application/json',
                  'Accept': 'application/vnd.github+json',
                  'X-GitHub-Api-Version': '2022-11-28',
                  'Authorization': 'Bearer $token',
                },
              ),
            );

  final String token;
  final Dio _dio;

  /// Creates a public repo under the token owner's account.
  /// Returns the repo's web URL.
  Future<String> createRepo(String name, String description) async {
    try {
      final response = await _dio.post<Map<String, dynamic>>(
        '/user/repos',
        data: {
          'name': name,
          'description': description,
          'private': false,
          'auto_init': false,
        },
      );
      final url = response.data?['html_url'];
      if (url is! String) {
        throw GitHubException('রিপো বানানো গেল, কিন্তু লিংক পাওয়া যায়নি।');
      }
      return url;
    } on DioException catch (e) {
      throw _friendlyError(e, 'রিপো বানানো যায়নি');
    }
  }

  /// Uploads one file to [owner]/[repo] at [path] (creates or updates).
  Future<void> uploadFile({
    required String owner,
    required String repo,
    required String path,
    required String content,
    required String message,
  }) async {
    final encoded = '/repos/$owner/$repo/contents/$path';
    try {
      await _dio.put<Map<String, dynamic>>(
        encoded,
        data: {
          'message': message,
          'content': base64Encode(utf8.encode(content)),
        },
      );
    } on DioException catch (e) {
      // 422 usually means the file already exists — fetch its sha and
      // retry as an update instead of failing the whole push.
      if (e.response?.statusCode == 422) {
        final sha = await _fileSha(owner, repo, path);
        if (sha != null) {
          await _dio.put<Map<String, dynamic>>(
            encoded,
            data: {
              'message': message,
              'content': base64Encode(utf8.encode(content)),
              'sha': sha,
            },
          );
          return;
        }
      }
      throw _friendlyError(e, 'ফাইল আপলোড হয়নি ($path)');
    }
  }

  /// Triggers the repo's GitHub Actions APK workflow (workflow_dispatch).
  /// The pushed project includes .github/workflows/build-apk.yml, so
  /// GitHub builds the APK in the cloud — the phone never compiles it.
  Future<void> dispatchApkWorkflow({
    required String owner,
    required String repo,
  }) async {
    try {
      await _dio.post<dynamic>(
        '/repos/$owner/$repo/actions/workflows/build-apk.yml/dispatches',
        data: {'ref': 'main'},
      );
    } on DioException catch (e) {
      throw _friendlyError(e, 'APK build চালু করা যায়নি');
    }
  }

  Future<String?> _fileSha(String owner, String repo, String path) async {
    try {
      final response = await _dio.get<Map<String, dynamic>>(
        '/repos/$owner/$repo/contents/$path',
      );
      final sha = response.data?['sha'];
      return sha is String ? sha : null;
    } on DioException {
      return null;
    }
  }

  GitHubException _friendlyError(DioException e, String what) {
    final status = e.response?.statusCode;
    if (status == 401 || status == 403) {
      return GitHubException(
        '$what — GitHub Token ঠিক নয় বা অনুমতি নেই। Settings-এ সঠিক token বসাও।',
      );
    }
    if (status == 422) {
      return GitHubException(
        '$what — এই নামে রিপো হয়তো আগেই আছে। অ্যাপের নাম বদলে আবার চেষ্টা করো।',
      );
    }
    if (e.type == DioExceptionType.connectionError ||
        e.type == DioExceptionType.connectionTimeout) {
      return GitHubException(
        '$what — ইন্টারনেট পাওয়া যাচ্ছে না।',
      );
    }
    return GitHubException(
      '$what${status != null ? ' (HTTP $status)' : ''} — আবার চেষ্টা করো।',
    );
  }
}

class GitHubException implements Exception {
  GitHubException(this.userMessage);

  final String userMessage;

  @override
  String toString() => 'GitHubException: $userMessage';
}
