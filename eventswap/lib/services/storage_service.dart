import 'dart:convert';

import 'package:image_picker/image_picker.dart';

/// Največja dolžina zapisa slike v znakih. Firestore dokument lahko meri največ 1 MiB,
/// zato pustimo prostor še za ostala polja.
const maxImageChars = 900000;

/// Ni več Firebase Storage: sliko samo izberemo, zmanjšamo in pretvorimo v besedilo,
/// ki se shrani kar v dokument dogodka.
class StorageService {
  final _picker = ImagePicker();

  /// Izbere sliko iz galerije in vrne zapis data:image/...;base64,...
  /// Vrne null, če uporabnik izbiro prekliče.
  Future<String?> pickAsDataUri() async {
    final file = await _picker.pickImage(
      source: ImageSource.gallery,
      maxWidth: 800,
      maxHeight: 800,
      imageQuality: 70,
    );
    if (file == null) return null;
    final bytes = await file.readAsBytes();
    final mime = file.mimeType ?? 'image/jpeg';
    return 'data:$mime;base64,${base64Encode(bytes)}';
  }
}
