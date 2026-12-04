import 'package:flutter/material.dart';

import '../../core/theme/app_palette.dart';

class PlaceholderScreen extends StatelessWidget {
  final String title;
  final IconData icon;
  final String subtitle;

  const PlaceholderScreen({
    super.key,
    required this.title,
    required this.icon,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Scaffold(
      appBar: AppBar(
        title: Text(title, style: Theme.of(context).textTheme.headlineSmall),
      ),
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: p.surfaceSecondary,
                shape: BoxShape.circle,
              ),
              child: Icon(icon, size: 48, color: p.highlight),
            ),
            const SizedBox(height: 20),
            Text(subtitle, style: TextStyle(color: p.textSecondary)),
          ],
        ),
      ),
    );
  }
}