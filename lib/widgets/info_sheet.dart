import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

Future<void> showInfoSheet(
  BuildContext context, {
  required String title,
  required String body,
  IconData icon = Icons.info_outline,
}) {
  return showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    builder: (sheetContext) {
      final pal = sheetContext.pal;
      final text = Theme.of(sheetContext).textTheme;

      return SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(22, 4, 22, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(color: pal.primarySoft, borderRadius: BorderRadius.circular(14)),
                child: Icon(icon, color: pal.primary),
              ),
              const SizedBox(height: 14),
              Text(title, style: text.titleLarge),
              const SizedBox(height: 8),
              Text(body, style: text.bodyMedium),
              const SizedBox(height: 18),
              ElevatedButton(
                onPressed: () => Navigator.pop(sheetContext),
                child: const Text('Tutup'),
              ),
            ],
          ),
        ),
      );
    },
  );
}
