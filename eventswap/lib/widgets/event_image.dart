import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import '../theme.dart';

/// Slika dogodka. Podpira dva zapisa:
/// - data:image/...;base64,... (slika je shranjena kot besedilo v Firestore)
/// - navaden https URL (če bi kdaj uporabili zunanjo storitev)
class EventImage extends StatelessWidget {
  const EventImage({super.key, required this.url, this.fit = BoxFit.cover});
  final String url;
  final BoxFit fit;

  @override
  Widget build(BuildContext context) {
    Widget placeholder() => Container(
          color: AppColors.imageBg,
          alignment: Alignment.center,
          child: const Icon(Icons.confirmation_number_outlined, color: AppColors.muted, size: 32),
        );

    if (url.isEmpty) return placeholder();

    if (url.startsWith('data:')) {
      final bytes = _decode(url);
      if (bytes == null) return placeholder();
      return Image.memory(
        bytes,
        fit: fit,
        errorBuilder: (context, error, stack) => placeholder(),
      );
    }

    return Image.network(
      url,
      fit: fit,
      loadingBuilder: (context, child, progress) => progress == null ? child : placeholder(),
      errorBuilder: (context, error, stack) => placeholder(),
    );
  }

  /// Iz "data:image/jpeg;base64,XXXX" naredi bajte slike. Vrne null, če je zapis pokvarjen.
  static Uint8List? _decode(String dataUri) {
    final comma = dataUri.indexOf(',');
    if (comma < 0) return null;
    try {
      return base64Decode(dataUri.substring(comma + 1));
    } catch (_) {
      return null;
    }
  }
}
