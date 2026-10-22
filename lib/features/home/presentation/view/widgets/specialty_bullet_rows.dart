import 'package:flutter/material.dart';
import 'package:Cleany/helper/localized_text.dart';

/// Grey bullet + up to two non-empty specialty lines (matches featured company card).
List<Widget> specialtyBulletRows<T>(
  List<T>? specs,
  BuildContext context,
  String? Function(T item) nameEn,
  String? Function(T item) nameAr,
) {
  if (specs == null || specs.isEmpty) return const [];

  final shown = <T>[];
  for (final s in specs) {
    if (shown.length >= 2) break;
    final label = localizedText(nameEn(s), nameAr(s), context).trim();
    if (label.isEmpty) continue;
    shown.add(s);
  }
  if (shown.isEmpty) return const [];

  final rows = <Widget>[];
  for (var i = 0; i < shown.length; i++) {
    final label =
        localizedText(nameEn(shown[i]), nameAr(shown[i]), context).trim();
    final isLast = i == shown.length - 1;
    rows.add(
      Padding(
        padding: EdgeInsets.only(bottom: isLast ? 0 : 6),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.only(top: 5),
              child: Icon(
                Icons.circle,
                size: 5,
                color: Colors.grey.shade500,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                label,
                style: const TextStyle(
                  fontSize: 12,
                  color: Color(0xFF6B7280),
                  height: 1.35,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }
  return rows;
}
