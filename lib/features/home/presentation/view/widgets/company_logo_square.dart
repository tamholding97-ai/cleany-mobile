import 'package:flutter/material.dart';

/// 60×60 company logo from a remote URL or a local asset path.
class CompanyLogoSquare extends StatelessWidget {
  const CompanyLogoSquare({super.key, required this.imagePath});

  final String? imagePath;

  static bool _isNetworkPath(String path) {
    final u = path.trim();
    return u.startsWith('http://') || u.startsWith('https://');
  }

  @override
  Widget build(BuildContext context) {
    final path = imagePath?.trim() ?? '';
    return SizedBox(
      width: 60,
      height: 60,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(10),
        child: _buildImage(path),
      ),
    );
  }

  Widget _buildImage(String path) {
    if (path.isEmpty) {
      return _placeholder();
    }
    if (_isNetworkPath(path)) {
      return Image.network(
        path,
        width: 60,
        height: 60,
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) => _placeholder(),
      );
    }
    return Image.asset(
      path,
      width: 60,
      height: 60,
      fit: BoxFit.cover,
      errorBuilder: (_, __, ___) => _placeholder(),
    );
  }

  Widget _placeholder() {
    return ColoredBox(
      color: Colors.grey.shade200,
      child: Icon(Icons.business_outlined, color: Colors.grey.shade400),
    );
  }
}
