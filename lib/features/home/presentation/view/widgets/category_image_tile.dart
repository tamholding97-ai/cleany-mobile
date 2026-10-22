import 'package:flutter/material.dart';

/// Category image from a remote URL or a local asset path.
class CategoryImageTile extends StatelessWidget {
  const CategoryImageTile({super.key, required this.image});

  final String? image;

  bool get _isNetwork {
    final u = image?.trim() ?? '';
    return u.startsWith('http://') || u.startsWith('https://');
  }

  @override
  Widget build(BuildContext context) {
    final path = image?.trim() ?? '';
    if (path.isEmpty) {
      return Center(
        child: Icon(
          Icons.image_not_supported_outlined,
          size: 76,
          color: Colors.grey.shade400,
        ),
      );
    }
    if (_isNetwork) {
      return Image.network(
        path,
        fit: BoxFit.contain,
        errorBuilder: (_, __, ___) => Icon(
          Icons.broken_image_outlined,
          size: 76,
          color: Colors.grey.shade400,
        ),
      );
    }
    return Image.asset(
      path,
      fit: BoxFit.contain,
      errorBuilder: (_, __, ___) => Icon(
        Icons.broken_image_outlined,
        size: 76,
        color: Colors.grey.shade400,
      ),
    );
  }
}
