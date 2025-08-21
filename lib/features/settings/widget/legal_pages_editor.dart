import 'package:flutter/material.dart';

class LegalPagesEditor extends StatefulWidget {
  final String title;
  final String initialContent;
  final void Function(String) onSave;

  const LegalPagesEditor({
    Key? key,
    required this.title,
    required this.initialContent,
    required this.onSave,
  }) : super(key: key);

  @override
  State<LegalPagesEditor> createState() => _LegalPagesEditorState();
}

class _LegalPagesEditorState extends State<LegalPagesEditor> {
  late TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initialContent);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _save() {
    widget.onSave(_controller.text);
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.all(12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(widget.title, style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 12),
            TextField(
              controller: _controller,
              maxLines: 12,
              decoration: const InputDecoration(
                border: OutlineInputBorder(),
                hintText: 'Enter content here...',
              ),
            ),
            const SizedBox(height: 12),
            ElevatedButton(onPressed: _save, child: const Text('Save')),
          ],
        ),
      ),
    );
  }
}
