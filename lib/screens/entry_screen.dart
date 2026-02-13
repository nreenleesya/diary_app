import 'package:flutter/material.dart';
import 'package:diary_app/models/diary_entry.dart';
import 'package:diary_app/widgets/custom_app_bar.dart';
import 'package:diary_app/utils/constants.dart'; 
// Firebase imports
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:uuid/uuid.dart';

class EntryScreen extends StatefulWidget {
  const EntryScreen({super.key, this.entry});

  final DiaryEntry? entry;

  @override
  State<EntryScreen> createState() => _EntryScreenState();
}

class _EntryScreenState extends State<EntryScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _titleController;
  late TextEditingController _contentController;
  String? _mood;

  late FirebaseFirestore _firestore;
  late FirebaseAuth _auth;
  String? _userId; // This will hold the consistent user ID

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: widget.entry?.title ?? '');
    _contentController = TextEditingController(text: widget.entry?.content ?? '');
    _mood = widget.entry?.mood;

    _firestore = FirebaseFirestore.instance;
    _auth = FirebaseAuth.instance;

    _auth.authStateChanges().listen((User? user) {
      if (mounted) {
        setState(() {
          _userId = user?.uid;
          if (_userId == null) {
            _getOrCreateAnonymousUserId();
          }
        });
      }
    });
    if (_auth.currentUser != null) {
      _userId = _auth.currentUser!.uid;
    } else {
      _getOrCreateAnonymousUserId();
    }
  }

  // Function to get or create a persistent anonymous user ID
  void _getOrCreateAnonymousUserId() async {
    if (_auth.currentUser == null) {
      try {
        UserCredential userCredential = await _auth.signInAnonymously();
        setState(() {
          _userId = userCredential.user?.uid;
        });
      } catch (e) {
        print("Failed to sign in anonymously: $e");
        setState(() {
          _userId = const Uuid().v4(); // Fallback to random UUID if anonymous sign-in fails
        });
      }
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _contentController.dispose();
    super.dispose();
  }

  void _saveEntry() async {
    if (_formKey.currentState?.validate() ?? false) {
      if (_userId == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Error: User not identified. Please try again or log in.')),
        );
        return;
      }

      final String title = _titleController.text;
      final String content = _contentController.text;
      final DateTime now = DateTime.now();
      final String? currentMood = _mood;

      try {
        // Corrected Firestore path to match EntriesList and Canvas recommendations
        const String appId = 'default-app-id'; // Use 'default-app-id' or your actual __app_id
        final CollectionReference diaryCollection = _firestore
            .collection('artifacts') // Corrected: Start with 'artifacts'
            .doc(appId)              // Corrected: Include appId document
            .collection('users')     // Corrected: Include 'users' collection
            .doc(_userId!)           // Corrected: Include userId document
            .collection('diary_entries'); // Corrected: Use 'diary_entries' as the final collection

        if (widget.entry == null) {
          final String newId = const Uuid().v4();
          final DiaryEntry newEntry = DiaryEntry(
            id: newId,
            title: title,
            content: content,
            date: now,
            mood: currentMood,
          );

          await diaryCollection.doc(newId).set(newEntry.toMap());
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('New entry saved successfully!')),
          );
        } else {
          final DiaryEntry updatedEntry = DiaryEntry(
            id: widget.entry!.id,
            title: title,
            content: content,
            date: widget.entry!.date,
            mood: currentMood,
          );

          await diaryCollection.doc(updatedEntry.id).update(updatedEntry.toMap());
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Entry updated successfully!')),
          );
        }
        Navigator.pop(context);
      } on FirebaseException catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to save entry: ${e.message}')),
        );
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('An unexpected error occurred: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBar(
        title: widget.entry == null ? 'New Entry' : 'Edit Entry',
        actions: [
          TextButton(
            onPressed: _saveEntry,
            child: const Text(
              'Save',
              style: TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ], backgroundColor: null,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              TextFormField(
                controller: _titleController,
                decoration: const InputDecoration(
                  labelText: 'Title',
                  border: OutlineInputBorder(),
                ),
                style: AppTextStyles.title,
                validator: (value) => value?.isEmpty ?? true ? 'Please enter a title' : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _contentController,
                decoration: const InputDecoration(
                  labelText: 'Content',
                  border: OutlineInputBorder(),
                  alignLabelWithHint: true,
                ),
                maxLines: 15,
                style: AppTextStyles.body,
                validator: (value) => value?.isEmpty ?? true ? 'Please enter content' : null,
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                value: _mood,
                decoration: const InputDecoration(
                  labelText: 'Mood (optional)',
                  border: OutlineInputBorder(),
                ),
                items: ['Happy', 'Sad', 'Neutral', 'Excited', 'Calm']
                    .map((mood) => DropdownMenuItem(
                          value: mood,
                          child: Text(mood),
                        ))
                    .toList(),
                onChanged: (value) => setState(() => _mood = value),
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }
}
