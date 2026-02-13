import 'package:flutter/material.dart';
import 'package:diary_app/models/diary_entry.dart';
import 'package:intl/intl.dart'; // For formatting time

class EntryCard extends StatelessWidget {
  const EntryCard({
    super.key,
    required this.entry,
    this.onTap,
    this.onDelete,
  });

  final DiaryEntry entry;
  final VoidCallback? onTap;
  final VoidCallback? onDelete;

  // Helper to get tag color based on mood (or a new 'tag' property if you add one)
  Color _getTagColor(String? mood) {
    switch (mood?.toLowerCase()) {
      case 'personal':
        return Colors.purple;
      case 'work':
        return Colors.blue;
      case 'ideas':
        return Colors.orange;
      case 'challenge':
        return Colors.red;
      case 'achievement':
        return Colors.green;
      case 'happy':
        return Colors.green;
      case 'sad':
        return Colors.blueGrey;
      case 'neutral':
        return Colors.grey;
      case 'excited':
        return Colors.deepOrange;
      case 'calm':
        return Colors.lightBlue;
      default:
        return Colors.blueGrey; // Default color
    }
  }

  // Helper to get tag text (if mood is used as tag)
  String _getTagText(String? mood) {
    if (mood == null || mood.isEmpty) {
      return 'General'; // Default tag
    }
    // Capitalize first letter for display
    return mood[0].toUpperCase() + mood.substring(1);
  }

  @override
  Widget build(BuildContext context) {
    // Access theme colors for card and text
    final cardColor = Theme.of(context).cardColor;
    final textPrimaryColor = Theme.of(context).textTheme.bodyLarge?.color;
    final textSecondaryColor = Theme.of(context).textTheme.bodyMedium?.color;

    return Card(
      color: cardColor, // Use theme's cardColor
      elevation: 4.0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16.0)),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16.0),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    DateFormat('h:mm a').format(entry.date),
                    style: TextStyle(
                      color: textSecondaryColor, // Use theme's secondary text color
                      fontSize: 14,
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: _getTagColor(entry.mood),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      _getTagText(entry.mood),
                      style: const TextStyle(
                        color: Colors.white, // Tag text usually white for contrast on colored tag
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12.0),
              Text(
                entry.title,
                style: TextStyle(
                  color: textPrimaryColor, // Use theme's primary text color
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 8.0),
              Expanded(
                child: Text(
                  entry.content,
                  style: TextStyle(
                    color: textSecondaryColor, // Use theme's secondary text color
                    fontSize: 14,
                  ),
                  maxLines: 4,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              if (onDelete != null)
                Align(
                  alignment: Alignment.bottomRight,
                  child: IconButton(
                    icon: Icon(Icons.delete_outline, color: Theme.of(context).colorScheme.error), // Use theme error color for delete
                    onPressed: onDelete,
                    tooltip: 'Delete Entry',
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
