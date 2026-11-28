// Widget pembantu untuk menampilkan poster film dari data URI/base64, file lokal, atau placeholder.

import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';

class PosterImage extends StatelessWidget {
  final String? posterPath;
  final double? width;
  final double? height;
  final BoxFit fit;
  final BorderRadius borderRadius;
  final Color placeholderColor;
  final Color iconColor;
  final double iconSize;

  const PosterImage({
    super.key,
    required this.posterPath,
    this.width,
    this.height,
    this.fit = BoxFit.cover,
    this.borderRadius = BorderRadius.zero,
    this.placeholderColor = const Color(0xFFC5CAE9),
    this.iconColor = Colors.indigo,
    this.iconSize = 36,
  });

  Widget _buildPlaceholder() {
    return Container(
      width: width,
      height: height,
      color: placeholderColor,
      child: Center(
        child: Icon(
          Icons.movie,
          size: iconSize,
          color: iconColor,
        ),
      ),
    );
  }

  Widget _buildImageContent() {
    final path = posterPath;
    if (path == null || path.isEmpty) {
      return _buildPlaceholder();
    }

    if (path.startsWith('data:image')) {
      try {
        final commaIndex = path.indexOf(',');
        if (commaIndex == -1) return _buildPlaceholder();
        final bytes = base64Decode(path.substring(commaIndex + 1));
        return Image.memory(
          bytes,
          width: width,
          height: height,
          fit: fit,
          errorBuilder: (_, _, _) => _buildPlaceholder(),
        );
      } catch (_) {
        return _buildPlaceholder();
      }
    }

    if (kIsWeb) {
      return _buildPlaceholder();
    }

    return Image.file(
      File(path),
      width: width,
      height: height,
      fit: fit,
      errorBuilder: (_, _, _) => _buildPlaceholder(),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: borderRadius,
      child: _buildImageContent(),
    );
  }
}