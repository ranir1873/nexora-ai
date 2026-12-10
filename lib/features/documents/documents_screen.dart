import 'package:material_ui/material_ui.dart';
import 'package:file_picker/file_picker.dart';

import '../../core/theme/app_theme.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/nexora_logo.dart';

/// Documents screen, per the reference Home card ("Documents —
/// Analyze Files"): pick a file from the device and see a summary
/// placeholder. The document feature agent wires real analysis here.
class DocumentsScreen extends StatefulWidget {
  const DocumentsScreen({super.key});

  @override
  State<DocumentsScreen> createState() => _DocumentsScreenState();
}

class _DocumentsScreenState extends State<DocumentsScreen> {
  final List<PlatformFile> _files = [];

  Future<void> _pickFile() async {
    final result = await FilePicker.platform.pickFiles(
      allowMultiple: true,
      type: FileType.any,
    );
    if (result == null) return;
    setState(() => _files.addAll(result.files));
  }

  String _sizeLabel(int bytes) {
    if (bytes < 1024) return '$bytes B';
    if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(1)} KB';
    return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Documents'),
        actions: const [
          Padding(
            padding: EdgeInsets.only(right: NexoraSpacing.md),
            child: Center(child: CrownIcon(size: 22)),
          ),
        ],
      ),
      body: _files.isEmpty
          ? EmptyState(
              title: 'No documents yet',
              subtitle:
                  'Pick a file to analyze it with NEXORA AI. Files stay on your phone.',
              assetPath: 'assets/images/document_assistant.png',
              icon: Icons.description_outlined,
              actionLabel: 'Pick a file',
              onAction: _pickFile,
            )
          : ListView.builder(
              padding: const EdgeInsets.all(NexoraSpacing.md),
              itemCount: _files.length,
              itemBuilder: (context, index) {
                final file = _files[index];
                return Card(
                  child: ListTile(
                    leading: const Icon(
                      Icons.description_outlined,
                      color: NexoraColors.brightEmerald,
                    ),
                    title: Text(file.name),
                    subtitle: Text(
                      '${file.extension ?? ''} · ${_sizeLabel(file.size)}',
                    ),
                    trailing: TextButton(
                      onPressed: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              'Analysis for "${file.name}" is being connected.',
                            ),
                          ),
                        );
                      },
                      child: const Text('Analyze'),
                    ),
                  ),
                );
              },
            ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _pickFile,
        icon: const Icon(Icons.upload_file),
        label: const Text('Pick a file'),
      ),
    );
  }
}
