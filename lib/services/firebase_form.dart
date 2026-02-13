import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:uuid/uuid.dart';

class FirebaseForm extends StatefulWidget {
  const FirebaseForm({super.key});

  @override
  State<FirebaseForm> createState() => _FirebaseFormState();
}

class _FirebaseFormState extends State<FirebaseForm> {
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _contentController = TextEditingController();
  String? _mood;

  Future<void> _saveDiaryEntry() async {
    final title = _titleController.text;
    final content = _contentController.text;
    final mood = _mood;
    if (title.isEmpty || content.isEmpty) return;

    final String entryId = const Uuid().v4();

    await FirebaseFirestore.instance.collection('diary_entries').doc(entryId).set({
      "title": title,
      "content": content,
      "mood": mood,
      "date": Timestamp.fromDate(DateTime.now()),
    });

    _titleController.clear();
    _contentController.clear();
    setState(() {
      _mood = null;
    });

    if (mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("Diary entry saved!")));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('New Diary Entry'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            TextField(
              controller: _titleController,
              decoration: const InputDecoration(
                labelText: 'Title',
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _contentController,
              decoration: const InputDecoration(
                labelText: 'Content',
              ),
              maxLines: 5,
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              value: _mood,
              decoration: const InputDecoration(labelText: 'Mood (optional)'),
              items: ['Happy', 'Sad', 'Neutral']
                  .map((mood) => DropdownMenuItem(
                        value: mood,
                        child: Text(mood),
                      ))
                  .toList(),
              onChanged: (value) => setState(() => _mood = value),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: _saveDiaryEntry,
              child: const Text('Save Entry'),
            ),
          ],
        ),
      ),
    );
  }
}