import 'package:cloud_firestore/cloud_firestore.dart';

class DiaryEntry {
  final String id;
  final String title;
  final String content;
  final DateTime date;
  final String? mood;

  DiaryEntry({
    required this.id,
    required this.title,
    required this.content,
    required this.date,
    this.mood,
  });

  factory DiaryEntry.fromMap(Map<String, dynamic> map, String documentId) {
    return DiaryEntry(
      id: documentId,
      title: map['title'] ?? '',
      content: map['content'] ?? '',
      date: (map['date'] as Timestamp).toDate(),
      mood: map['mood'],
    );
  }

  Map<String, dynamic> toMap() {
  return {
    'title': title,
    'content': content,
    'date': Timestamp.fromDate(date),
    'mood': mood,
  };
}
}