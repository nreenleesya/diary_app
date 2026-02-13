import 'dart:async'; 
import 'package:diary_app/screens/auth_screen.dart';
import 'package:diary_app/utils/themes_provider.dart';
import 'package:flutter/material.dart';
import 'package:diary_app/models/diary_entry.dart';
import 'package:diary_app/screens/entry_screen.dart';
import 'package:diary_app/widgets/custom_app_bar.dart';
import 'package:diary_app/widgets/entry_card.dart';
import 'package:intl/intl.dart';
// Firebase imports
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:uuid/uuid.dart';
import 'package:provider/provider.dart';
import 'package:diary_app/utils/themes_provider.dart'; // Import your ThemeProvider

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key, this.onToggleTheme});

  final VoidCallback? onToggleTheme;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  void _logout() async {
    try {
      await FirebaseAuth.instance.signOut();
      if (mounted) {
        Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute(builder: (context) => const AuthScreen()),
          (Route<dynamic> route) => false,
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error logging out: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    // Access the current theme mode from the ThemeProvider
    final themeProvider = Provider.of<ThemeProvider>(context);
    final isDarkMode = themeProvider.themeMode == ThemeMode.dark;

    return Scaffold(
      appBar: CustomAppBar(
        title: 'My Journal', 
        actions: [
          IconButton(
            icon: Icon(isDarkMode ? Icons.wb_sunny_outlined : Icons.mode_night_outlined),
            onPressed: widget.onToggleTheme,
            tooltip: 'Toggle Theme',
          ),
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: _logout,
            tooltip: 'Logout',
          ),
        ], backgroundColor: null,
      ),
      body: const EntriesList(),
      floatingActionButton: FloatingActionButton(
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => const EntryScreen()),
        ),
        tooltip: 'New Entry',
        child: const Icon(Icons.add),
      ),
    );
  }
}

class EntriesList extends StatefulWidget {
  const EntriesList({super.key});

  @override
  State<EntriesList> createState() => _EntriesListState();
}

class _EntriesListState extends State<EntriesList> {
  late FirebaseFirestore _firestore;
  late FirebaseAuth _auth;
  String? _userId;
  late StreamSubscription<User?> _authStateSubscription;

  @override
  void initState() {
    super.initState();
    _firestore = FirebaseFirestore.instance;
    _auth = FirebaseAuth.instance;

    _authStateSubscription = _auth.authStateChanges().listen((User? user) {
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

  void _getOrCreateAnonymousUserId() async {
    if (_auth.currentUser == null) {
      try {
        UserCredential userCredential = await _auth.signInAnonymously();
        if (mounted) {
          setState(() {
            _userId = userCredential.user?.uid;
          });
        }
      } catch (e) {
        // Removed print statement as per linting rules
        // print("Failed to sign in anonymously: $e");
        if (mounted) {
          setState(() {
            _userId = const Uuid().v4();
          });
        }
      }
    }
  }

  @override
  void dispose() {
    _authStateSubscription.cancel();
    super.dispose();
  }

  void _deleteEntry(String entryId) async {
    if (_userId == null) {
      if (mounted) { // Guard against context use after async gap
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Error: User not identified. Cannot delete.')),
        );
      }
      return;
    }

    final bool confirmDelete = await showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Confirm Deletion'),
          content: const Text('Are you sure you want to delete this entry? This action cannot be undone.'),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: const Text('Delete', style: TextStyle(color: Colors.red)),
            ),
          ],
        );
      },
    ) ?? false;

    if (!mounted) return; // Added mounted check after showDialog

    if (!confirmDelete) {
      return;
    }

    try {
      const String appId = 'default-app-id';
      // Corrected Firestore path to match EntryScreen
      final DocumentReference entryDocRef = _firestore
          .collection('artifacts') // Corrected from 'Entries '
          .doc(appId)
          .collection('users')
          .doc(_userId!)
          .collection('diary_entries')
          .doc(entryId);

      await entryDocRef.delete();
      if (mounted) { // Added mounted check
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Entry deleted successfully!')),
        );
      }
    } on FirebaseException catch (e) {
      if (mounted) { // Added mounted check
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to delete entry: ${e.message}')),
        );
      }
    } catch (e) {
      if (mounted) { // Added mounted check
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('An unexpected error occurred: $e')),
        );
      }
    }
  }

  String _getDateGroup(DateTime date) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final yesterday = DateTime(now.year, now.month, now.day - 1);
    final aWeekAgo = now.subtract(const Duration(days: 7));

    if (date.year == today.year && date.month == today.month && date.day == today.day) {
      return 'Today';
    } else if (date.year == yesterday.year && date.month == yesterday.month && date.day == yesterday.day) {
      return 'Yesterday';
    } else if (date.isAfter(aWeekAgo)) {
      return DateFormat('EEEE').format(date);
    } else {
      return DateFormat('MMMM d, y').format(date);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_userId == null) {
      return const Center(child: CircularProgressIndicator());
    }

    const String appId = 'default-app-id';
    // Corrected Firestore path to match EntryScreen
    final CollectionReference diaryCollection = _firestore
        .collection('artifacts') // Corrected from 'Entries'
        .doc(appId)
        .collection('users')
        .doc(_userId!)
        .collection('diary_entries');

    return StreamBuilder<QuerySnapshot>(
      stream: diaryCollection.snapshots(),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return Center(child: Text('Error: ${snapshot.error}'));
        }

        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        final List<DiaryEntry> entries = snapshot.data!.docs.map((doc) {
          return DiaryEntry.fromMap(doc.data() as Map<String, dynamic>, doc.id);
        }).toList();

        entries.sort((a, b) => b.date.compareTo(a.date));

        if (entries.isEmpty) {
          return Center(
            child: Text(
              'No diary entries yet. Click "+" to add one!',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Theme.of(context).hintColor,
                  ),
            ),
          );
        }

        final Map<String, List<DiaryEntry>> groupedEntries = {};
        for (var entry in entries) {
          final group = _getDateGroup(entry.date);
          if (!groupedEntries.containsKey(group)) {
            groupedEntries[group] = [];
          }
          groupedEntries[group]!.add(entry);
        }

        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: groupedEntries.keys.length,
          itemBuilder: (context, groupIndex) {
            final groupName = groupedEntries.keys.elementAt(groupIndex);
            final groupEntries = groupedEntries[groupName]!;

            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 16.0),
                  child: Text(
                    groupName,
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: Theme.of(context).textTheme.titleLarge?.color,
                        ),
                  ),
                ),
                GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: 16.0,
                    mainAxisSpacing: 16.0,
                    childAspectRatio: 0.9,
                  ),
                  itemCount: groupEntries.length,
                  itemBuilder: (context, entryIndex) {
                    final entry = groupEntries[entryIndex];
                    return EntryCard(
                      entry: entry,
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => EntryScreen(entry: entry),
                          ),
                        );
                      },
                      onDelete: () => _deleteEntry(entry.id),
                    );
                  },
                ),
              ],
            );
          },
        );
      },
    );
  }
}
