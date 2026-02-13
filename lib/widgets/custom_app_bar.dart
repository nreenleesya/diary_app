import 'package:flutter/material.dart';

class CustomAppBar extends StatelessWidget implements PreferredSizeWidget {
  const CustomAppBar({
    super.key,
    required this.title, this.actions, required backgroundColor,
    // REMOVED: titleColor and backgroundColor from constructor
  });


  final String title;
  final List<Widget>? actions;

  @override
  Widget build(BuildContext context) {
    // Access theme colors and styles from AppBarTheme
    final appBarTheme = Theme.of(context).appBarTheme;
    final textTheme = Theme.of(context).textTheme;

    return AppBar(
      title: Text(
        title,
        style: textTheme.titleLarge?.copyWith(
          color: appBarTheme.foregroundColor, // Use foregroundColor from AppBarTheme
          fontWeight: FontWeight.bold,
        ),
      ),
      backgroundColor: appBarTheme.backgroundColor, // Use background from AppBarTheme
      foregroundColor: appBarTheme.foregroundColor, // Use foreground from AppBarTheme
      actions: actions,
      elevation: appBarTheme.elevation, // Use elevation from AppBarTheme
      centerTitle: true, // Typically centered in modern designs
    );
  }

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);
}
