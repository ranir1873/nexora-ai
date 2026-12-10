import 'package:archive/archive.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nexora_ai/core/services/app_builder.dart';
import 'package:nexora_ai/core/services/gemini_client.dart';

const String _validJson = '''
{"appName": "Todo App", "description": "A simple todo list.",
 "files": [
   {"path": "pubspec.yaml", "content": "name: todo_app\\n"},
   {"path": "lib/main.dart", "content": "void main() {}\\n"}
 ]}
''';

void main() {
  group('GeneratedProject.fromGeminiJson', () {
    test('parses a plain JSON project', () {
      final project = GeneratedProject.fromGeminiJson(_validJson);
      expect(project.appName, 'Todo App');
      expect(project.description, 'A simple todo list.');
      expect(project.files, hasLength(2));
      expect(project.files[1].path, 'lib/main.dart');
      expect(project.repoSlug, 'todo-app');
    });

    test('strips a ```json fence', () {
      final project =
          GeneratedProject.fromGeminiJson('```json\n$_validJson\n```');
      expect(project.appName, 'Todo App');
      expect(project.files, hasLength(2));
    });

    test('throws an honest error for non-JSON replies', () {
      expect(
        () => GeneratedProject.fromGeminiJson('not json at all'),
        throwsA(isA<GeminiException>()),
      );
    });

    test('throws when files are missing', () {
      expect(
        () => GeneratedProject.fromGeminiJson('{"appName": "X", "files": []}'),
        throwsA(isA<GeminiException>()),
      );
    });

    test('skips malformed file entries', () {
      final project = GeneratedProject.fromGeminiJson(
        '{"appName": "X", "files": ['
        '{"path": "", "content": "nope"}, '
        '{"path": "lib/main.dart", "content": "void main() {}"}]}',
      );
      expect(project.files, hasLength(1));
    });
  });

  group('GeneratedProject.slugify', () {
    test('lowercases and dashes names', () {
      expect(GeneratedProject.slugify('My Cool App! 2'), 'my-cool-app-2');
      expect(GeneratedProject.slugify('   '), 'nexora-app');
    });
  });

  test('buildProjectZip contains the source files + APK workflow', () {
    final project = GeneratedProject.fromGeminiJson(_validJson);
    final zipBytes = buildProjectZip(project);
    final archive = ZipDecoder().decodeBytes(zipBytes);
    final names = archive.files.map((f) => f.name).toSet();
    expect(names, contains('pubspec.yaml'));
    expect(names, contains('lib/main.dart'));
    expect(names, contains('.github/workflows/build-apk.yml'));
    final workflow = archive.findFile('.github/workflows/build-apk.yml')!;
    final workflowText = String.fromCharCodes(workflow.content as List<int>);
    expect(workflowText, contains('flutter build apk --release'));
    expect(workflowText, contains("java-version: '21'"));
  });
}
